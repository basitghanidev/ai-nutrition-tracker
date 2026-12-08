import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../domain/models/nutrition_models.dart';

/// Live nutrition database search backed by OpenFoodFacts Search-a-licious API
/// (no API key required).
class OpenFoodFactsService {
  OpenFoodFactsService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<FoodItem>> searchFoods(String query) async {
    final q = query.trim();
    if (q.length < 2) return const [];

    try {
      final uri = Uri.https('search.openfoodfacts.org', '/search', {
        'q': q,
        'page_size': '10',
      });
      final response = await _client
          .get(
            uri,
            headers: const {
              'User-Agent': 'kcal-nutrition-flutter/1.0',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) return const [];

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final hits = decoded['hits'] as List<dynamic>? ?? const [];

      final results = <FoodItem>[];
      for (final raw in hits) {
        if (raw is! Map<String, dynamic>) continue;
        final name = (raw['product_name'] as String?)?.trim() ?? '';
        if (name.isEmpty) continue;

        final nutriments =
            raw['nutriments'] as Map<String, dynamic>? ?? const {};
        final kcal = (nutriments['energy-kcal_100g'] as num?)?.round() ?? 0;
        final protein = (nutriments['proteins_100g'] as num?)?.round() ?? 0;
        final fat = (nutriments['fat_100g'] as num?)?.round() ?? 0;
        final carbs = (nutriments['carbohydrates_100g'] as num?)?.round() ?? 0;
        if (kcal == 0 && protein == 0 && fat == 0 && carbs == 0) continue;

        final brands = (raw['brands'] as String?)?.trim();
        final code = (raw['code'] as String?) ?? name.hashCode.toString();
        final imageUrl = raw['image_front_small_url'] as String?;

        results.add(
          FoodItem(
            id: 'off_$code',
            name: name,
            category: FoodCategory.meals,
            proteinG: protein,
            caloriesKcal: kcal,
            fatG: fat,
            carbsG: carbs,
            description:
                '${brands != null && brands.isNotEmpty ? '$brands • ' : ''}Values per 100g from OpenFoodFacts live nutrition database.',
            iconAsset: 'assets/images/illustrations/result_burger.svg',
            imageUrl: imageUrl,
            ingredients: const [
              IngredientTag(
                name: 'Base',
                iconAsset: 'assets/images/illustrations/ing_bread.svg',
              ),
              IngredientTag(
                name: 'Nutrients',
                iconAsset: 'assets/images/illustrations/ing_salad.svg',
              ),
            ],
          ),
        );
      }
      return results;
    } catch (_) {
      return const [];
    }
  }
}
