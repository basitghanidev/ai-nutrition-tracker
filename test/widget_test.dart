import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kcal_nutrition/data/repositories/nutrition_catalog.dart';
import 'package:kcal_nutrition/data/repositories/nutrition_repository.dart';
import 'package:kcal_nutrition/data/services/huggingface_food_service.dart';
import 'package:kcal_nutrition/data/services/open_food_facts_service.dart';
import 'package:kcal_nutrition/data/services/preferences_service.dart';
import 'package:kcal_nutrition/data/services/supabase_cloud_service.dart';
import 'package:kcal_nutrition/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
  });

  testWidgets('Onboarding pages render and navigate to Home', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': false});
    final repo = NutritionRepository(preferencesService: PreferencesService());
    await repo.init();

    await tester.pumpWidget(
      KcalNutritionApp(
        repository: repo,
        initialLocation: '/onboarding',
        enableLiveCamera: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Eat Healthy'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Healthy Recipes'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Track Your Health'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Hello Shambhavi,'), findsOneWidget);
  });

  testWidgets('Home, Search (including No Results), Favorites, and Profile', (
    tester,
  ) async {
    final repo = NutritionRepository(preferencesService: PreferencesService());
    await repo.init();

    await tester.pumpWidget(
      KcalNutritionApp(
        repository: repo,
        initialLocation: '/home',
        enableLiveCamera: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hello Shambhavi,'), findsOneWidget);
    expect(find.text('The pros and cons of fast food.'), findsOneWidget);
    expect(find.text('Choose Your Favorites'), findsOneWidget);
    expect(find.text('Fruits'), findsOneWidget);

    // Search -> No Results Found
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Hot Now'), findsOneWidget);
    expect(find.text('Trending'), findsOneWidget);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Junk Food');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('No Results Found'), findsOneWidget);

    // Favorites -> Food & Recipes tabs
    await tester.tap(find.bySemanticsLabel('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Recipes'), findsOneWidget);

    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    expect(find.text('Chopped Spring Ramen'), findsOneWidget);
    expect(find.text('Chicken Tandoori'), findsOneWidget);

    // Profile
    await tester.tap(find.bySemanticsLabel('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Shambhavi Mishra'), findsOneWidget);
    expect(find.text('Food Blogger'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
  });

  test(
    'HuggingFaceFoodService parses top-3 predictions and tests token',
    () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('whoami-v2')) {
          return http.Response(jsonEncode({'name': 'basit'}), 200);
        }
        expect(request.url.toString(), contains('nateraw/food'));
        return http.Response(
          jsonEncode([
            {'label': 'hamburger', 'score': 0.96},
            {'label': 'pizza', 'score': 0.03},
            {'label': 'hot_dog', 'score': 0.01},
          ]),
          200,
        );
      });

      final service = HuggingFaceFoodService(client: mockClient);
      final scan = await service.classifyFood(
        Uint8List.fromList([1, 2, 3, 4]),
        apiToken: 'hf_test',
      );

      expect(scan.isLiveAi, isTrue);
      expect(scan.predictions.length, 3);
      expect(scan.primary.label, 'hamburger');
      expect(scan.primary.displayName, 'Hamburger');
      expect(scan.primary.confidence, closeTo(0.96, 0.001));
      expect(scan.primary.foodItem.caloriesKcal, 420);

      final authCheck = await service.testConnection(apiToken: 'hf_test');
      expect(authCheck.ok, isTrue);
      expect(authCheck.message, contains('basit'));
    },
  );

  test(
    'HuggingFaceFoodService handles HTTP 402 gracefully without throwing',
    () async {
      final mockClient = MockClient((request) async {
        return http.Response('{"error":"Payment Required"}', 402);
      });
      final service = HuggingFaceFoodService(client: mockClient);
      final scan = await service.classifyFood(
        Uint8List.fromList([1, 2, 3, 4]),
        apiToken: 'hf_test_402',
      );
      expect(scan.predictions, isNotEmpty);
      expect(scan.notice, contains('402'));
    },
  );

  test('OpenFoodFactsService parses live search hits', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'hits': [
            {
              'code': '12345',
              'product_name': 'Rolled Oats',
              'brands': 'Quaker',
              'nutriments': {
                'energy-kcal_100g': 375,
                'proteins_100g': 14,
                'fat_100g': 7,
                'carbohydrates_100g': 59,
              },
            },
          ],
        }),
        200,
      );
    });

    final off = OpenFoodFactsService(client: mockClient);
    final items = await off.searchFoods('oatmeal');
    expect(items.length, 1);
    expect(items.first.name, 'Rolled Oats');
    expect(items.first.caloriesKcal, 375);
    expect(items.first.proteinG, 14);
  });

  test('NutritionCatalog resolves any Food-101 label', () {
    final padThai = NutritionCatalog.resolveFood101Label('pad_thai');
    expect(padThai.name, 'Pad Thai');
    expect(padThai.caloriesKcal, greaterThan(0));
  });

  testWidgets(
    'Scan screen classifies food, scales portion, and saves favorite',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'onboarding_seen': true,
        'hf_api_token': 'hf_test',
      });
      final repo = NutritionRepository(
        preferencesService: PreferencesService(),
      );
      await repo.init();

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode([
            {'label': 'ramen', 'score': 0.98},
            {'label': 'pho', 'score': 0.02},
          ]),
          200,
        );
      });
      final foodService = HuggingFaceFoodService(client: mockClient);

      await tester.pumpWidget(
        KcalNutritionApp(
          repository: repo,
          foodService: foodService,
          initialLocation: '/home',
          enableLiveCamera: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Scan Food'));
      await tester.pumpAndSettle();
      expect(find.text('AI Food Scanner • HF Food-101'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Scan and identify food'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      expect(find.text('410'), findsOneWidget);
      expect(find.text('Nutrition Facts Table'), findsOneWidget);
      expect(find.byType(Image), findsWidgets);
      expect(find.text('2.0x'), findsOneWidget);

      await tester.ensureVisible(find.text('2.0x'));
      await tester.tap(find.text('2.0x'));
      await tester.pumpAndSettle();
      expect(find.text('820'), findsOneWidget);

      await tester.ensureVisible(find.text('Add To Favorites'));
      await tester.tap(find.text('Add To Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('Log Meal (Lunch)'), findsOneWidget);
      expect(find.text('Added to Lunch & Favorites'), findsOneWidget);
    },
  );

  testWidgets(
    'Low-confidence non-food scan triggers guard instead of guessing food',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'onboarding_seen': true,
        'hf_api_token': 'hf_test',
      });
      final repo = NutritionRepository(
        preferencesService: PreferencesService(),
      );
      await repo.init();

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode([
            {'label': 'macarons', 'score': 0.08},
            {'label': 'cup_cakes', 'score': 0.06},
            {'label': 'ice_cream', 'score': 0.05},
          ]),
          200,
        );
      });
      final foodService = HuggingFaceFoodService(client: mockClient);

      await tester.pumpWidget(
        KcalNutritionApp(
          repository: repo,
          foodService: foodService,
          initialLocation: '/home',
          enableLiveCamera: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Scan Food'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Scan and identify food'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Food Clearly Detected'), findsOneWidget);
      expect(find.text('Retake Photo'), findsOneWidget);
      expect(find.text('Search Food Manually'), findsOneWidget);
      expect(find.text('Steamed White Rice'), findsNothing);
    },
  );

  testWidgets('Scan Hamburger reference preset shows hamburger data cleanly', (
    tester,
  ) async {
    final repo = NutritionRepository(preferencesService: PreferencesService());
    await repo.init();

    await tester.pumpWidget(
      KcalNutritionApp(
        repository: repo,
        initialLocation: '/scan',
        enableLiveCamera: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hamburger'), findsOneWidget);
    await tester.tap(find.text('Hamburger'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hamburger'), findsWidgets);
    expect(find.text('420'), findsOneWidget);
    expect(find.text('Nutrition Facts Table'), findsOneWidget);
  });

  testWidgets('Home opens Daily History & Water Tracker updates calories', (
    tester,
  ) async {
    final repo = NutritionRepository(preferencesService: PreferencesService());
    await repo.init();

    await tester.pumpWidget(
      KcalNutritionApp(
        repository: repo,
        initialLocation: '/home',
        enableLiveCamera: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Meal History'), findsOneWidget);
    await tester.ensureVisible(find.text('Meal History'));
    await tester.tap(find.text('Meal History'));
    await tester.pumpAndSettle();

    expect(find.text('DAILY CALORIES & HISTORY'), findsOneWidget);
    expect(find.text('7-Day Calorie History'), findsOneWidget);
    expect(find.text('Water Intake: 0 / 2000 ml'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Add 250 ml water'));
    await tester.tap(find.byTooltip('Add 250 ml water'));
    await tester.pumpAndSettle();
    expect(find.text('Water Intake: 250 / 2000 ml'), findsOneWidget);
  });

  test(
    'Gemini Vision parser extracts Nutrition Facts Table and non-food flag',
    () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'is_food': true,
                        'dish_name': 'Chicken Biryani',
                        'category': 'meals',
                        'serving_size': '1 plate (~350g)',
                        'calories_kcal': 485,
                        'protein_g': 26,
                        'carbs_g': 54,
                        'fat_g': 16,
                        'fiber_g': 4,
                        'sugar_g': 3,
                        'sodium_mg': 610,
                        'confidence': 0.95,
                        'ingredients': ['Basmati Rice', 'Chicken', 'Spices'],
                        'description':
                            'Aromatic spiced rice with tender chicken.',
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      });
      final service = HuggingFaceFoodService(client: mockClient);
      final res = await service.classifyFood(
        Uint8List.fromList([1, 2, 3]),
        geminiApiKey: 'AIza_test',
      );
      expect(res.isLowConfidence, isFalse);
      expect(res.primary.displayName, 'Chicken Biryani');
      expect(res.primary.foodItem.caloriesKcal, 485);
      expect(res.primary.foodItem.fiberG, 4);
      expect(res.primary.foodItem.sodiumMg, 610);
      expect(res.primary.foodItem.servingSize, '1 plate (~350g)');
    },
  );

  test(
    'SupabaseCloudService authenticates and syncs meal logs via MockClient',
    () async {
      final mockClient = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/auth/v1/token')) {
          return http.Response(
            jsonEncode({
              'access_token': 'jwt_test_123',
              'refresh_token': 'ref_test_123',
              'user': {'id': 'user_uuid_1', 'email': 'basit@example.com'},
            }),
            200,
          );
        }
        if (path.endsWith('/auth/v1/signup')) {
          return http.Response(
            jsonEncode({
              'user': {'id': 'user_uuid_1', 'email': 'basit@example.com'},
            }),
            200,
          );
        }
        if (path.contains('/rest/v1/user_profiles') &&
            request.method == 'GET') {
          return http.Response(
            jsonEncode([
              {
                'name': 'Basit Ghani',
                'role': 'Full-Stack Dev',
                'daily_calorie_goal': 2200,
              },
            ]),
            200,
          );
        }
        if (path.contains('/rest/v1/meal_logs') && request.method == 'GET') {
          return http.Response(
            jsonEncode([
              {
                'client_id': 'cloud_meal_1',
                'food_name': 'Grilled Salmon',
                'calories_kcal': 365,
                'protein_g': 34,
                'fat_g': 22,
                'carbs_g': 4,
                'source_label': 'Dinner',
                'logged_at': DateTime.now().toUtc().toIso8601String(),
              },
            ]),
            200,
          );
        }
        if (request.method == 'GET') {
          return http.Response('[]', 200);
        }
        return http.Response('[]', 201);
      });

      final cloud = SupabaseCloudService(client: mockClient);
      final repo = NutritionRepository(
        preferencesService: PreferencesService(),
        cloudService: cloud,
      );
      await repo.init();

      final signUpRes = await repo.signUpWithEmail(
        'basit@example.com',
        'secret123',
      );
      expect(signUpRes.ok, isTrue);
      expect(signUpRes.needsEmailConfirmation, isTrue);

      final signInRes = await repo.signInWithEmail(
        'basit@example.com',
        'secret123',
      );
      expect(signInRes.ok, isTrue);
      expect(repo.isSignedIn, isTrue);
      expect(repo.cloudEmail, 'basit@example.com');
      expect(repo.profile.name, 'Basit Ghani');
      expect(repo.profile.dailyCalorieGoal, 2200);
      expect(repo.mealLogs.any((m) => m.foodName == 'Grilled Salmon'), isTrue);
    },
  );
}
