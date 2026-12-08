import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../data/repositories/nutrition_repository.dart';
import '../../../../domain/models/nutrition_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';

/// Search screen covering Figma `Search - Home` (101:958),
/// `Search - Searching` (101:915), `Search - No Results` (101:935),
/// plus live OpenFoodFacts nutrition search.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.repository, this.initialQuery});

  final NutritionRepository repository;
  final String? initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _isSearchingMode = false;
  Timer? _debounce;
  bool _loadingOnline = false;
  List<FoodItem> _onlineFoods = const [];

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuery ?? '';
    _controller = TextEditingController(text: initial);
    _isSearchingMode = initial.isNotEmpty;
    if (initial.trim().length >= 3) {
      _scheduleOnlineSearch(initial);
    }
  }

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery &&
        widget.initialQuery != null &&
        widget.initialQuery != _controller.text) {
      _controller.text = widget.initialQuery!;
      _isSearchingMode = widget.initialQuery!.isNotEmpty;
      _scheduleOnlineSearch(widget.initialQuery!);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scheduleOnlineSearch(String query) {
    _debounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.length < 3) {
      setState(() {
        _onlineFoods = const [];
        _loadingOnline = false;
      });
      return;
    }

    setState(() => _loadingOnline = true);
    _debounce = Timer(const Duration(milliseconds: 450), () async {
      final results = await widget.repository.searchOnlineFoods(trimmed);
      if (!mounted || _controller.text.trim() != trimmed) return;
      setState(() {
        _onlineFoods = results;
        _loadingOnline = false;
      });
    });
  }

  void _applyQuery(String q) {
    setState(() {
      _controller.text = q;
      _isSearchingMode = true;
    });
    _scheduleOnlineSearch(q);
  }

  void _clearSearch() {
    _debounce?.cancel();
    setState(() {
      _controller.clear();
      _onlineFoods = const [];
      _loadingOnline = false;
    });
  }

  void _exitSearchMode() {
    _debounce?.cancel();
    _focusNode.unfocus();
    setState(() {
      _controller.clear();
      _onlineFoods = const [];
      _loadingOnline = false;
      _isSearchingMode = false;
    });
  }

  void _showRecipeDetail(RecipeItem recipe) {
    final repo = widget.repository;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) => ListenableBuilder(
        listenable: repo,
        builder: (sheetContext, _) {
          final isFav = repo.isRecipeFavorite(recipe.id);
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mintSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${recipe.caloriesKcal} Kcal',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.kcalBadgeGreen,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: isFav
                          ? 'Remove recipe from favorites'
                          : 'Save recipe to favorites',
                      onPressed: () => repo.toggleFavoriteRecipe(recipe.id),
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? AppColors.primaryGreen : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  recipe.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  recipe.subtitle,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textSubtle,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ingredients',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                ...recipe.ingredients.map(
                  (ing) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• $ing',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ),
                if (recipe.steps.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Steps',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  ...recipe.steps.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '${e.key + 1}. ${e.value}',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () async {
                      await repo.logMeal(
                        FoodItem(
                          id: 'recipe_${recipe.id}',
                          name: recipe.title,
                          category: FoodCategory.meals,
                          proteinG: 20,
                          caloriesKcal: recipe.caloriesKcal,
                          fatG: 10,
                          carbsG: 30,
                          description: recipe.subtitle,
                          iconAsset:
                              'assets/images/illustrations/recipe_ramen.svg',
                        ),
                        sourceLabel: 'Recipe',
                      );
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                      if (mounted) {
                        showAppSuccessToast(
                          context,
                          'Logged ${recipe.title} to Today',
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Log Recipe Meal'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showFoodDetail(FoodItem food) {
    final repo = widget.repository;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) => ListenableBuilder(
        listenable: repo,
        builder: (sheetContext, _) {
          final isFav = repo.isFoodFavorite(food.id);
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (food.imageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      food.imageUrl!,
                      width: 84,
                      height: 84,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => SvgPicture.asset(
                        food.iconAsset,
                        width: 72,
                        height: 72,
                      ),
                    ),
                  )
                else
                  SvgPicture.asset(food.iconAsset, width: 72, height: 72),
                const SizedBox(height: 12),
                Text(
                  food.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.creamSurface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MacroStat(label: 'Protein', value: '${food.proteinG}g'),
                      _MacroStat(
                        label: 'Calories',
                        value: '${food.caloriesKcal}',
                      ),
                      _MacroStat(label: 'Fat', value: '${food.fatG}g'),
                      _MacroStat(label: 'Carbs', value: '${food.carbsG}g'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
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
                          await repo.logMeal(food, sourceLabel: 'Search');
                          if (sheetContext.mounted) Navigator.pop(sheetContext);
                          if (mounted) {
                            showAppSuccessToast(
                              context,
                              'Logged ${food.name} to Today',
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          side: const BorderSide(color: AppColors.primaryGreen),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Log Meal',
                          style: TextStyle(color: AppColors.primaryGreenDark),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => repo.toggleFavoriteFood(food),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          backgroundColor: AppColors.primaryGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(isFav ? 'Favorited' : 'Add Favorite'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = widget.repository;
    final query = _controller.text.trim();
    final showActiveResults = _isSearchingMode || query.isNotEmpty;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final matchedFoods = repo.searchFoods(query);
        final matchedRecipes = repo.searchRecipes(query);
        final hasNoResults =
            query.isNotEmpty &&
            !_loadingOnline &&
            matchedFoods.isEmpty &&
            matchedRecipes.isEmpty &&
            _onlineFoods.isEmpty;

        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              if (showActiveResults)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SizedBox(
                    height: 48,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            tooltip: 'Back to Search Home',
                            onPressed: _exitSearchMode,
                            icon: SvgPicture.asset(
                              'assets/icons/icon_back.svg',
                              width: 10,
                              height: 18,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                        const Text(
                          'Search',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.6,
                            color: AppColors.headingDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.divider),
                    boxShadow: AppShadows.subtle,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        'assets/icons/icon_search_light.svg',
                        width: 18,
                        height: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          onTap: () => setState(() => _isSearchingMode = true),
                          onChanged: (val) {
                            setState(() {});
                            _scheduleOnlineSearch(val);
                          },
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.textInput,
                            letterSpacing: -0.24,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Search recipes, articles, people...',
                            hintStyle: TextStyle(
                              fontSize: 16,
                              color: AppColors.textPlaceholder,
                              letterSpacing: -0.24,
                            ),
                          ),
                        ),
                      ),
                      if (query.isNotEmpty)
                        IconButton(
                          tooltip: 'Clear search',
                          onPressed: _clearSearch,
                          icon: SvgPicture.asset(
                            'assets/icons/icon_close_square.svg',
                            width: 24,
                            height: 24,
                            excludeFromSemantics: true,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_loadingOnline)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: AppColors.primaryGreen,
                  ),
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: hasNoResults
                      ? _NoResultsView(
                          key: const ValueKey('no-res'),
                          query: query,
                        )
                      : showActiveResults
                      ? _SearchResultsList(
                          key: const ValueKey('res-list'),
                          foods: matchedFoods,
                          onlineFoods: _onlineFoods,
                          recipes: matchedRecipes,
                          onSelectFood: _showFoodDetail,
                          onSelectRecipe: _showRecipeDetail,
                        )
                      : _SearchHomeBody(
                          key: const ValueKey('search-home'),
                          trendingQueries: repo.trendingQueries,
                          hotRecipes: repo.allRecipes.skip(2).toList(),
                          onTapTrending: _applyQuery,
                          onTapHotRecipe: _showRecipeDetail,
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

class _SearchHomeBody extends StatelessWidget {
  const _SearchHomeBody({
    super.key,
    required this.trendingQueries,
    required this.hotRecipes,
    required this.onTapTrending,
    required this.onTapHotRecipe,
  });

  final List<String> trendingQueries;
  final List<RecipeItem> hotRecipes;
  final ValueChanged<String> onTapTrending;
  final ValueChanged<RecipeItem> onTapHotRecipe;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            'Hot Now',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.24,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 231,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: hotRecipes.length,
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final recipe = hotRecipes[index];
              return InkWell(
                onTap: () => onTapHotRecipe(recipe),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppColors.hotCardBottom,
                    border: Border.all(color: AppColors.divider),
                    boxShadow: AppShadows.card,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Image.asset(
                          recipe.photoAsset ??
                              'assets/images/photos/hot_pumpkins.png',
                          width: 200,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        height: 72,
                        color: AppColors.hotCardBottom,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recipe.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                letterSpacing: -0.24,
                                color: Colors.black,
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
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            'Trending',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.24,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...trendingQueries.map(
          (term) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                InkWell(
                  onTap: () => onTapTrending(term),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            term,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.24,
                              color: AppColors.coral,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SvgPicture.asset(
                          'assets/icons/trend_arrow.svg',
                          width: 15.29,
                          height: 8,
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchResultsList extends StatelessWidget {
  const _SearchResultsList({
    super.key,
    required this.foods,
    required this.onlineFoods,
    required this.recipes,
    required this.onSelectFood,
    required this.onSelectRecipe,
  });

  final List<FoodItem> foods;
  final List<FoodItem> onlineFoods;
  final List<RecipeItem> recipes;
  final ValueChanged<FoodItem> onSelectFood;
  final ValueChanged<RecipeItem> onSelectRecipe;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      children: [
        if (foods.isNotEmpty) ...[
          const Text(
            'Foods',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          ...foods.map(
            (food) => Card(
              elevation: 0,
              color: AppColors.creamSurface,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                onTap: () => onSelectFood(food),
                leading: SvgPicture.asset(
                  food.iconAsset,
                  width: 40,
                  height: 40,
                ),
                title: Text(
                  food.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${food.caloriesKcal} Kcal • P ${food.proteinG}g',
                  style: const TextStyle(color: AppColors.coral),
                ),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (onlineFoods.isNotEmpty) ...[
          const Text(
            'OpenFoodFacts Live Nutrition',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          ...onlineFoods.map(
            (food) => Card(
              elevation: 0,
              color: AppColors.amberSurface,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                onTap: () => onSelectFood(food),
                leading: food.imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          food.imageUrl!,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => SvgPicture.asset(
                            food.iconAsset,
                            width: 40,
                            height: 40,
                          ),
                        ),
                      )
                    : SvgPicture.asset(food.iconAsset, width: 40, height: 40),
                title: Text(
                  food.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${food.caloriesKcal} Kcal/100g • P ${food.proteinG}g',
                  style: const TextStyle(color: AppColors.coral),
                ),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (recipes.isNotEmpty) ...[
          const Text(
            'Recipes',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          ...recipes.map(
            (recipe) => Card(
              elevation: 0,
              color: AppColors.mintSurface,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                onTap: () => onSelectRecipe(recipe),
                leading: const Icon(
                  Icons.restaurant_menu,
                  color: AppColors.kcalBadgeGreen,
                ),
                title: Text(
                  recipe.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${recipe.caloriesKcal} Kcal • ${recipe.subtitle}',
                  style: const TextStyle(color: AppColors.textSubtle),
                ),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _NoResultsView extends StatelessWidget {
  const _NoResultsView({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/images/illustrations/search_empty_basket.svg',
              width: 108,
              height: 96,
            ),
            const SizedBox(height: 24),
            const Text(
              'No Results Found',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.24,
                color: AppColors.emptyTitle,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No matches for "$query". Try searching for a different keyword or tweak your search a little.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 1.4,
                letterSpacing: -0.24,
                color: AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroStat extends StatelessWidget {
  const _MacroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.coral),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.coral,
          ),
        ),
      ],
    );
  }
}
