import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/nutrition_models.dart';
import '../services/open_food_facts_service.dart';
import '../services/preferences_service.dart';
import '../services/supabase_cloud_service.dart';
import 'nutrition_catalog.dart';

/// Single source of truth for app state: favorites, catalog, weekly progress,
/// user profile, live nutrition search, and Supabase cloud sync.
class NutritionRepository extends ChangeNotifier {
  NutritionRepository({
    required PreferencesService preferencesService,
    OpenFoodFactsService? openFoodFactsService,
    SupabaseCloudService? cloudService,
  }) : _prefs = preferencesService,
       _offService = openFoodFactsService ?? OpenFoodFactsService(),
       _cloud = cloudService ?? SupabaseCloudService();

  final PreferencesService _prefs;
  final OpenFoodFactsService _offService;
  final SupabaseCloudService _cloud;

  List<FoodItem> _customFoods = [];
  List<String> _favoriteFoodIds = [
    'cupcake',
    'hamburger',
    'pizza',
    'cookie',
    'hotdog',
  ];
  List<String> _favoriteRecipeIds = [
    'chopped-spring-ramen',
    'chicken-tandoori',
  ];
  List<MealLogEntry> _mealLogs = [];
  UserProfile _profile = const UserProfile(
    name: 'Shambhavi Mishra',
    role: 'Food Blogger',
    avatarAsset: 'assets/images/photos/profile_avatar.png',
    isPro: true,
    dailyCalorieGoal: 2000,
  );

  bool _initialized = false;
  bool _onboardingSeen = false;
  String _hfToken = '';
  String _hfLocalEndpoint = 'http://127.0.0.1:8000/predict';
  bool _useLocalServer = false;
  String _geminiApiKey = '';
  int _todayWaterMl = 0;
  SupabaseSession? _cloudSession;
  bool _isSyncing = false;
  DateTime? _lastSyncedAt;

  bool get initialized => _initialized;
  bool get onboardingSeen => _onboardingSeen;
  UserProfile get profile => _profile;
  String get firstName => _profile.name.split(' ').first;
  String get hfToken => _hfToken;
  String get hfLocalEndpoint => _hfLocalEndpoint;
  bool get useLocalServer => _useLocalServer;
  String get geminiApiKey => _geminiApiKey;
  int get todayWaterMl => _todayWaterMl;
  int get waterGoalMl => 2000;
  bool get isSignedIn => _cloudSession != null;
  String? get cloudEmail => _cloudSession?.email;
  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  static String _dayKey(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  List<FoodItem> get allFoods => [
    ...NutritionCatalog.initialFoods,
    ..._customFoods,
  ];
  List<RecipeItem> get allRecipes => NutritionCatalog.recipes;
  List<ArticleItem> get articles => NutritionCatalog.articles;
  List<String> get trendingQueries => NutritionCatalog.trendingQueries;

  List<FoodItem> get favoriteFoods =>
      allFoods.where((f) => _favoriteFoodIds.contains(f.id)).toList();

  List<RecipeItem> get favoriteRecipes =>
      allRecipes.where((r) => _favoriteRecipeIds.contains(r.id)).toList();

  List<MealLogEntry> get mealLogs => List.unmodifiable(_mealLogs);

  int get todayCalories {
    final now = DateTime.now();
    return _mealLogs
        .where(
          (e) =>
              e.loggedAt.year == now.year &&
              e.loggedAt.month == now.month &&
              e.loggedAt.day == now.day,
        )
        .fold(0, (sum, e) => sum + e.caloriesKcal);
  }

  ({int protein, int fat, int carbs}) get todayMacros {
    final now = DateTime.now();
    final today = _mealLogs.where(
      (e) =>
          e.loggedAt.year == now.year &&
          e.loggedAt.month == now.month &&
          e.loggedAt.day == now.day,
    );
    return (
      protein: today.fold(0, (s, e) => s + e.proteinG),
      fat: today.fold(0, (s, e) => s + e.fatG),
      carbs: today.fold(0, (s, e) => s + e.carbsG),
    );
  }

  List<MealLogEntry> logsForDay(DateTime day) {
    return _mealLogs
        .where(
          (e) =>
              e.loggedAt.year == day.year &&
              e.loggedAt.month == day.month &&
              e.loggedAt.day == day.day,
        )
        .toList();
  }

  int caloriesForDay(DateTime day) =>
      logsForDay(day).fold(0, (sum, e) => sum + e.caloriesKcal);

  ({int protein, int fat, int carbs}) macrosForDay(DateTime day) {
    final dayLogs = logsForDay(day);
    return (
      protein: dayLogs.fold(0, (s, e) => s + e.proteinG),
      fat: dayLogs.fold(0, (s, e) => s + e.fatG),
      carbs: dayLogs.fold(0, (s, e) => s + e.carbsG),
    );
  }

  /// Returns 7-day calorie totals ordered oldest -> today.
  List<({DateTime day, int calories})> get weeklyCaloriesByDay {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final day = todayStart.subtract(Duration(days: 6 - i));
      final total = _mealLogs
          .where(
            (e) =>
                e.loggedAt.year == day.year &&
                e.loggedAt.month == day.month &&
                e.loggedAt.day == day.day,
          )
          .fold(0, (sum, e) => sum + e.caloriesKcal);
      return (day: day, calories: total);
    });
  }

  Future<void> init() async {
    if (_initialized) return;
    _onboardingSeen = await _prefs.getOnboardingSeen();
    _customFoods = await _prefs.getCustomFoods();
    _favoriteFoodIds =
        await _prefs.getFavoriteFoodIds() ?? List.of(_favoriteFoodIds);
    _favoriteRecipeIds =
        await _prefs.getFavoriteRecipeIds() ?? List.of(_favoriteRecipeIds);
    _mealLogs = await _prefs.getMealLogs();
    if (_mealLogs.isEmpty) {
      _mealLogs = _seedWeeklyLogs();
      await _prefs.saveMealLogs(_mealLogs);
    }
    _profile = await _prefs.getUserProfile();
    _hfToken = await _prefs.getHfToken();
    _hfLocalEndpoint = await _prefs.getHfLocalEndpoint();
    _useLocalServer = await _prefs.getUseLocalServer();
    _geminiApiKey = await _prefs.getGeminiApiKey();
    _todayWaterMl = await _prefs.getWaterMlForDate(_dayKey(DateTime.now()));
    _cloudSession = await _prefs.getSupabaseSession();
    _initialized = true;
    notifyListeners();
    if (_cloudSession != null) {
      unawaited(syncNow());
    }
  }

  Future<void> addWaterMl(int deltaMl) async {
    _todayWaterMl = (_todayWaterMl + deltaMl).clamp(0, 6000);
    await _prefs.setWaterMlForDate(_dayKey(DateTime.now()), _todayWaterMl);
    notifyListeners();
    final session = _cloudSession;
    if (session != null) {
      unawaited(
        _runAuthed(
          (s) =>
              _cloud.upsertWaterLog(s, _dayKey(DateTime.now()), _todayWaterMl),
        ),
      );
    }
  }

  List<MealLogEntry> _seedWeeklyLogs() {
    final now = DateTime.now();
    return [
      MealLogEntry(
        id: 'seed_1',
        foodName: 'Chopped Spring Ramen',
        caloriesKcal: 250,
        proteinG: 14,
        fatG: 6,
        carbsG: 35,
        loggedAt: now.subtract(const Duration(days: 2)),
        sourceLabel: 'Recipe',
      ),
      MealLogEntry(
        id: 'seed_2',
        foodName: 'Chicken Tandoori',
        caloriesKcal: 450,
        proteinG: 38,
        fatG: 14,
        carbsG: 18,
        loggedAt: now.subtract(const Duration(days: 1)),
        sourceLabel: 'Recipe',
      ),
      MealLogEntry(
        id: 'seed_3',
        foodName: 'Fresh Strawberries',
        caloriesKcal: 120,
        proteinG: 2,
        fatG: 1,
        carbsG: 28,
        loggedAt: now,
        sourceLabel: 'Breakfast',
      ),
    ];
  }

  Future<void> completeOnboarding() async {
    _onboardingSeen = true;
    await _prefs.setOnboardingSeen(true);
    notifyListeners();
  }

  Future<void> resetOnboarding() async {
    _onboardingSeen = false;
    await _prefs.setOnboardingSeen(false);
    notifyListeners();
  }

  bool isFoodFavorite(String id) => _favoriteFoodIds.contains(id);

  bool isRecipeFavorite(String id) => _favoriteRecipeIds.contains(id);

  Future<void> _ensureCustomFoodStored(FoodItem item) async {
    if (!allFoods.any((f) => f.id == item.id)) {
      _customFoods = [..._customFoods, item];
      await _prefs.saveCustomFoods(_customFoods);
    }
  }

  Future<void> toggleFavoriteFood(FoodItem item) async {
    await _ensureCustomFoodStored(item);
    final added = !_favoriteFoodIds.contains(item.id);
    if (added) {
      _favoriteFoodIds.add(item.id);
    } else {
      _favoriteFoodIds.remove(item.id);
    }
    await _prefs.setFavoriteFoodIds(_favoriteFoodIds);
    notifyListeners();
    if (_cloudSession != null) {
      unawaited(
        _runAuthed(
          (s) => added
              ? _cloud.upsertFavoriteFood(s, item)
              : _cloud.deleteFavoriteFood(s, item.id),
        ),
      );
    }
  }

  Future<void> addFavoriteFood(FoodItem item) async {
    await _ensureCustomFoodStored(item);
    if (!_favoriteFoodIds.contains(item.id)) {
      _favoriteFoodIds.add(item.id);
      await _prefs.setFavoriteFoodIds(_favoriteFoodIds);
      notifyListeners();
      if (_cloudSession != null) {
        unawaited(_runAuthed((s) => _cloud.upsertFavoriteFood(s, item)));
      }
    }
  }

  Future<void> toggleFavoriteRecipe(String recipeId) async {
    final added = !_favoriteRecipeIds.contains(recipeId);
    if (added) {
      _favoriteRecipeIds.add(recipeId);
    } else {
      _favoriteRecipeIds.remove(recipeId);
    }
    await _prefs.setFavoriteRecipeIds(_favoriteRecipeIds);
    notifyListeners();
    if (_cloudSession != null) {
      unawaited(
        _runAuthed(
          (s) => added
              ? _cloud.upsertFavoriteRecipe(s, recipeId)
              : _cloud.deleteFavoriteRecipe(s, recipeId),
        ),
      );
    }
  }

  Future<void> logMeal(FoodItem item, {String sourceLabel = 'AI Scan'}) async {
    final entry = MealLogEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      foodName: item.name,
      caloriesKcal: item.caloriesKcal,
      proteinG: item.proteinG,
      fatG: item.fatG,
      carbsG: item.carbsG,
      loggedAt: DateTime.now(),
      sourceLabel: sourceLabel,
    );
    _mealLogs = [entry, ..._mealLogs];
    await _prefs.saveMealLogs(_mealLogs);
    notifyListeners();
    if (_cloudSession != null) {
      unawaited(_runAuthed((s) => _cloud.upsertMealLog(s, entry)));
    }
  }

  Future<void> removeMealLog(String id) async {
    _mealLogs = _mealLogs.where((e) => e.id != id).toList();
    await _prefs.saveMealLogs(_mealLogs);
    notifyListeners();
    if (_cloudSession != null) {
      unawaited(_runAuthed((s) => _cloud.deleteMealLogByClientId(s, id)));
    }
  }

  Future<void> updateProfile({
    required String name,
    required String role,
    required int dailyCalorieGoal,
    String? avatarBase64,
  }) async {
    _profile = _profile.copyWith(
      name: name,
      role: role,
      dailyCalorieGoal: dailyCalorieGoal,
      avatarBase64: avatarBase64,
    );
    await _prefs.saveUserProfile(_profile);
    notifyListeners();
    if (_cloudSession != null) {
      unawaited(_runAuthed((s) => _cloud.upsertProfile(s, _profile)));
    }
  }

  Future<({bool ok, String message, bool needsEmailConfirmation})>
  signUpWithEmail(String email, String password) async {
    final res = await _cloud.signUp(
      email: email,
      password: password,
      fullName: _profile.name,
    );
    if (!res.ok) {
      return (ok: false, message: res.message, needsEmailConfirmation: false);
    }
    if (res.session != null) {
      _cloudSession = res.session;
      await _prefs.saveSupabaseSession(_cloudSession);
      await _pushLocalToCloud(res.session!);
      _lastSyncedAt = DateTime.now();
      notifyListeners();
    }
    return (
      ok: true,
      message: res.message,
      needsEmailConfirmation: res.needsEmailConfirmation,
    );
  }

  Future<({bool ok, String message})> signInWithEmail(
    String email,
    String password,
  ) async {
    final res = await _cloud.signIn(email: email, password: password);
    if (!res.ok || res.session == null) {
      return (ok: false, message: res.message);
    }
    _cloudSession = res.session;
    await _prefs.saveSupabaseSession(_cloudSession);
    await syncNow();
    return (ok: true, message: 'Signed in & synced with Supabase.');
  }

  Future<void> signOutCloud() async {
    final session = _cloudSession;
    _cloudSession = null;
    _lastSyncedAt = null;
    await _prefs.saveSupabaseSession(null);
    notifyListeners();
    if (session != null) {
      await _cloud.signOut(session.accessToken);
    }
  }

  Future<({bool ok, String message})> syncNow() async {
    var session = _cloudSession;
    if (session == null) {
      return (ok: false, message: 'Sign in first to sync with cloud.');
    }
    _isSyncing = true;
    notifyListeners();
    try {
      final todayKey = _dayKey(DateTime.now());
      var snap = await _cloud.fetchCloudSnapshot(session, todayKey);
      if (snap == null && session.refreshToken.isNotEmpty) {
        final refreshed = await _cloud.refreshSession(session.refreshToken);
        if (refreshed != null) {
          session = refreshed;
          _cloudSession = refreshed;
          await _prefs.saveSupabaseSession(refreshed);
          snap = await _cloud.fetchCloudSnapshot(session, todayKey);
        }
      }

      if (snap == null) {
        return (ok: false, message: 'Cloud sync unavailable right now.');
      }

      if (snap.name == null && snap.mealLogs.isEmpty) {
        // Brand-new cloud account: seed cloud from local progress.
        await _pushLocalToCloud(session);
      } else {
        if (snap.name != null && snap.name!.trim().isNotEmpty) {
          _profile = _profile.copyWith(
            name: snap.name!,
            role: snap.role ?? _profile.role,
            dailyCalorieGoal:
                snap.dailyCalorieGoal ?? _profile.dailyCalorieGoal,
          );
          await _prefs.saveUserProfile(_profile);
        }
        if (snap.mealLogs.isNotEmpty) {
          final mergedById = <String, MealLogEntry>{
            for (final e in _mealLogs) e.id: e,
            for (final e in snap.mealLogs) e.id: e,
          };
          _mealLogs = mergedById.values.toList()
            ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
          await _prefs.saveMealLogs(_mealLogs);
        }
        if (snap.todayWaterMl != null && snap.todayWaterMl! > _todayWaterMl) {
          _todayWaterMl = snap.todayWaterMl!;
          await _prefs.setWaterMlForDate(todayKey, _todayWaterMl);
        }
        for (final food in snap.favoriteFoods) {
          await _ensureCustomFoodStored(food);
          if (!_favoriteFoodIds.contains(food.id)) {
            _favoriteFoodIds.add(food.id);
          }
        }
        await _prefs.setFavoriteFoodIds(_favoriteFoodIds);
        for (final rid in snap.favoriteRecipeIds) {
          if (!_favoriteRecipeIds.contains(rid)) {
            _favoriteRecipeIds.add(rid);
          }
        }
        await _prefs.setFavoriteRecipeIds(_favoriteRecipeIds);
      }
      _lastSyncedAt = DateTime.now();
      return (ok: true, message: 'Synced cleanly with Supabase.');
    } catch (_) {
      return (ok: false, message: 'Sync paused — offline or timed out.');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _pushLocalToCloud(SupabaseSession session) async {
    await _cloud.upsertProfile(session, _profile);
    await _cloud.upsertWaterLog(
      session,
      _dayKey(DateTime.now()),
      _todayWaterMl,
    );
    for (final entry in _mealLogs.take(30)) {
      await _cloud.upsertMealLog(session, entry);
    }
    for (final food in favoriteFoods) {
      await _cloud.upsertFavoriteFood(session, food);
    }
    for (final rid in _favoriteRecipeIds) {
      await _cloud.upsertFavoriteRecipe(session, rid);
    }
  }

  Future<void> _runAuthed(Future<void> Function(SupabaseSession s) task) async {
    final s = _cloudSession;
    if (s == null) return;
    try {
      await task(s);
      _lastSyncedAt = DateTime.now();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> updateHfSettings({
    required String token,
    required String localEndpoint,
    required bool useLocalServer,
    String? geminiApiKey,
  }) async {
    _hfToken = token.trim();
    _hfLocalEndpoint = localEndpoint.trim();
    _useLocalServer = useLocalServer;
    await _prefs.setHfToken(_hfToken);
    await _prefs.setHfLocalEndpoint(_hfLocalEndpoint);
    await _prefs.setUseLocalServer(_useLocalServer);
    if (geminiApiKey != null) {
      _geminiApiKey = geminiApiKey.trim();
      await _prefs.setGeminiApiKey(_geminiApiKey);
    }
    notifyListeners();
  }

  List<FoodItem> searchFoods(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty || q == 'food') return allFoods;
    return allFoods
        .where(
          (f) =>
              f.name.toLowerCase().contains(q) ||
              f.category.name.toLowerCase().contains(q) ||
              f.description.toLowerCase().contains(q),
        )
        .toList();
  }

  List<RecipeItem> searchRecipes(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty || q == 'food' || q == 'recipes' || q == 'recipe') {
      return allRecipes;
    }
    return allRecipes
        .where(
          (r) =>
              r.title.toLowerCase().contains(q) ||
              r.subtitle.toLowerCase().contains(q) ||
              r.ingredients.any((i) => i.toLowerCase().contains(q)),
        )
        .toList();
  }

  Future<List<FoodItem>> searchOnlineFoods(String query) =>
      _offService.searchFoods(query);
}
