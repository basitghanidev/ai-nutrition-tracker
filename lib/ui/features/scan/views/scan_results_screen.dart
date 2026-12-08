import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/nutrition_repository.dart';
import '../../../../data/services/huggingface_food_service.dart';
import '../../../../domain/models/nutrition_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/primary_green_button.dart';

/// Scan Food - Results screen displaying the user's actual captured food photo,
/// top-3 Hugging Face predictions, portion scaling, macro summary, and logging.
class ScanResultsScreen extends StatefulWidget {
  const ScanResultsScreen({
    super.key,
    required this.repository,
    required this.scanResult,
    this.foodService,
    this.capturedImageBytes,
  });

  final NutritionRepository repository;
  final FoodScanResult scanResult;
  final HuggingFaceFoodService? foodService;
  final Uint8List? capturedImageBytes;

  @override
  State<ScanResultsScreen> createState() => _ScanResultsScreenState();
}

class _ScanResultsScreenState extends State<ScanResultsScreen> {
  int _selectedPredIndex = 0;
  double _portionFactor = 1.0;
  String _mealType = 'Lunch';
  bool _expandedDescription = false;
  bool _overrideLowConfidence = false;
  bool _justLogged = false;

  static const _portions = [0.5, 1.0, 1.5, 2.0];
  static const _mealTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

  @override
  Widget build(BuildContext context) {
    final repo = widget.repository;
    final predictions = widget.scanResult.predictions;
    final selectedPred = predictions[_selectedPredIndex];
    final activeBaseFood = selectedPred.foodItem;
    final scaledFood = activeBaseFood.scaled(_portionFactor);
    final showLowConfidenceGuard =
        widget.scanResult.isLowConfidence && !_overrideLowConfidence;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final isFav = repo.isFoodFavorite(scaledFood.id);

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              Positioned.fill(
                child: widget.capturedImageBytes != null
                    ? Image.memory(
                        widget.capturedImageBytes!,
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        scaledFood.photoAsset ??
                            'assets/images/photos/scan_burger_photo.png',
                        fit: BoxFit.cover,
                      ),
              ),
              Positioned.fill(
                child: Container(color: Colors.black.withValues(alpha: 0.35)),
              ),
              Positioned.fill(
                top: 64,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    boxShadow: AppShadows.card,
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 24, 0),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: 'Close results',
                                onPressed: () => context.pop(),
                                icon: SvgPicture.asset(
                                  'assets/icons/scan_close_dark.svg',
                                  width: 16,
                                  height: 16,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: showLowConfidenceGuard
                                      ? AppColors.amberSurface
                                      : AppColors.mintSurface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: showLowConfidenceGuard
                                        ? AppColors.amberBorder
                                        : AppColors.mintBorder,
                                  ),
                                ),
                                child: Text(
                                  showLowConfidenceGuard
                                      ? 'Uncertain Match • ${(selectedPred.confidence * 100).toStringAsFixed(0)}%'
                                      : '${scaledFood.name} • ${(selectedPred.confidence * 100).toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: showLowConfidenceGuard
                                        ? AppColors.snackText
                                        : AppColors.primaryGreenDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!widget.scanResult.isLiveAi &&
                            widget.scanResult.notice != null &&
                            !showLowConfidenceGuard)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.amberSurface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.amberBorder,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    size: 18,
                                    color: AppColors.snackText,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'Estimated nutrition values shown.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.snackText,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      context.pop();
                                      context.go('/profile');
                                    },
                                    child: const Text('Settings'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),
                        // Show the ACTUAL captured food photo when present!
                        Center(
                          child: Container(
                            width: 148,
                            height: 148,
                            decoration: BoxDecoration(
                              color: AppColors.creamSurface,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: AppColors.creamBorder,
                                width: 1.5,
                              ),
                              boxShadow: AppShadows.card,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: widget.capturedImageBytes != null
                                ? Image.memory(
                                    widget.capturedImageBytes!,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) => Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: SvgPicture.asset(
                                            scaledFood.iconAsset,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                  )
                                : scaledFood.photoAsset != null
                                ? Image.asset(
                                    scaledFood.photoAsset!,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) => Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: SvgPicture.asset(
                                            scaledFood.iconAsset,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                  )
                                : Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: SvgPicture.asset(
                                      scaledFood.iconAsset,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (showLowConfidenceGuard) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                color: AppColors.creamSurface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: AppColors.amberBorder,
                                  width: 1.2,
                                ),
                                boxShadow: AppShadows.subtle,
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: AppColors.amberSurface,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.amberBorder,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.no_food_rounded,
                                      color: AppColors.snackText,
                                      size: 26,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'No Food Clearly Detected',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.headingDark,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'This photo does not clearly match a food item (highest guess was ${selectedPred.displayName} at ${(selectedPred.confidence * 100).round()}%). Center a single meal or ingredient in good lighting, or search manually.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.45,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  PrimaryGreenButton(
                                    label: 'Retake Photo',
                                    onPressed: () => context.pop(),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: 290,
                                    height: 48,
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        context.pop();
                                        context.go('/search');
                                      },
                                      icon: const Icon(Icons.search, size: 18),
                                      label: const Text('Search Food Manually'),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () => setState(
                                      () => _overrideLowConfidence = true,
                                    ),
                                    child: Text(
                                      'View closest match (${selectedPred.displayName} ${(selectedPred.confidence * 100).round()}%)',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          Center(
                            child: Text(
                              scaledFood.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          Center(
                            child: Text(
                              selectedPred.inferenceSource,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ),
                          if (predictions.length > 1) ...[
                            const SizedBox(height: 10),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Row(
                                children: List.generate(predictions.length, (
                                  i,
                                ) {
                                  final p = predictions[i];
                                  final selected = i == _selectedPredIndex;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(
                                        '${p.displayName} ${(p.confidence * 100).round()}%',
                                      ),
                                      selected: selected,
                                      selectedColor: AppColors.mintSurface,
                                      side: BorderSide(
                                        color: selected
                                            ? AppColors.primaryGreen
                                            : AppColors.creamBorder,
                                      ),
                                      onSelected: (_) => setState(() {
                                        _selectedPredIndex = i;
                                        _justLogged = false;
                                      }),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.creamSurface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.creamBorder),
                              boxShadow: AppShadows.subtle,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _ResultMacro(
                                  label: 'Protein',
                                  value: '${scaledFood.proteinG}g',
                                ),
                                _ResultMacro(
                                  label: 'Calories',
                                  value: '${scaledFood.caloriesKcal}',
                                ),
                                _ResultMacro(
                                  label: 'Fat',
                                  value: '${scaledFood.fatG}g',
                                ),
                                _ResultMacro(
                                  label: 'Carbs',
                                  value: '${scaledFood.carbsG}g',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Text(
                                  'Portion:',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                ..._portions.map(
                                  (p) => ChoiceChip(
                                    label: Text('${p}x'),
                                    selected: _portionFactor == p,
                                    selectedColor: AppColors.mintSurface,
                                    side: BorderSide(
                                      color: _portionFactor == p
                                          ? AppColors.primaryGreen
                                          : AppColors.creamBorder,
                                    ),
                                    onSelected: (_) => setState(() {
                                      _portionFactor = p;
                                      _justLogged = false;
                                    }),
                                  ),
                                ),
                                DropdownButton<String>(
                                  value: _mealType,
                                  underline: const SizedBox.shrink(),
                                  items: _mealTypes
                                      .map(
                                        (m) => DropdownMenuItem(
                                          value: m,
                                          child: Text(m),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() {
                                        _mealType = val;
                                        _justLogged = false;
                                      });
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _NutritionFactsTable(food: scaledFood),
                          const SizedBox(height: 18),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 28),
                            child: Text(
                              'Details',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.24,
                                color: AppColors.headingDark,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: InkWell(
                              onTap: () => setState(
                                () => _expandedDescription =
                                    !_expandedDescription,
                              ),
                              child: Text.rich(
                                TextSpan(
                                  style: const TextStyle(
                                    fontSize: 15,
                                    height: 1.45,
                                    letterSpacing: -0.2,
                                    color: AppColors.textMuted,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: _expandedDescription
                                          ? '${scaledFood.description} '
                                          : _truncateText(
                                              scaledFood.description,
                                              128,
                                            ),
                                    ),
                                    TextSpan(
                                      text: _expandedDescription
                                          ? 'Show Less'
                                          : 'Read More...',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryGreenDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 28),
                            child: Text(
                              'Ingredients',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.24,
                                color: AppColors.headingDark,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                ...scaledFood.ingredients
                                    .take(3)
                                    .map(
                                      (ing) => Tooltip(
                                        message: ing.name,
                                        child: Container(
                                          width: 64,
                                          height: 64,
                                          decoration: BoxDecoration(
                                            color: AppColors.creamSurface,
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                            border: Border.all(
                                              color: AppColors.creamBorder,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: ing.iconAsset != null
                                              ? SvgPicture.asset(
                                                  ing.iconAsset!,
                                                  width: 40,
                                                  height: 40,
                                                )
                                              : Text(ing.name),
                                        ),
                                      ),
                                    ),
                                InkWell(
                                  onTap: () => setState(
                                    () => _expandedDescription = true,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      color: AppColors.creamSurface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.creamBorder,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'View\nAll',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        height: 1.35,
                                        color: AppColors.coralText,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (_justLogged)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.mintSurface,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.mintBorder,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          size: 18,
                                          color: AppColors.primaryGreen,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Added to $_mealType & Favorites',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primaryGreenDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {
                                      context.pop();
                                      context.push('/history');
                                    },
                                    icon: const Icon(
                                      Icons.history_rounded,
                                      size: 18,
                                    ),
                                    label: const Text("View Today's Log"),
                                  ),
                                ],
                              ),
                            ),
                          Center(
                            child: PrimaryGreenButton(
                              label: isFav
                                  ? 'Log Meal ($_mealType)'
                                  : 'Add To Favorites',
                              onPressed: () async {
                                await repo.addFavoriteFood(activeBaseFood);
                                await repo.logMeal(
                                  scaledFood,
                                  sourceLabel: _mealType,
                                );
                                if (!context.mounted) return;
                                setState(() => _justLogged = true);
                                showAppSuccessToast(
                                  context,
                                  'Saved ${scaledFood.name} (${scaledFood.caloriesKcal} kcal) to $_mealType',
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _truncateText(String input, int maxChars) {
    if (input.length <= maxChars) return '$input ';
    return '${input.substring(0, maxChars).trimRight()} ';
  }
}

class _ResultMacro extends StatelessWidget {
  const _ResultMacro({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.2,
            color: AppColors.coralText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.24,
            color: AppColors.coralText,
          ),
        ),
      ],
    );
  }
}

class _NutritionFactsTable extends StatelessWidget {
  const _NutritionFactsTable({required this.food});

  final FoodItem food;

  @override
  Widget build(BuildContext context) {
    final rows = [
      (
        'Protein',
        '${food.proteinG} g',
        '${((food.proteinG / 50) * 100).round()}%',
      ),
      (
        'Total Carbs',
        '${food.carbsG} g',
        '${((food.carbsG / 275) * 100).round()}%',
      ),
      (
        'Dietary Fiber',
        '${food.fiberG} g',
        '${((food.fiberG / 28) * 100).round()}%',
      ),
      ('Total Sugars', '${food.sugarG} g', '—'),
      ('Total Fat', '${food.fatG} g', '${((food.fatG / 78) * 100).round()}%'),
      (
        'Sodium',
        '${food.sodiumMg} mg',
        '${((food.sodiumMg / 2300) * 100).round()}%',
      ),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider, width: 1.4),
        boxShadow: AppShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Nutrition Facts Table',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.headingDark,
                ),
              ),
              Flexible(
                child: Text(
                  food.servingSize,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 18, thickness: 2, color: AppColors.headingDark),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Calories',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.headingDark,
                ),
              ),
              Text(
                '${food.caloriesKcal} kcal',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryGreen,
                ),
              ),
            ],
          ),
          const Divider(height: 16, color: AppColors.divider),
          const Row(
            children: [
              Expanded(
                flex: 5,
                child: Text(
                  'Nutrient',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Amount',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  '% Daily Value',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...rows.map(
            (r) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      r.$1,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textBody,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      r.$2,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.headingDark,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      r.$3,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryGreenDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
