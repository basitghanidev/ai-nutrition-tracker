import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/nutrition_repository.dart';
import '../../../../domain/models/nutrition_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/figma_illustrations.dart';
import '../../../core/widgets/primary_green_button.dart';

/// Favorites screen matching Figma `Favorites - Food` (101:688),
/// `Favorites - No Food` (101:652), `Favorites - Recipes` (101:522),
/// and `Favorites - No Recipes` (101:616), plus custom food creation.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key, required this.repository});

  final NutritionRepository repository;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _showRecipes = false;

  void _openAddOptionsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Add Favorite Food',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              tileColor: AppColors.mintSurface,
              leading: const Icon(
                Icons.camera_alt_outlined,
                color: AppColors.primaryGreenDark,
              ),
              title: const Text('Scan Meal with AI Camera'),
              subtitle: const Text('Identify food using Hugging Face Food-101'),
              onTap: () {
                Navigator.pop(context);
                context.push('/scan');
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              tileColor: AppColors.creamSurface,
              leading: const Icon(
                Icons.add_circle_outline,
                color: AppColors.coral,
              ),
              title: const Text('Create Custom Food'),
              subtitle: const Text('Enter custom calories and macros'),
              onTap: () {
                Navigator.pop(context);
                _openCreateCustomFoodDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openCreateCustomFoodDialog() async {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController(text: '250');
    final protCtrl = TextEditingController(text: '15');
    final fatCtrl = TextEditingController(text: '8');
    final carbsCtrl = TextEditingController(text: '30');
    var selectedCategory = FoodCategory.meals;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Create Custom Food'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Food Name'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<FoodCategory>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: FoodCategory.values
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c.name.toUpperCase()),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() => selectedCategory = v);
                    }
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: calCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Calories',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: protCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Protein (g)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: fatCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Fat (g)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: carbsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Carbs (g)',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final icon = switch (selectedCategory) {
                  FoodCategory.fruits =>
                    'assets/images/illustrations/cat_fruits.svg',
                  FoodCategory.vegetables =>
                    'assets/images/illustrations/cat_vegetables.svg',
                  FoodCategory.snacks =>
                    'assets/images/illustrations/food_cookie.svg',
                  FoodCategory.meals =>
                    'assets/images/illustrations/result_burger.svg',
                };
                final food = FoodItem(
                  id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  category: selectedCategory,
                  caloriesKcal: int.tryParse(calCtrl.text.trim()) ?? 250,
                  proteinG: int.tryParse(protCtrl.text.trim()) ?? 15,
                  fatG: int.tryParse(fatCtrl.text.trim()) ?? 8,
                  carbsG: int.tryParse(carbsCtrl.text.trim()) ?? 30,
                  description: 'Custom food saved by user.',
                  iconAsset: icon,
                );
                await widget.repository.addFavoriteFood(food);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (mounted) {
                  showAppSuccessToast(
                    context,
                    'Saved ${food.name} to Favorites',
                  );
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _openFoodQuickSheet(FoodItem food) {
    final repo = widget.repository;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(food.iconAsset, width: 72, height: 72),
            const SizedBox(height: 12),
            Text(
              food.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              '${food.caloriesKcal} kcal • P ${food.proteinG}g • F ${food.fatG}g • C ${food.carbsG}g',
              style: const TextStyle(color: AppColors.coral, fontSize: 15),
            ),
            const SizedBox(height: 10),
            Text(
              food.description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await repo.toggleFavoriteFood(food);
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      side: const BorderSide(color: AppColors.coral),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Remove',
                      style: TextStyle(color: AppColors.coral),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      await repo.logMeal(food, sourceLabel: 'Favorites');
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                      if (mounted) {
                        showAppSuccessToast(
                          context,
                          'Logged ${food.name} to Today',
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      backgroundColor: AppColors.primaryGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Log Meal'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = widget.repository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final favFoods = repo.favoriteFoods;
        final favRecipes = repo.favoriteRecipes;

        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SizedBox(height: 18),
              const Text(
                'Favorites',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.6,
                  color: AppColors.headingDark,
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 31),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.creamSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.creamBorder),
                    boxShadow: AppShadows.subtle,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: !_showRecipes,
                          label: 'Food favorites tab',
                          child: InkWell(
                            onTap: () => setState(() => _showRecipes = false),
                            borderRadius: BorderRadius.circular(15),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: !_showRecipes
                                    ? AppColors.coral
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                'Food',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: !_showRecipes
                                      ? Colors.white
                                      : AppColors.coralText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: _showRecipes,
                          label: 'Recipes favorites tab',
                          child: InkWell(
                            onTap: () => setState(() => _showRecipes = true),
                            borderRadius: BorderRadius.circular(15),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _showRecipes
                                    ? AppColors.coral
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                'Recipes',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _showRecipes
                                      ? Colors.white
                                      : AppColors.coralText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: _showRecipes
                      ? _RecipesTab(
                          key: const ValueKey('recipes-tab'),
                          recipes: favRecipes,
                          onToggleFavorite: repo.toggleFavoriteRecipe,
                          onSearchRecipes: () => context.go('/search?q=recipe'),
                        )
                      : _FoodTab(
                          key: const ValueKey('food-tab'),
                          foods: favFoods,
                          onTapFood: _openFoodQuickSheet,
                          onTapAdd: _openAddOptionsSheet,
                          onSearchFood: () => context.go('/search'),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FoodTab extends StatelessWidget {
  const _FoodTab({
    super.key,
    required this.foods,
    required this.onTapFood,
    required this.onTapAdd,
    required this.onSearchFood,
  });

  final List<FoodItem> foods;
  final ValueChanged<FoodItem> onTapFood;
  final VoidCallback onTapAdd;
  final VoidCallback onSearchFood;

  @override
  Widget build(BuildContext context) {
    if (foods.isEmpty) {
      return _FavoritesEmptyState(
        title: 'No Foods Found',
        subtitle:
            "You don't save any food. Go ahead, search and save your favorite food",
        buttonLabel: 'Search Food',
        onButtonTap: onSearchFood,
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.86,
      ),
      itemCount: foods.length + 1,
      itemBuilder: (context, index) {
        final isAddTile = index == foods.length;
        final bg = index < 3 ? AppColors.creamSurface : AppColors.amberSurface;
        final border = index < 3
            ? AppColors.creamBorder
            : AppColors.amberBorder;

        if (isAddTile) {
          return Semantics(
            button: true,
            label: 'Scan or add favorite food',
            excludeSemantics: true,
            child: InkWell(
              onTap: onTapAdd,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border, width: 1.2),
                  boxShadow: AppShadows.subtle,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/icon_add_plus.svg',
                      width: 34,
                      height: 34,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Add Food',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final food = foods[index];
        return Semantics(
          button: true,
          label: food.name,
          excludeSemantics: true,
          child: InkWell(
            onTap: () => onTapFood(food),
            borderRadius: BorderRadius.circular(18),
            child: Tooltip(
              message: food.name,
              child: Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border, width: 1.2),
                  boxShadow: AppShadows.subtle,
                ),
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: food.photoAsset != null
                          ? Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: AppShadows.subtle,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                food.photoAsset!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    Center(
                                      child: SvgPicture.asset(
                                        food.iconAsset,
                                        width: 48,
                                        height: 48,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                              ),
                            )
                          : Center(
                              child: SvgPicture.asset(
                                food.iconAsset,
                                width: 52,
                                height: 52,
                                fit: BoxFit.contain,
                              ),
                            ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      food.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RecipesTab extends StatelessWidget {
  const _RecipesTab({
    super.key,
    required this.recipes,
    required this.onToggleFavorite,
    required this.onSearchRecipes,
  });

  final List<RecipeItem> recipes;
  final ValueChanged<String> onToggleFavorite;
  final VoidCallback onSearchRecipes;

  @override
  Widget build(BuildContext context) {
    if (recipes.isEmpty) {
      return _FavoritesEmptyState(
        title: 'No Recipes Found',
        subtitle:
            "You don't save any recipes. Go ahead, search and save your favorite recipe.",
        buttonLabel: 'Search Recipes',
        onButtonTap: onSearchRecipes,
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
            itemCount: recipes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return Container(
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.mintSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.mintBorder, width: 1.2),
                  boxShadow: AppShadows.card,
                ),
                padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
                child: Row(
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: AppShadows.subtle,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Center(
                        child: recipe.useTandooriComposite
                            ? const ChickenTandooriIllustration()
                            : recipe.photoAsset != null
                            ? Image.asset(
                                recipe.photoAsset!,
                                width: 82,
                                height: 82,
                                fit: BoxFit.cover,
                              )
                            : SvgPicture.asset(
                                recipe.svgAsset ??
                                    'assets/images/illustrations/recipe_ramen.svg',
                                width: 70,
                                height: 58,
                              ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${recipe.caloriesKcal} Kcal',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.24,
                              color: AppColors.kcalBadgeGreen,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            recipe.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.24,
                              color: AppColors.textBody,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            recipe.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w300,
                              letterSpacing: -0.24,
                              color: AppColors.textSubtle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        tooltip: 'Remove ${recipe.title} from favorites',
                        onPressed: () => onToggleFavorite(recipe.id),
                        icon: SvgPicture.asset(
                          'assets/icons/icon_heart_bold.svg',
                          width: 18,
                          height: 18,
                          excludeFromSemantics: true,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primaryGreen,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 24, top: 12),
          child: PrimaryGreenButton(
            label: 'Search Recipes',
            onPressed: onSearchRecipes,
          ),
        ),
      ],
    );
  }
}

class _FavoritesEmptyState extends StatelessWidget {
  const _FavoritesEmptyState({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onButtonTap,
  });

  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onButtonTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(38, 12, 38, 24),
      child: Column(
        children: [
          const Spacer(),
          const FavoritesEmptyIllustration(size: 96),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.24,
              color: AppColors.emptyTitle,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              height: 1.4,
              letterSpacing: -0.24,
              color: AppColors.textGrey,
            ),
          ),
          const Spacer(),
          PrimaryGreenButton(label: buttonLabel, onPressed: onButtonTap),
        ],
      ),
    );
  }
}
