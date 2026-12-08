import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';

import 'data/repositories/nutrition_repository.dart';
import 'data/services/huggingface_food_service.dart';
import 'data/services/preferences_service.dart';
import 'ui/core/routing/app_router.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/core/widgets/portfolio_showcase_frame.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  runApp(const KcalNutritionApp());
}

class KcalNutritionApp extends StatefulWidget {
  const KcalNutritionApp({
    super.key,
    this.repository,
    this.foodService,
    this.initialLocation = '/',
    this.enableLiveCamera = true,
  });

  final NutritionRepository? repository;
  final HuggingFaceFoodService? foodService;
  final String initialLocation;
  final bool enableLiveCamera;

  @override
  State<KcalNutritionApp> createState() => _KcalNutritionAppState();
}

class _KcalNutritionAppState extends State<KcalNutritionApp> {
  late final NutritionRepository _repository;
  late final HuggingFaceFoodService _foodService;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ??
        NutritionRepository(preferencesService: PreferencesService());
    _foodService = widget.foodService ?? HuggingFaceFoodService();
    _router = buildAppRouter(
      repository: _repository,
      foodService: _foodService,
      initialLocation: widget.initialLocation,
      enableLiveCamera: widget.enableLiveCamera,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'kcal - AI Nutrition Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: _router,
      builder: (context, child) =>
          PortfolioShowcaseFrame(child: child ?? const SizedBox.shrink()),
    );
  }
}
