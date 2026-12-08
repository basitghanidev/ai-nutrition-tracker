import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/models/nutrition_models.dart';

class SupabaseSession {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final String email;

  const SupabaseSession({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.email,
  });

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'userId': userId,
    'email': email,
  };

  factory SupabaseSession.fromJson(Map<String, dynamic> json) =>
      SupabaseSession(
        accessToken: json['accessToken'] as String? ?? '',
        refreshToken: json['refreshToken'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
        email: json['email'] as String? ?? '',
      );
}

class SupabaseAuthResult {
  final bool ok;
  final SupabaseSession? session;
  final bool needsEmailConfirmation;
  final String message;

  const SupabaseAuthResult({
    required this.ok,
    this.session,
    this.needsEmailConfirmation = false,
    required this.message,
  });
}

class SupabaseCloudSnapshot {
  final String? name;
  final String? role;
  final int? dailyCalorieGoal;
  final List<MealLogEntry> mealLogs;
  final int? todayWaterMl;
  final List<FoodItem> favoriteFoods;
  final List<String> favoriteRecipeIds;

  const SupabaseCloudSnapshot({
    this.name,
    this.role,
    this.dailyCalorieGoal,
    this.mealLogs = const [],
    this.todayWaterMl,
    this.favoriteFoods = const [],
    this.favoriteRecipeIds = const [],
  });
}

/// Lightweight Supabase Auth + Postgres REST client (`fotfokatsmbggqqwdutw`)
/// compliant with Supabase Row-Level Security policies (`TO authenticated`).
class SupabaseCloudService {
  SupabaseCloudService({
    http.Client? client,
    this.supabaseUrl = defaultUrl,
    this.publishableKey = defaultPublishableKey,
  }) : _client = client ?? http.Client();

  static const String defaultUrl = 'https://fotfokatsmbggqqwdutw.supabase.co';
  static const String defaultPublishableKey =
      'sb_publishable_LtunlF9c-n296JILzMn9_g_NNSOw-2J';

  final http.Client _client;
  final String supabaseUrl;
  final String publishableKey;

  Map<String, String> _baseHeaders([String? bearerToken]) => {
    'apikey': publishableKey,
    'Content-Type': 'application/json',
    if (bearerToken != null && bearerToken.isNotEmpty)
      'Authorization': 'Bearer $bearerToken',
  };

  Future<SupabaseAuthResult> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final uri = Uri.parse('$supabaseUrl/auth/v1/signup');
      final res = await _client
          .post(
            uri,
            headers: _baseHeaders(),
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
              if (fullName != null && fullName.trim().isNotEmpty)
                'data': {'full_name': fullName.trim()},
            }),
          )
          .timeout(const Duration(seconds: 15));

      final data = _decodeMap(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final session = _parseSessionFromAuthResponse(data, email.trim());
        if (session != null) {
          return SupabaseAuthResult(
            ok: true,
            session: session,
            message: 'Account created and signed in.',
          );
        }
        return const SupabaseAuthResult(
          ok: true,
          needsEmailConfirmation: true,
          message:
              'Account created! Check your email to confirm, then sign in.',
        );
      }
      return SupabaseAuthResult(
        ok: false,
        message: _extractError(data, res.statusCode),
      );
    } catch (e) {
      return SupabaseAuthResult(
        ok: false,
        message: 'Could not reach Supabase Auth ($e).',
      );
    }
  }

  Future<SupabaseAuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final uri = Uri.parse('$supabaseUrl/auth/v1/token?grant_type=password');
      final res = await _client
          .post(
            uri,
            headers: _baseHeaders(),
            body: jsonEncode({'email': email.trim(), 'password': password}),
          )
          .timeout(const Duration(seconds: 15));

      final data = _decodeMap(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final session = _parseSessionFromAuthResponse(data, email.trim());
        if (session != null) {
          return SupabaseAuthResult(
            ok: true,
            session: session,
            message: 'Signed in cleanly.',
          );
        }
      }
      return SupabaseAuthResult(
        ok: false,
        message: _extractError(data, res.statusCode),
      );
    } catch (e) {
      return SupabaseAuthResult(
        ok: false,
        message: 'Sign-in network error ($e).',
      );
    }
  }

  Future<SupabaseSession?> refreshSession(String refreshToken) async {
    if (refreshToken.isEmpty) return null;
    try {
      final uri = Uri.parse(
        '$supabaseUrl/auth/v1/token?grant_type=refresh_token',
      );
      final res = await _client
          .post(
            uri,
            headers: _baseHeaders(),
            body: jsonEncode({'refresh_token': refreshToken}),
          )
          .timeout(const Duration(seconds: 12));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = _decodeMap(res.body);
        return _parseSessionFromAuthResponse(data, '');
      }
    } catch (_) {}
    return null;
  }

  Future<void> signOut(String accessToken) async {
    try {
      final uri = Uri.parse('$supabaseUrl/auth/v1/logout');
      await _client
          .post(uri, headers: _baseHeaders(accessToken))
          .timeout(const Duration(seconds: 8));
    } catch (_) {}
  }

  Future<void> upsertProfile(
    SupabaseSession session,
    UserProfile profile,
  ) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/user_profiles?on_conflict=user_id',
    );
    await _client
        .post(
          uri,
          headers: {
            ..._baseHeaders(session.accessToken),
            'Prefer': 'resolution=merge-duplicates',
          },
          body: jsonEncode({
            'user_id': session.userId,
            'name': profile.name,
            'role': profile.role,
            'daily_calorie_goal': profile.dailyCalorieGoal,
            'water_goal_ml': 2000,
          }),
        )
        .timeout(const Duration(seconds: 12));
  }

  Future<void> upsertMealLog(
    SupabaseSession session,
    MealLogEntry entry,
  ) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/meal_logs?on_conflict=user_id,client_id',
    );
    await _client
        .post(
          uri,
          headers: {
            ..._baseHeaders(session.accessToken),
            'Prefer': 'resolution=merge-duplicates',
          },
          body: jsonEncode({
            'user_id': session.userId,
            'client_id': entry.id,
            'food_name': entry.foodName,
            'calories_kcal': entry.caloriesKcal,
            'protein_g': entry.proteinG,
            'fat_g': entry.fatG,
            'carbs_g': entry.carbsG,
            'source_label': entry.sourceLabel,
            'logged_at': entry.loggedAt.toUtc().toIso8601String(),
          }),
        )
        .timeout(const Duration(seconds: 12));
  }

  Future<void> deleteMealLogByClientId(
    SupabaseSession session,
    String clientId,
  ) async {
    final encodedId = Uri.encodeQueryComponent(clientId);
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/meal_logs?user_id=eq.${session.userId}&client_id=eq.$encodedId',
    );
    await _client
        .delete(uri, headers: _baseHeaders(session.accessToken))
        .timeout(const Duration(seconds: 10));
  }

  Future<void> upsertWaterLog(
    SupabaseSession session,
    String dateKey,
    int amountMl,
  ) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/water_logs?on_conflict=user_id,log_date',
    );
    await _client
        .post(
          uri,
          headers: {
            ..._baseHeaders(session.accessToken),
            'Prefer': 'resolution=merge-duplicates',
          },
          body: jsonEncode({
            'user_id': session.userId,
            'log_date': dateKey,
            'amount_ml': amountMl,
          }),
        )
        .timeout(const Duration(seconds: 10));
  }

  Future<void> upsertFavoriteFood(
    SupabaseSession session,
    FoodItem food,
  ) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/favorite_foods?on_conflict=user_id,food_id',
    );
    await _client
        .post(
          uri,
          headers: {
            ..._baseHeaders(session.accessToken),
            'Prefer': 'resolution=merge-duplicates',
          },
          body: jsonEncode({
            'user_id': session.userId,
            'food_id': food.id,
            'food_payload': food.toJson(),
          }),
        )
        .timeout(const Duration(seconds: 10));
  }

  Future<void> deleteFavoriteFood(
    SupabaseSession session,
    String foodId,
  ) async {
    final encodedId = Uri.encodeQueryComponent(foodId);
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/favorite_foods?user_id=eq.${session.userId}&food_id=eq.$encodedId',
    );
    await _client
        .delete(uri, headers: _baseHeaders(session.accessToken))
        .timeout(const Duration(seconds: 10));
  }

  Future<void> upsertFavoriteRecipe(
    SupabaseSession session,
    String recipeId,
  ) async {
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/favorite_recipes?on_conflict=user_id,recipe_id',
    );
    await _client
        .post(
          uri,
          headers: {
            ..._baseHeaders(session.accessToken),
            'Prefer': 'resolution=merge-duplicates',
          },
          body: jsonEncode({'user_id': session.userId, 'recipe_id': recipeId}),
        )
        .timeout(const Duration(seconds: 10));
  }

  Future<void> deleteFavoriteRecipe(
    SupabaseSession session,
    String recipeId,
  ) async {
    final encodedId = Uri.encodeQueryComponent(recipeId);
    final uri = Uri.parse(
      '$supabaseUrl/rest/v1/favorite_recipes?user_id=eq.${session.userId}&recipe_id=eq.$encodedId',
    );
    await _client
        .delete(uri, headers: _baseHeaders(session.accessToken))
        .timeout(const Duration(seconds: 10));
  }

  Future<SupabaseCloudSnapshot?> fetchCloudSnapshot(
    SupabaseSession session,
    String todayKey,
  ) async {
    try {
      final headers = _baseHeaders(session.accessToken);

      final profRes = await _client
          .get(
            Uri.parse(
              '$supabaseUrl/rest/v1/user_profiles?user_id=eq.${session.userId}&select=*',
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 12));
      if (profRes.statusCode == 401) return null;

      final mealRes = await _client
          .get(
            Uri.parse(
              '$supabaseUrl/rest/v1/meal_logs?user_id=eq.${session.userId}&order=logged_at.desc&limit=100',
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 12));

      final waterRes = await _client
          .get(
            Uri.parse(
              '$supabaseUrl/rest/v1/water_logs?user_id=eq.${session.userId}&log_date=eq.$todayKey&select=amount_ml',
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 12));

      final favFoodRes = await _client
          .get(
            Uri.parse(
              '$supabaseUrl/rest/v1/favorite_foods?user_id=eq.${session.userId}&select=food_payload',
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 12));

      final favRecRes = await _client
          .get(
            Uri.parse(
              '$supabaseUrl/rest/v1/favorite_recipes?user_id=eq.${session.userId}&select=recipe_id',
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 12));

      final profList = _decodeList(profRes.body);
      final profRow = profList.isNotEmpty ? profList.first : null;

      final mealList = _decodeList(mealRes.body)
          .map(
            (row) => MealLogEntry(
              id: (row['client_id'] as String?)?.isNotEmpty == true
                  ? row['client_id'] as String
                  : (row['id']?.toString() ?? ''),
              foodName: row['food_name'] as String? ?? 'Meal',
              caloriesKcal: (row['calories_kcal'] as num?)?.toInt() ?? 0,
              proteinG: (row['protein_g'] as num?)?.toInt() ?? 0,
              fatG: (row['fat_g'] as num?)?.toInt() ?? 0,
              carbsG: (row['carbs_g'] as num?)?.toInt() ?? 0,
              loggedAt:
                  DateTime.tryParse(
                    row['logged_at'] as String? ?? '',
                  )?.toLocal() ??
                  DateTime.now(),
              sourceLabel: row['source_label'] as String? ?? 'Cloud',
            ),
          )
          .toList();

      final waterList = _decodeList(waterRes.body);
      final waterMl = waterList.isNotEmpty
          ? (waterList.first['amount_ml'] as num?)?.toInt()
          : null;

      final favFoods = _decodeList(favFoodRes.body)
          .map((r) => r['food_payload'])
          .whereType<Map<String, dynamic>>()
          .map(FoodItem.fromJson)
          .toList();

      final favRecipeIds = _decodeList(
        favRecRes.body,
      ).map((r) => r['recipe_id'] as String?).whereType<String>().toList();

      return SupabaseCloudSnapshot(
        name: profRow?['name'] as String?,
        role: profRow?['role'] as String?,
        dailyCalorieGoal: (profRow?['daily_calorie_goal'] as num?)?.toInt(),
        mealLogs: mealList,
        todayWaterMl: waterMl,
        favoriteFoods: favFoods,
        favoriteRecipeIds: favRecipeIds,
      );
    } catch (_) {
      return null;
    }
  }

  SupabaseSession? _parseSessionFromAuthResponse(
    Map<String, dynamic> data,
    String fallbackEmail,
  ) {
    final accessToken = data['access_token'] as String?;
    final user = data['user'] as Map<String, dynamic>?;
    final userId = user?['id'] as String?;
    if (accessToken == null ||
        accessToken.isEmpty ||
        userId == null ||
        userId.isEmpty) {
      return null;
    }
    return SupabaseSession(
      accessToken: accessToken,
      refreshToken: data['refresh_token'] as String? ?? '',
      userId: userId,
      email: (user?['email'] as String?) ?? fallbackEmail,
    );
  }

  Map<String, dynamic> _decodeMap(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return const {};
    }
  }

  List<Map<String, dynamic>> _decodeList(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {}
    return const [];
  }

  String _extractError(Map<String, dynamic> data, int statusCode) {
    final msg =
        (data['msg'] ??
                data['error_description'] ??
                data['message'] ??
                data['error'])
            ?.toString();
    if (msg != null && msg.trim().isNotEmpty) return msg;
    return 'Authentication failed (HTTP $statusCode).';
  }
}
