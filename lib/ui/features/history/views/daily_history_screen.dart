import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/repositories/nutrition_repository.dart';
import '../../../../domain/models/nutrition_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';

/// Complete Daily Calorie Tracker, Macro Dashboard, Water Tracker & Meal History screen.
class DailyHistoryScreen extends StatefulWidget {
  const DailyHistoryScreen({
    super.key,
    required this.repository,
    this.initialDay,
  });

  final NutritionRepository repository;
  final DateTime? initialDay;

  @override
  State<DailyHistoryScreen> createState() => _DailyHistoryScreenState();
}

class _DailyHistoryScreenState extends State<DailyHistoryScreen> {
  late DateTime _selectedDay;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    final base = widget.initialDay ?? DateTime.now();
    _selectedDay = DateTime(base.year, base.month, base.day);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatDateLabel(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    if (_isSameDay(day, today)) return 'Today';
    if (_isSameDay(day, yesterday)) return 'Yesterday';
    return '${_weekdays[day.weekday - 1]} ${day.day}/${day.month}';
  }

  String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$min $suffix';
  }

  Future<void> _openQuickAddDialog() async {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController();
    final protCtrl = TextEditingController(text: '15');
    final carbsCtrl = TextEditingController(text: '30');
    final fatCtrl = TextEditingController(text: '8');
    final hour = DateTime.now().hour;
    var mealType = hour < 11
        ? 'Breakfast'
        : hour < 16
        ? 'Lunch'
        : hour < 18
        ? 'Snack'
        : 'Dinner';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Quick Add Meal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Food / Meal Name',
                    hintText: 'e.g. Rice & Chicken Curry',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: mealType,
                  decoration: const InputDecoration(labelText: 'Meal Time'),
                  items: const ['Breakfast', 'Lunch', 'Dinner', 'Snack']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => mealType = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: calCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Calories (kcal)',
                    hintText: '350',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: protCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Protein (g)',
                        ),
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: fatCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Fat (g)'),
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
                final kcal = int.tryParse(calCtrl.text.trim());
                if (name.isEmpty || kcal == null || kcal <= 0) return;
                final item = FoodItem(
                  id: 'quick_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  category: FoodCategory.meals,
                  proteinG: int.tryParse(protCtrl.text.trim()) ?? 0,
                  caloriesKcal: kcal,
                  fatG: int.tryParse(fatCtrl.text.trim()) ?? 0,
                  carbsG: int.tryParse(carbsCtrl.text.trim()) ?? 0,
                  description: 'Quick-added meal by user.',
                  iconAsset: 'assets/images/illustrations/recipe_ramen.svg',
                );
                await widget.repository.logMeal(item, sourceLabel: mealType);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (mounted) {
                  showAppSuccessToast(
                    context,
                    'Added $name ($kcal kcal) to $mealType',
                  );
                }
              },
              child: const Text('Add Log'),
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
        final goal = repo.profile.dailyCalorieGoal.clamp(500, 10000);
        final weekly = repo.weeklyCaloriesByDay;
        final dayCalories = repo.caloriesForDay(_selectedDay);
        final dayMacros = repo.macrosForDay(_selectedDay);
        final dayLogs = repo.logsForDay(_selectedDay);
        final progress = (dayCalories / goal).clamp(0.0, 1.0);
        final remaining = goal - dayCalories;
        final isViewingToday = _isSameDay(_selectedDay, DateTime.now());

        final proteinGoal = (goal * 0.25 / 4).round().clamp(30, 300);
        final carbsGoal = (goal * 0.45 / 4).round().clamp(50, 500);
        final fatGoal = (goal * 0.30 / 9).round().clamp(20, 200);

        final maxChartKcal = [
          goal,
          ...weekly.map((w) => w.calories),
        ].reduce((a, b) => a > b ? a : b).clamp(500, 10000);

        return Scaffold(
          backgroundColor: const Color(0xFFF9FBF9),
          appBar: AppBar(
            backgroundColor: Colors.white,
            leading: IconButton(
              tooltip: 'Back',
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            ),
            title: const Text(
              'DAILY CALORIES & HISTORY',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: AppColors.headingDark,
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: _openQuickAddDialog,
                icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                label: const Text('Quick Add'),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
            children: [
              // 7-day interactive bar selector
              Container(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.divider),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '7-Day Calorie History',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.headingDark,
                          ),
                        ),
                        Text(
                          'Goal: $goal kcal',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: weekly.map((entry) {
                        final selected = _isSameDay(entry.day, _selectedDay);
                        final barRatio = (entry.calories / maxChartKcal).clamp(
                          0.08,
                          1.0,
                        );
                        return Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setState(
                              () => _selectedDay = DateTime(
                                entry.day.year,
                                entry.day.month,
                                entry.day.day,
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.mintSurface
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: selected
                                    ? Border.all(color: AppColors.mintBorder)
                                    : null,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${entry.calories}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? AppColors.primaryGreenDark
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 18,
                                    height: 68,
                                    alignment: Alignment.bottomCenter,
                                    decoration: BoxDecoration(
                                      color: AppColors.searchFill,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Container(
                                      width: 18,
                                      height: 68 * barRatio,
                                      decoration: BoxDecoration(
                                        color: entry.calories > goal
                                            ? AppColors.coral
                                            : selected
                                            ? AppColors.primaryGreen
                                            : AppColors.lavenderLight,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _weekdays[entry.day.weekday - 1],
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? AppColors.primaryGreenDark
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Daily Calorie & Macro Summary Ring Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.divider),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_formatDateLabel(_selectedDay)} Summary',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.headingDark,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: remaining >= 0
                                ? AppColors.mintSurface
                                : AppColors.roseSurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            remaining >= 0
                                ? '$remaining kcal left'
                                : '${remaining.abs()} kcal over',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: remaining >= 0
                                  ? AppColors.primaryGreenDark
                                  : AppColors.coralText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        SizedBox(
                          width: 104,
                          height: 104,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 10,
                                backgroundColor: AppColors.mintSurface,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  remaining >= 0
                                      ? AppColors.primaryGreen
                                      : AppColors.coral,
                                ),
                              ),
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$dayCalories',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      'of $goal kcal',
                                      style: const TextStyle(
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
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            children: [
                              _MacroBarRow(
                                label: 'Protein',
                                value: dayMacros.protein,
                                target: proteinGoal,
                                color: AppColors.primaryGreen,
                              ),
                              const SizedBox(height: 10),
                              _MacroBarRow(
                                label: 'Carbs',
                                value: dayMacros.carbs,
                                target: carbsGoal,
                                color: AppColors.lavender,
                              ),
                              const SizedBox(height: 10),
                              _MacroBarRow(
                                label: 'Fat',
                                value: dayMacros.fat,
                                target: fatGoal,
                                color: AppColors.coral,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (isViewingToday) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mintSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.mintBorder),
                    boxShadow: AppShadows.subtle,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.water_drop_rounded,
                        color: AppColors.primaryGreen,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Water Intake: ${repo.todayWaterMl} / ${repo.waterGoalMl} ml',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryGreenDark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: (repo.todayWaterMl / repo.waterGoalMl)
                                    .clamp(0.0, 1.0),
                                minHeight: 6,
                                backgroundColor: Colors.white,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Remove 250 ml water',
                        onPressed: () => repo.addWaterMl(-250),
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: AppColors.primaryGreenDark,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Add 250 ml water',
                        onPressed: () => repo.addWaterMl(250),
                        icon: const Icon(
                          Icons.add_circle,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Meals (${dayLogs.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.headingDark,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.push('/scan'),
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: const Text('Scan Food'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (dayLogs.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.creamSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.creamBorder),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.restaurant_menu_rounded,
                        size: 36,
                        color: AppColors.coral,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No meals logged for this day yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.headingDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Scan a meal photo or quick-add calories to track your daily nutrition.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () => context.push('/scan'),
                            icon: const Icon(Icons.qr_code_scanner, size: 18),
                            label: const Text('Scan Meal'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _openQuickAddDialog,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Quick Add'),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                ...dayLogs.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.divider),
                        boxShadow: AppShadows.subtle,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.creamSurface,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        entry.sourceLabel,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.coralText,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _formatTime(entry.loggedAt),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  entry.foodName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.headingDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'P ${entry.proteinG}g  •  C ${entry.carbsG}g  •  F ${entry.fatG}g',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${entry.caloriesKcal} kcal',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete ${entry.foodName} log',
                            onPressed: () async {
                              await repo.removeMealLog(entry.id);
                              if (!context.mounted) return;
                              showAppSuccessToast(
                                context,
                                'Removed ${entry.foodName} from history',
                              );
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: AppColors.textMuted,
                            ),
                          ),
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
}

class _MacroBarRow extends StatelessWidget {
  const _MacroBarRow({
    required this.label,
    required this.value,
    required this.target,
    required this.color,
  });

  final String label;
  final int value;
  final int target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textBody,
              ),
            ),
            Text(
              '${value}g / ${target}g',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (value / target).clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: AppColors.searchFill,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
