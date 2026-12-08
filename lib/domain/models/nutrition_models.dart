// Domain models for the kcal Nutrition & AI Food Scanner app.

enum FoodCategory { fruits, vegetables, snacks, meals }

class IngredientTag {
  final String name;
  final String? iconAsset;

  const IngredientTag({required this.name, this.iconAsset});

  Map<String, dynamic> toJson() => {'name': name, 'iconAsset': iconAsset};

  factory IngredientTag.fromJson(Map<String, dynamic> json) => IngredientTag(
    name: json['name'] as String? ?? '',
    iconAsset: json['iconAsset'] as String?,
  );
}

class FoodItem {
  final String id;
  final String name;
  final FoodCategory category;
  final int proteinG;
  final int caloriesKcal;
  final int fatG;
  final int carbsG;
  final String description;
  final String iconAsset;
  final String? photoAsset;
  final String? imageUrl;
  final List<IngredientTag> ingredients;
  final String? food101Label;
  final int fiberG;
  final int sugarG;
  final int sodiumMg;
  final String servingSize;

  const FoodItem({
    required this.id,
    required this.name,
    required this.category,
    required this.proteinG,
    required this.caloriesKcal,
    required this.fatG,
    required this.carbsG,
    required this.description,
    required this.iconAsset,
    this.photoAsset,
    this.imageUrl,
    this.ingredients = const [],
    this.food101Label,
    this.fiberG = 3,
    this.sugarG = 4,
    this.sodiumMg = 240,
    this.servingSize = '1 serving (~250g)',
  });

  FoodItem scaled(double factor) => FoodItem(
    id: id,
    name: name,
    category: category,
    proteinG: (proteinG * factor).round(),
    caloriesKcal: (caloriesKcal * factor).round(),
    fatG: (fatG * factor).round(),
    carbsG: (carbsG * factor).round(),
    description: description,
    iconAsset: iconAsset,
    photoAsset: photoAsset,
    imageUrl: imageUrl,
    ingredients: ingredients,
    food101Label: food101Label,
    fiberG: (fiberG * factor).round(),
    sugarG: (sugarG * factor).round(),
    sodiumMg: (sodiumMg * factor).round(),
    servingSize: factor == 1.0 ? servingSize : '${factor}x ($servingSize)',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category.name,
    'proteinG': proteinG,
    'caloriesKcal': caloriesKcal,
    'fatG': fatG,
    'carbsG': carbsG,
    'description': description,
    'iconAsset': iconAsset,
    'photoAsset': photoAsset,
    'imageUrl': imageUrl,
    'food101Label': food101Label,
    'fiberG': fiberG,
    'sugarG': sugarG,
    'sodiumMg': sodiumMg,
    'servingSize': servingSize,
    'ingredients': ingredients.map((e) => e.toJson()).toList(),
  };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
    id: json['id'] as String,
    name: json['name'] as String,
    category: FoodCategory.values.firstWhere(
      (c) => c.name == json['category'],
      orElse: () => FoodCategory.meals,
    ),
    proteinG: (json['proteinG'] as num?)?.toInt() ?? 0,
    caloriesKcal: (json['caloriesKcal'] as num?)?.toInt() ?? 0,
    fatG: (json['fatG'] as num?)?.toInt() ?? 0,
    carbsG: (json['carbsG'] as num?)?.toInt() ?? 0,
    description: json['description'] as String? ?? '',
    iconAsset:
        json['iconAsset'] as String? ??
        'assets/images/illustrations/result_burger.svg',
    photoAsset: json['photoAsset'] as String?,
    imageUrl: json['imageUrl'] as String?,
    food101Label: json['food101Label'] as String?,
    fiberG: (json['fiberG'] as num?)?.toInt() ?? 3,
    sugarG: (json['sugarG'] as num?)?.toInt() ?? 4,
    sodiumMg: (json['sodiumMg'] as num?)?.toInt() ?? 240,
    servingSize: json['servingSize'] as String? ?? '1 serving (~250g)',
    ingredients:
        (json['ingredients'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(IngredientTag.fromJson)
            .toList() ??
        const [],
  );
}

class RecipeItem {
  final String id;
  final String title;
  final int caloriesKcal;
  final String subtitle;
  final String? svgAsset;
  final bool useTandooriComposite;
  final String? photoAsset;
  final List<String> ingredients;
  final List<String> steps;

  const RecipeItem({
    required this.id,
    required this.title,
    required this.caloriesKcal,
    required this.subtitle,
    this.svgAsset,
    this.useTandooriComposite = false,
    this.photoAsset,
    this.ingredients = const [],
    this.steps = const [],
  });
}

class ArticleItem {
  final String id;
  final String tag;
  final String title;
  final String summary;
  final String body;
  final bool hasBurgerIllustration;
  final String? photoAsset;

  const ArticleItem({
    required this.id,
    required this.tag,
    required this.title,
    required this.summary,
    required this.body,
    this.hasBurgerIllustration = false,
    this.photoAsset,
  });
}

class MealLogEntry {
  final String id;
  final String foodName;
  final int caloriesKcal;
  final int proteinG;
  final int fatG;
  final int carbsG;
  final DateTime loggedAt;
  final String sourceLabel;

  const MealLogEntry({
    required this.id,
    required this.foodName,
    required this.caloriesKcal,
    required this.proteinG,
    required this.fatG,
    required this.carbsG,
    required this.loggedAt,
    required this.sourceLabel,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'foodName': foodName,
    'caloriesKcal': caloriesKcal,
    'proteinG': proteinG,
    'fatG': fatG,
    'carbsG': carbsG,
    'loggedAt': loggedAt.toIso8601String(),
    'sourceLabel': sourceLabel,
  };

  factory MealLogEntry.fromJson(Map<String, dynamic> json) => MealLogEntry(
    id: json['id'] as String,
    foodName: json['foodName'] as String,
    caloriesKcal: json['caloriesKcal'] as int,
    proteinG: json['proteinG'] as int,
    fatG: json['fatG'] as int,
    carbsG: json['carbsG'] as int,
    loggedAt: DateTime.parse(json['loggedAt'] as String),
    sourceLabel: json['sourceLabel'] as String? ?? 'Logged',
  );
}

class UserProfile {
  final String name;
  final String role;
  final String avatarAsset;
  final String? avatarBase64;
  final bool isPro;
  final int dailyCalorieGoal;

  const UserProfile({
    required this.name,
    required this.role,
    required this.avatarAsset,
    this.avatarBase64,
    required this.isPro,
    required this.dailyCalorieGoal,
  });

  UserProfile copyWith({
    String? name,
    String? role,
    String? avatarAsset,
    String? avatarBase64,
    bool clearAvatarBase64 = false,
    bool? isPro,
    int? dailyCalorieGoal,
  }) {
    return UserProfile(
      name: name ?? this.name,
      role: role ?? this.role,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      avatarBase64: clearAvatarBase64
          ? null
          : (avatarBase64 ?? this.avatarBase64),
      isPro: isPro ?? this.isPro,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
    );
  }
}

class FoodPrediction {
  final String label;
  final String displayName;
  final double confidence;
  final FoodItem foodItem;
  final String inferenceSource;

  const FoodPrediction({
    required this.label,
    required this.displayName,
    required this.confidence,
    required this.foodItem,
    required this.inferenceSource,
  });
}

class FoodScanResult {
  final List<FoodPrediction> predictions;
  final String inferenceSource;
  final bool isLiveAi;
  final String? notice;
  final bool isExplicitNonFood;

  const FoodScanResult({
    required this.predictions,
    required this.inferenceSource,
    required this.isLiveAi,
    this.notice,
    this.isExplicitNonFood = false,
  });

  FoodPrediction get primary => predictions.first;

  /// Returns true when the model explicitly flags non-food, or when a
  /// closed-set Food-101 classifier outputs flat, low-confidence noise.
  bool get isLowConfidence {
    if (isExplicitNonFood || predictions.isEmpty) return true;
    return predictions.first.confidence < 0.12;
  }
}
