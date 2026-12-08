import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/nutrition_repository.dart';
import '../../../../domain/models/nutrition_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/coral_page_indicator.dart';
import '../../../core/widgets/figma_illustrations.dart';

/// Home screen matching Figma `101:994` with real interactive progress tracking.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final NutritionRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _articleController = PageController();
  int _articlePage = 0;

  @override
  void dispose() {
    _articleController.dispose();
    super.dispose();
  }

  void _openArticleSheet(ArticleItem article) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => Padding(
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
            const SizedBox(height: 20),
            Text(
              article.tag,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.coralArticle,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              article.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.articleDark,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              article.body,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Got It',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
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
        final articles = repo.articles;
        final macros = repo.todayMacros;
        final goal = repo.profile.dailyCalorieGoal.clamp(1, 10000);
        final progress = (repo.todayCalories / goal).clamp(0.0, 1.0);

        return SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Hello ${repo.firstName},',
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          height: 1.12,
                          letterSpacing: -0.24,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Find, track and eat healthy food.',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          height: 1.45,
                          letterSpacing: -0.24,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 192,
                  child: PageView.builder(
                    controller: _articleController,
                    itemCount: articles.length,
                    onPageChanged: (i) => setState(() => _articlePage = i),
                    itemBuilder: (context, index) {
                      final article = articles[index];
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(24, 6, 24, 16),
                        child: _ArticleCard(
                          article: article,
                          onReadNow: () => _openArticleSheet(article),
                        ),
                      );
                    },
                  ),
                ),
                Center(
                  child: CoralPageIndicator(
                    count: articles.length,
                    currentIndex: _articlePage,
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _WeeklyProgressBanner(
                    todayCalories: repo.todayCalories,
                    goalCalories: repo.profile.dailyCalorieGoal,
                    onViewNow: () => context.push('/history'),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _DailyMacroStrip(
                    todayCalories: repo.todayCalories,
                    goalCalories: repo.profile.dailyCalorieGoal,
                    progress: progress,
                    proteinG: macros.protein,
                    carbsG: macros.carbs,
                    fatG: macros.fat,
                    onTap: () => context.push('/history'),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _HydrationAndHistoryBar(
                    waterMl: repo.todayWaterMl,
                    waterGoalMl: repo.waterGoalMl,
                    onAddWater: () => repo.addWaterMl(250),
                    onOpenHistory: () => context.push('/history'),
                  ),
                ),
                const SizedBox(height: 22),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Choose Your Favorites',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.24,
                      color: AppColors.headingDark,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 176,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 18),
                    children: [
                      _CategoryCard(
                        title: 'Fruits',
                        backgroundColor: AppColors.roseSurface,
                        borderColor: AppColors.roseBorder,
                        textColor: AppColors.fruitText,
                        photoAsset: 'assets/images/photos/cat_fresh_fruits.jpg',
                        svgAsset: 'assets/images/illustrations/cat_fruits.svg',
                        iconWidth: 31.36,
                        onTap: () => context.go('/search?q=fruits'),
                      ),
                      const SizedBox(width: 14),
                      _CategoryCard(
                        title: 'Vegetables',
                        backgroundColor: AppColors.mintSurface,
                        borderColor: AppColors.mintBorder,
                        textColor: AppColors.vegetableText,
                        photoAsset:
                            'assets/images/photos/cat_fresh_veggies.jpg',
                        svgAsset:
                            'assets/images/illustrations/cat_vegetables.svg',
                        iconWidth: 50.07,
                        onTap: () => context.go('/search?q=vegetables'),
                      ),
                      const SizedBox(width: 14),
                      _CategoryCard(
                        title: 'Snacks',
                        backgroundColor: AppColors.amberSurface,
                        borderColor: AppColors.amberBorder,
                        textColor: AppColors.snackText,
                        photoAsset:
                            'assets/images/photos/scan_burger_photo.png',
                        svgAsset: 'assets/images/illustrations/cat_snacks.svg',
                        iconWidth: 48,
                        onTap: () => context.go('/search?q=snacks'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article, required this.onReadNow});

  final ArticleItem article;
  final VoidCallback onReadNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.creamBorder, width: 1.2),
        boxShadow: AppShadows.card,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, AppColors.creamSurface],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(22, 18, 16, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  article.tag,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: AppColors.coralArticle,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    letterSpacing: -0.24,
                    color: AppColors.articleDark,
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: onReadNow,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 106),
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.coral,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: AppShadows.subtle,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Read Now',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.24,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 4),
                        SvgPicture.asset(
                          'assets/icons/icon_arrow_right_white.svg',
                          width: 12,
                          height: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 108,
            height: 116,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
              border: Border.all(color: AppColors.creamBorder),
              boxShadow: AppShadows.subtle,
            ),
            clipBehavior: Clip.antiAlias,
            child: article.photoAsset != null
                ? Image.asset(
                    article.photoAsset!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: HomeBurgerIllustration(width: 96, height: 104),
                    ),
                  )
                : const Center(
                    child: HomeBurgerIllustration(width: 96, height: 104),
                  ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyProgressBanner extends StatelessWidget {
  const _WeeklyProgressBanner({
    required this.todayCalories,
    required this.goalCalories,
    required this.onViewNow,
  });

  final int todayCalories;
  final int goalCalories;
  final VoidCallback onViewNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 232,
            child: SvgPicture.asset(
              'assets/images/illustrations/home_weekly_subtract.svg',
              fit: BoxFit.fill,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Track Your\nWeekly Progress',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$todayCalories / $goalCalories kcal today',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: onViewNow,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 100),
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: AppShadows.subtle,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'View Now',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.24,
                            color: AppColors.lavenderText,
                          ),
                        ),
                        const SizedBox(width: 4),
                        SvgPicture.asset(
                          'assets/icons/icon_arrow_right_purple.svg',
                          width: 12,
                          height: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyMacroStrip extends StatelessWidget {
  const _DailyMacroStrip({
    required this.todayCalories,
    required this.goalCalories,
    required this.progress,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.onTap,
  });

  final int todayCalories;
  final int goalCalories;
  final double progress;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final remaining = (goalCalories - todayCalories).clamp(0, goalCalories);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider, width: 1.2),
          boxShadow: AppShadows.subtle,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Today’s Nutrition',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.headingDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '$remaining kcal left',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: AppColors.mintSurface,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primaryGreen,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MiniMacroBadge(
                    label: 'Protein',
                    value: '${proteinG}g',
                    color: AppColors.primaryGreen,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniMacroBadge(
                    label: 'Carbs',
                    value: '${carbsG}g',
                    color: AppColors.lavender,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniMacroBadge(
                    label: 'Fat',
                    value: '${fatG}g',
                    color: AppColors.coral,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMacroBadge extends StatelessWidget {
  const _MiniMacroBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    required this.svgAsset,
    required this.iconWidth,
    required this.onTap,
    this.photoAsset,
  });

  final String title;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final String svgAsset;
  final String? photoAsset;
  final double iconWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: 132,
        height: 154,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: AppShadows.card,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: AppShadows.subtle,
              ),
              clipBehavior: Clip.antiAlias,
              child: photoAsset != null
                  ? Image.asset(
                      photoAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: SvgPicture.asset(
                          svgAsset,
                          width: iconWidth,
                          height: 40,
                          fit: BoxFit.contain,
                        ),
                      ),
                    )
                  : Center(
                      child: SvgPicture.asset(
                        svgAsset,
                        width: iconWidth,
                        height: 40,
                        fit: BoxFit.contain,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HydrationAndHistoryBar extends StatelessWidget {
  const _HydrationAndHistoryBar({
    required this.waterMl,
    required this.waterGoalMl,
    required this.onAddWater,
    required this.onOpenHistory,
  });

  final int waterMl;
  final int waterGoalMl;
  final VoidCallback onAddWater;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onAddWater,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.mintSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.mintBorder),
                boxShadow: AppShadows.subtle,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.water_drop_rounded,
                    size: 20,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$waterMl / $waterGoalMl ml',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryGreenDark,
                          ),
                        ),
                        const Text(
                          'Tap +250 ml',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            onTap: onOpenHistory,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.creamSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.creamBorder),
                boxShadow: AppShadows.subtle,
              ),
              child: const Row(
                children: [
                  Icon(Icons.history_rounded, size: 20, color: AppColors.coral),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Meal History',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.headingDark,
                          ),
                        ),
                        Text(
                          'View Daily Log',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
