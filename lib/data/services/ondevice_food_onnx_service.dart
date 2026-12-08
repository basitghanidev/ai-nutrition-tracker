import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:image/image.dart' as img;

import '../../domain/models/nutrition_models.dart';
import '../repositories/nutrition_catalog.dart';

/// Top-level image preprocessing executed in a background isolate so large
/// mobile camera photos never block the UI thread.
Float32List _preprocessImageToNchw(Uint8List imageBytes) {
  final decoded = img.decodeImage(imageBytes);
  if (decoded == null) {
    throw const FormatException('Unable to decode food image.');
  }
  final oriented = img.bakeOrientation(decoded);

  // Center-focus crop (80% of shortest side) matching the camera viewfinder,
  // then resize to 224x224 for EfficientNet-B0 Food-101.
  final minDim = math.min(oriented.width, oriented.height);
  final cropSize = math.max(224, (minDim * 0.80).round()).clamp(1, minDim);
  final cropX = (oriented.width - cropSize) ~/ 2;
  final cropY = (oriented.height - cropSize) ~/ 2;
  final cropped = img.copyCrop(
    oriented,
    x: cropX,
    y: cropY,
    width: cropSize,
    height: cropSize,
  );
  final resized = img.copyResize(
    cropped,
    width: 224,
    height: 224,
    interpolation: img.Interpolation.linear,
  );

  const hw = 224 * 224;
  final tensor = Float32List(3 * hw);

  for (var y = 0; y < 224; y++) {
    for (var x = 0; x < 224; x++) {
      final pixel = resized.getPixel(x, y);
      final idx = y * 224 + x;
      tensor[idx] = ((pixel.r / 255.0) - 0.485) / 0.229;
      tensor[hw + idx] = ((pixel.g / 255.0) - 0.456) / 0.224;
      tensor[2 * hw + idx] = ((pixel.b / 255.0) - 0.406) / 0.225;
    }
  }
  return tensor;
}

/// On-device Food-101 image classifier running `Lumia101/Food101-EfficientNet-B0`
/// exported cleanly to `food101_efficientnet_b0.onnx` via `flutter_onnxruntime`.
/// Zero API tokens or cloud credits required.
class OnDeviceFoodOnnxService {
  static const String modelAsset = 'assets/models/food101_efficientnet_b0.onnx';
  static const String modelId = 'Lumia101/Food101-EfficientNet-B0';

  final OnnxRuntime _ort = OnnxRuntime();
  OrtSession? _session;
  Future<OrtSession>? _loading;

  Future<OrtSession> _getSession() {
    if (_session != null) return Future.value(_session!);
    return _loading ??= () async {
      final session = await _ort.createSessionFromAsset(modelAsset);
      _session = session;
      return session;
    }();
  }

  /// Pre-warms the ONNX Runtime session in the background so scanning is instant.
  Future<void> warmUp() async {
    try {
      await _getSession();
    } catch (_) {
      // Ignore in headless unit tests where native plugin isn't registered.
    }
  }

  Future<List<FoodPrediction>> classify(Uint8List imageBytes) async {
    final session = await _getSession();
    final nchw = await compute(_preprocessImageToNchw, imageBytes);

    final inputName = session.inputNames.isNotEmpty
        ? session.inputNames.first
        : 'input';
    final outputName = session.outputNames.isNotEmpty
        ? session.outputNames.first
        : 'logits';

    final inputTensor = await OrtValue.fromList(nchw, [1, 3, 224, 224]);
    Map<String, OrtValue>? outputs;
    try {
      outputs = await session.run({inputName: inputTensor});
      final outValue = outputs[outputName] ?? outputs.values.first;
      final rawLogits = await outValue.asFlattenedList();
      final logits = rawLogits.map((e) => (e as num).toDouble()).toList();
      return _topPredictionsFromLogits(logits);
    } finally {
      await inputTensor.dispose();
      if (outputs != null) {
        for (final v in outputs.values) {
          await v.dispose();
        }
      }
    }
  }

  List<FoodPrediction> _topPredictionsFromLogits(List<double> logits) {
    if (logits.isEmpty) return const [];
    final maxLogit = logits.reduce(math.max);
    final exps = logits.map((x) => math.exp(x - maxLogit)).toList();
    final sumExp = exps.fold<double>(0.0, (a, b) => a + b);

    final indexed = List.generate(
      math.min(logits.length, food101Labels.length),
      (i) => (index: i, prob: sumExp > 0 ? exps[i] / sumExp : 0.0),
    )..sort((a, b) => b.prob.compareTo(a.prob));

    return indexed.take(3).map((item) {
      final label = food101Labels[item.index];
      final food = NutritionCatalog.resolveFood101Label(label);
      return FoodPrediction(
        label: label,
        displayName: food.name,
        confidence: item.prob,
        foodItem: food,
        inferenceSource: 'On-Device HF ($modelId)',
      );
    }).toList();
  }

  Future<void> dispose() async {
    await _session?.close();
    _session = null;
    _loading = null;
  }

  static const List<String> food101Labels = [
    'apple_pie',
    'baby_back_ribs',
    'baklava',
    'beef_carpaccio',
    'beef_tartare',
    'beet_salad',
    'beignets',
    'bibimbap',
    'bread_pudding',
    'breakfast_burrito',
    'bruschetta',
    'caesar_salad',
    'cannoli',
    'caprese_salad',
    'carrot_cake',
    'ceviche',
    'cheese_plate',
    'cheesecake',
    'chicken_curry',
    'chicken_quesadilla',
    'chicken_wings',
    'chocolate_cake',
    'chocolate_mousse',
    'churros',
    'clam_chowder',
    'club_sandwich',
    'crab_cakes',
    'creme_brulee',
    'croque_madame',
    'cup_cakes',
    'deviled_eggs',
    'donuts',
    'dumplings',
    'edamame',
    'eggs_benedict',
    'escargots',
    'falafel',
    'filet_mignon',
    'fish_and_chips',
    'foie_gras',
    'french_fries',
    'french_onion_soup',
    'french_toast',
    'fried_calamari',
    'fried_rice',
    'frozen_yogurt',
    'garlic_bread',
    'gnocchi',
    'greek_salad',
    'grilled_cheese_sandwich',
    'grilled_salmon',
    'guacamole',
    'gyoza',
    'hamburger',
    'hot_and_sour_soup',
    'hot_dog',
    'huevos_rancheros',
    'hummus',
    'ice_cream',
    'lasagna',
    'lobster_bisque',
    'lobster_roll_sandwich',
    'macaroni_and_cheese',
    'macarons',
    'miso_soup',
    'mussels',
    'nachos',
    'omelette',
    'onion_rings',
    'oysters',
    'pad_thai',
    'paella',
    'pancakes',
    'panna_cotta',
    'peking_duck',
    'pho',
    'pizza',
    'pork_chop',
    'poutine',
    'prime_rib',
    'pulled_pork_sandwich',
    'ramen',
    'ravioli',
    'red_velvet_cake',
    'risotto',
    'samosa',
    'sashimi',
    'scallops',
    'seaweed_salad',
    'shrimp_and_grits',
    'spaghetti_bolognese',
    'spaghetti_carbonara',
    'spring_rolls',
    'steak',
    'strawberry_shortcake',
    'sushi',
    'tacos',
    'takoyaki',
    'tiramisu',
    'tuna_tartare',
    'waffles',
  ];
}
