import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/nutrition_models.dart';
import 'supabase_cloud_service.dart';

/// Persists user profile, favorites, custom foods, meal logs, and Hugging Face settings.
class PreferencesService {
  static const _kOnboardingSeen = 'onboarding_seen';
  static const _kFavFoodIds = 'fav_food_ids';
  static const _kFavRecipeIds = 'fav_recipe_ids';
  static const _kCustomFoods = 'custom_foods_v1';
  static const _kMealLogs = 'meal_logs_v1';
  static const _kProfileName = 'profile_name';
  static const _kProfileRole = 'profile_role';
  static const _kProfileAvatarB64 = 'profile_avatar_b64';
  static const _kDailyGoal = 'daily_calorie_goal';
  static const _kHfToken = 'hf_api_token';
  static const _kHfLocalUrl = 'hf_local_endpoint';
  static const _kHfUseLocal = 'hf_use_local_server';
  static const _kGeminiKey = 'gemini_api_key';
  static const _kWaterPrefix = 'water_ml_';
  static const _kSupabaseSession = 'supabase_session_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> getOnboardingSeen() async =>
      (await _prefs).getBool(_kOnboardingSeen) ?? false;

  Future<void> setOnboardingSeen(bool seen) async =>
      (await _prefs).setBool(_kOnboardingSeen, seen);

  Future<List<String>?> getFavoriteFoodIds() async =>
      (await _prefs).getStringList(_kFavFoodIds);

  Future<void> setFavoriteFoodIds(List<String> ids) async =>
      (await _prefs).setStringList(_kFavFoodIds, ids);

  Future<List<String>?> getFavoriteRecipeIds() async =>
      (await _prefs).getStringList(_kFavRecipeIds);

  Future<void> setFavoriteRecipeIds(List<String> ids) async =>
      (await _prefs).setStringList(_kFavRecipeIds, ids);

  Future<List<FoodItem>> getCustomFoods() async {
    final raw = (await _prefs).getString(_kCustomFoods);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(FoodItem.fromJson)
        .toList();
  }

  Future<void> saveCustomFoods(List<FoodItem> foods) async {
    final encoded = jsonEncode(foods.map((e) => e.toJson()).toList());
    await (await _prefs).setString(_kCustomFoods, encoded);
  }

  Future<List<MealLogEntry>> getMealLogs() async {
    final raw = (await _prefs).getString(_kMealLogs);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => MealLogEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveMealLogs(List<MealLogEntry> logs) async {
    final encoded = jsonEncode(logs.map((e) => e.toJson()).toList());
    await (await _prefs).setString(_kMealLogs, encoded);
  }

  Future<UserProfile> getUserProfile() async {
    final p = await _prefs;
    return UserProfile(
      name: p.getString(_kProfileName) ?? 'Shambhavi Mishra',
      role: p.getString(_kProfileRole) ?? 'Food Blogger',
      avatarAsset: 'assets/images/photos/profile_avatar.png',
      avatarBase64: p.getString(_kProfileAvatarB64),
      isPro: true,
      dailyCalorieGoal: p.getInt(_kDailyGoal) ?? 2000,
    );
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final p = await _prefs;
    await p.setString(_kProfileName, profile.name);
    await p.setString(_kProfileRole, profile.role);
    await p.setInt(_kDailyGoal, profile.dailyCalorieGoal);
    if (profile.avatarBase64 != null) {
      await p.setString(_kProfileAvatarB64, profile.avatarBase64!);
    } else {
      await p.remove(_kProfileAvatarB64);
    }
  }

  Future<String> getHfToken() async =>
      (await _prefs).getString(_kHfToken) ?? '';

  Future<void> setHfToken(String token) async =>
      (await _prefs).setString(_kHfToken, token.trim());

  Future<String> getHfLocalEndpoint() async =>
      (await _prefs).getString(_kHfLocalUrl) ?? 'http://127.0.0.1:8000/predict';

  Future<void> setHfLocalEndpoint(String url) async =>
      (await _prefs).setString(_kHfLocalUrl, url.trim());

  Future<bool> getUseLocalServer() async =>
      (await _prefs).getBool(_kHfUseLocal) ?? false;

  Future<void> setUseLocalServer(bool value) async =>
      (await _prefs).setBool(_kHfUseLocal, value);

  Future<String> getGeminiApiKey() async =>
      (await _prefs).getString(_kGeminiKey) ?? '';

  Future<void> setGeminiApiKey(String key) async =>
      (await _prefs).setString(_kGeminiKey, key.trim());

  Future<int> getWaterMlForDate(String dateKey) async =>
      (await _prefs).getInt('$_kWaterPrefix$dateKey') ?? 0;

  Future<void> setWaterMlForDate(String dateKey, int ml) async =>
      (await _prefs).setInt('$_kWaterPrefix$dateKey', ml);

  Future<SupabaseSession?> getSupabaseSession() async {
    final raw = (await _prefs).getString(_kSupabaseSession);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        final s = SupabaseSession.fromJson(map);
        return s.accessToken.isNotEmpty && s.userId.isNotEmpty ? s : null;
      }
    } catch (_) {}
    return null;
  }

  Future<void> saveSupabaseSession(SupabaseSession? session) async {
    final p = await _prefs;
    if (session == null) {
      await p.remove(_kSupabaseSession);
    } else {
      await p.setString(_kSupabaseSession, jsonEncode(session.toJson()));
    }
  }
}
