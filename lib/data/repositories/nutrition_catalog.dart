import '../../domain/models/nutrition_models.dart';

/// Curated catalog matching the Figma screens plus nutrition mappings for
/// the open-source Hugging Face `nateraw/food` (Food-101) model labels.
abstract final class NutritionCatalog {
  static const List<ArticleItem> articles = [
    ArticleItem(
      id: 'fast-food-pros-cons',
      tag: 'A R T I C L E',
      title: 'The pros and cons of fast food.',
      summary:
          'Understand how fast food affects daily macros, energy levels, and smarter swaps when eating on the go.',
      body:
          'Fast food offers quick convenience and predictable portions, making it easy to fit into busy schedules. However, ultra-processed meals often pack excess sodium, saturated fats, and refined carbs.\n\n'
          'To strike a healthy balance: pair grilled protein choices with fresh greens, swap sugary sodas for water, and track your weekly macro balance using kcal AI food scanning.',
      hasBurgerIllustration: true,
      photoAsset: 'assets/images/photos/article_fastfood_vs_healthy.jpg',
    ),
    ArticleItem(
      id: 'balanced-macros-101',
      tag: 'G U I D E',
      title: 'Balancing protein, carbs, and healthy fats.',
      summary:
          'Learn simple visual plate ratios to hit your daily macro targets without obsessive counting.',
      body:
          'Aim for half your plate filled with fiber-rich vegetables, a quarter with lean protein (fish, chicken, legumes, or tofu), and a quarter with complex carbohydrates.\n\n'
          'Healthy fats like avocado, olive oil, and nuts improve nutrient absorption and keep hunger steady between meals.',
      hasBurgerIllustration: true,
      photoAsset: 'assets/images/photos/cat_fresh_veggies.jpg',
    ),
    ArticleItem(
      id: 'hydration-metabolism',
      tag: 'T I P S',
      title: 'How hydration boosts daily energy.',
      summary:
          'Even mild dehydration slows recovery and mimics hunger cues throughout the day.',
      body:
          'Drinking water 20 minutes before meals supports digestion and helps calibrate natural fullness signals. Pair water-rich fruits and vegetables like cucumber, watermelon, and tomatoes for effortless hydration.',
      hasBurgerIllustration: true,
      photoAsset: 'assets/images/photos/cat_fresh_fruits.jpg',
    ),
  ];

  static const List<FoodItem> initialFoods = [
    FoodItem(
      id: 'cupcake',
      name: 'Berry Cupcake',
      category: FoodCategory.snacks,
      proteinG: 4,
      caloriesKcal: 280,
      fatG: 12,
      carbsG: 39,
      description:
          'Soft vanilla sponge topped with whipped strawberry frosting and rainbow sprinkles. Best enjoyed as an occasional sweet treat.',
      iconAsset: 'assets/images/illustrations/food_cupcake.svg',
      food101Label: 'cup_cakes',
      ingredients: [
        IngredientTag(
          name: 'Flour',
          iconAsset: 'assets/images/illustrations/ing_bread.svg',
        ),
        IngredientTag(
          name: 'Berry',
          iconAsset: 'assets/images/illustrations/ing_tomato.svg',
        ),
      ],
    ),
    FoodItem(
      id: 'hamburger',
      name: 'Hamburger',
      category: FoodCategory.snacks,
      proteinG: 45,
      caloriesKcal: 420,
      fatG: 18,
      carbsG: 34,
      description:
          'A hamburger (also burger for short) is a sandwich consisting of one or more cooked patties of ground meat, usually beef, placed inside a sliced bread roll or bun with fresh tomato and crisp lettuce.',
      iconAsset: 'assets/images/illustrations/food_burger.svg',
      photoAsset: 'assets/images/photos/scan_burger_photo.png',
      food101Label: 'hamburger',
      ingredients: [
        IngredientTag(
          name: 'Bread Bun',
          iconAsset: 'assets/images/illustrations/ing_bread.svg',
        ),
        IngredientTag(
          name: 'Tomato',
          iconAsset: 'assets/images/illustrations/ing_tomato.svg',
        ),
        IngredientTag(
          name: 'Lettuce',
          iconAsset: 'assets/images/illustrations/ing_salad.svg',
        ),
      ],
    ),
    FoodItem(
      id: 'pizza',
      name: 'Cheese Pizza',
      category: FoodCategory.snacks,
      proteinG: 14,
      caloriesKcal: 310,
      fatG: 12,
      carbsG: 36,
      description:
          'Hand-stretched crust baked with crushed San Marzano tomatoes, melted mozzarella, and fresh basil leaves.',
      iconAsset: 'assets/images/illustrations/food_pizza.svg',
      food101Label: 'pizza',
      ingredients: [
        IngredientTag(
          name: 'Crust',
          iconAsset: 'assets/images/illustrations/ing_bread.svg',
        ),
        IngredientTag(
          name: 'Tomato',
          iconAsset: 'assets/images/illustrations/ing_tomato.svg',
        ),
        IngredientTag(
          name: 'Basil',
          iconAsset: 'assets/images/illustrations/ing_salad.svg',
        ),
      ],
    ),
    FoodItem(
      id: 'cookie',
      name: 'Choco Cookie',
      category: FoodCategory.snacks,
      proteinG: 3,
      caloriesKcal: 190,
      fatG: 9,
      carbsG: 25,
      description:
          'Golden baked oat and chocolate chip cookie with crisp edges and a soft chewy center.',
      iconAsset: 'assets/images/illustrations/food_cookie.svg',
      ingredients: [
        IngredientTag(
          name: 'Oats & Flour',
          iconAsset: 'assets/images/illustrations/ing_bread.svg',
        ),
      ],
    ),
    FoodItem(
      id: 'hotdog',
      name: 'Classic Hot Dog',
      category: FoodCategory.snacks,
      proteinG: 12,
      caloriesKcal: 290,
      fatG: 17,
      carbsG: 24,
      description:
          'Grilled sausage served in a toasted bun with cheddar, crisp lettuce, and mustard.',
      iconAsset: 'assets/images/illustrations/food_hotdog.svg',
      food101Label: 'hot_dog',
      ingredients: [
        IngredientTag(
          name: 'Roll',
          iconAsset: 'assets/images/illustrations/ing_bread.svg',
        ),
        IngredientTag(
          name: 'Lettuce',
          iconAsset: 'assets/images/illustrations/ing_salad.svg',
        ),
      ],
    ),
    FoodItem(
      id: 'strawberry',
      name: 'Fresh Strawberries',
      category: FoodCategory.fruits,
      proteinG: 1,
      caloriesKcal: 53,
      fatG: 0,
      carbsG: 13,
      description:
          'Vitamin-C rich sweet berries packed with antioxidants and natural fiber.',
      iconAsset: 'assets/images/illustrations/cat_fruits.svg',
      photoAsset: 'assets/images/photos/cat_fresh_fruits.jpg',
      ingredients: [
        IngredientTag(
          name: 'Antioxidants',
          iconAsset: 'assets/images/illustrations/ing_tomato.svg',
        ),
      ],
    ),
    FoodItem(
      id: 'broccoli',
      name: 'Steamed Broccoli',
      category: FoodCategory.vegetables,
      proteinG: 4,
      caloriesKcal: 55,
      fatG: 1,
      carbsG: 11,
      description:
          'Nutrient-dense cruciferous greens rich in vitamin K, folate, and plant fiber.',
      iconAsset: 'assets/images/illustrations/cat_vegetables.svg',
      photoAsset: 'assets/images/photos/cat_fresh_veggies.jpg',
      ingredients: [
        IngredientTag(
          name: 'Greens',
          iconAsset: 'assets/images/illustrations/ing_salad.svg',
        ),
      ],
    ),
    FoodItem(
      id: 'steamed_rice',
      name: 'Steamed White Rice',
      category: FoodCategory.meals,
      proteinG: 4,
      caloriesKcal: 205,
      fatG: 0,
      carbsG: 45,
      description:
          'Fluffy steamed basmati or long-grain rice (1 cup cooked), a versatile energy-rich carbohydrate staple.',
      iconAsset: 'assets/images/illustrations/recipe_ramen.svg',
      food101Label: 'steamed_rice',
      ingredients: [
        IngredientTag(
          name: 'Basmati Rice',
          iconAsset: 'assets/images/illustrations/ing_bread.svg',
        ),
      ],
    ),
    FoodItem(
      id: 'chicken_biryani',
      name: 'Chicken Biryani',
      category: FoodCategory.meals,
      proteinG: 24,
      caloriesKcal: 420,
      fatG: 14,
      carbsG: 48,
      description:
          'Fragrant spiced basmati rice layered with tender chicken, caramelized onions, herbs, and yogurt.',
      iconAsset: 'assets/images/illustrations/recipe_ramen.svg',
      food101Label: 'chicken_biryani',
      ingredients: [
        IngredientTag(
          name: 'Basmati Rice',
          iconAsset: 'assets/images/illustrations/ing_bread.svg',
        ),
        IngredientTag(
          name: 'Spices & Herbs',
          iconAsset: 'assets/images/illustrations/ing_salad.svg',
        ),
      ],
    ),
    FoodItem(
      id: 'dal_lentils',
      name: 'Lentil Curry (Dal)',
      category: FoodCategory.meals,
      proteinG: 12,
      caloriesKcal: 195,
      fatG: 4,
      carbsG: 29,
      description:
          'Hearty slow-simmered lentils tempered with garlic, cumin, tomatoes, and fresh cilantro.',
      iconAsset: 'assets/images/illustrations/cat_vegetables.svg',
      food101Label: 'dal_lentils',
      ingredients: [
        IngredientTag(
          name: 'Lentils',
          iconAsset: 'assets/images/illustrations/ing_salad.svg',
        ),
        IngredientTag(
          name: 'Tomato',
          iconAsset: 'assets/images/illustrations/ing_tomato.svg',
        ),
      ],
    ),
  ];

  static const List<RecipeItem> recipes = [
    RecipeItem(
      id: 'chopped-spring-ramen',
      title: 'Chopped Spring Ramen',
      caloriesKcal: 250,
      subtitle: 'Scallions & tomatoes',
      svgAsset: 'assets/images/illustrations/recipe_ramen.svg',
      ingredients: [
        'Whole-grain ramen noodles',
        '2 ripe tomatoes, diced',
        'Fresh spring scallions',
        'Baby spinach leaves',
        'Low-sodium vegetable broth',
      ],
      steps: [
        'Simmer vegetable broth with sliced scallions for 5 minutes.',
        'Cook ramen noodles until al dente and transfer to a bowl.',
        'Top with fresh tomatoes, greens, and warm aromatic broth.',
      ],
    ),
    RecipeItem(
      id: 'chicken-tandoori',
      title: 'Chicken Tandoori',
      caloriesKcal: 450,
      subtitle: 'Chicken & Salad',
      useTandooriComposite: true,
      ingredients: [
        'Skinless chicken breast / drumsticks',
        'Greek yogurt & tandoori spice blend',
        'Crisp romaine lettuce',
        'Lemon juice & fresh herbs',
      ],
      steps: [
        'Marinate chicken in spiced yogurt for 30 minutes.',
        'Roast or grill at high heat until golden and charred.',
        'Serve hot over a crisp garden salad with lemon wedges.',
      ],
    ),
    RecipeItem(
      id: 'pumpkins-secrets',
      title: 'The Pumkins Secrets',
      caloriesKcal: 220,
      subtitle: 'Roasted pumpkin & herbs',
      photoAsset: 'assets/images/photos/hot_pumpkins.png',
      ingredients: [
        'Sweet baby pumpkins',
        'Extra-virgin olive oil',
        'Garlic cloves & rosemary',
        'Toasted pumpkin seeds',
      ],
      steps: [
        'Roast pumpkin wedges with olive oil and rosemary at 200°C.',
        'Blend half into a velvety puree or serve warm with seeds.',
      ],
    ),
    RecipeItem(
      id: 'green-secrets',
      title: 'Green Secrets',
      caloriesKcal: 185,
      subtitle: 'Savoy cabbage & greens',
      photoAsset: 'assets/images/photos/hot_greens.png',
      ingredients: [
        'Savoy cabbage leaves',
        'Steamed broccoli florets',
        'Lemon zest & sea salt',
        'Cold-pressed olive oil',
      ],
      steps: [
        'Lightly steam shredded savoy cabbage for 4 minutes.',
        'Toss with lemon zest, cracked pepper, and olive oil.',
      ],
    ),
  ];

  static const List<String> trendingQueries = [
    'best vegetable recipes',
    'cool season vegetables',
    'chicken recipes with eggs',
    'soups',
  ];

  /// Maps any Hugging Face Food-101 label (from `nateraw/food`) to a rich [FoodItem].
  static FoodItem resolveFood101Label(String rawLabel) {
    final normalized = rawLabel.trim().toLowerCase().replaceAll(' ', '_');

    for (final food in initialFoods) {
      if (food.food101Label == normalized) return food;
    }

    final preset = _food101NutritionMap[normalized];
    final prettyName = _formatLabel(normalized);

    if (preset != null) {
      return FoodItem(
        id: 'hf_$normalized',
        name: prettyName,
        category: preset.category,
        proteinG: preset.proteinG,
        caloriesKcal: preset.caloriesKcal,
        fatG: preset.fatG,
        carbsG: preset.carbsG,
        description: preset.description,
        iconAsset: preset.iconAsset,
        food101Label: normalized,
        ingredients: const [
          IngredientTag(
            name: 'Base',
            iconAsset: 'assets/images/illustrations/ing_bread.svg',
          ),
          IngredientTag(
            name: 'Produce',
            iconAsset: 'assets/images/illustrations/ing_tomato.svg',
          ),
          IngredientTag(
            name: 'Greens',
            iconAsset: 'assets/images/illustrations/ing_salad.svg',
          ),
        ],
      );
    }

    // Sensible deterministic nutritional fallback for any of the 101 Food-101 classes.
    return FoodItem(
      id: 'hf_$normalized',
      name: prettyName,
      category: FoodCategory.meals,
      proteinG: 18,
      caloriesKcal: 340,
      fatG: 14,
      carbsG: 36,
      description:
          '$prettyName identified from your meal photo via AI food recognition. Estimated nutritional values are shown per standard serving.',
      iconAsset: _pickFallbackIcon(normalized),
      food101Label: normalized,
      ingredients: const [
        IngredientTag(
          name: 'Grain',
          iconAsset: 'assets/images/illustrations/ing_bread.svg',
        ),
        IngredientTag(
          name: 'Tomato',
          iconAsset: 'assets/images/illustrations/ing_tomato.svg',
        ),
        IngredientTag(
          name: 'Greens',
          iconAsset: 'assets/images/illustrations/ing_salad.svg',
        ),
      ],
    );
  }

  static String _pickFallbackIcon(String label) {
    if (label.contains('salad') ||
        label.contains('greens') ||
        label.contains('risotto') ||
        label.contains('ceviche')) {
      return 'assets/images/illustrations/cat_vegetables.svg';
    }
    if (label.contains('cake') ||
        label.contains('pie') ||
        label.contains('berry') ||
        label.contains('fruit') ||
        label.contains('muffin')) {
      return 'assets/images/illustrations/cat_fruits.svg';
    }
    if (label.contains('ramen') ||
        label.contains('soup') ||
        label.contains('pho') ||
        label.contains('noodle') ||
        label.contains('pasta') ||
        label.contains('spaghetti')) {
      return 'assets/images/illustrations/recipe_ramen.svg';
    }
    if (label.contains('pizza') || label.contains('flatbread')) {
      return 'assets/images/illustrations/food_pizza.svg';
    }
    if (label.contains('burger') || label.contains('sandwich')) {
      return 'assets/images/illustrations/result_burger.svg';
    }
    return 'assets/images/illustrations/cat_snacks.svg';
  }

  static String _formatLabel(String snake) {
    return snake
        .split('_')
        .where((s) => s.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  static const Map<String, _FoodMacroPreset> _food101NutritionMap = {
    'hamburger': _FoodMacroPreset(
      category: FoodCategory.snacks,
      proteinG: 45,
      caloriesKcal: 420,
      fatG: 18,
      carbsG: 34,
      iconAsset: 'assets/images/illustrations/result_burger.svg',
      description:
          'A hamburger (also burger for short) is a sandwich consisting of one or more cooked patties of ground meat, usually beef, placed inside a sliced bread roll with crisp lettuce and tomato.',
    ),
    'pizza': _FoodMacroPreset(
      category: FoodCategory.snacks,
      proteinG: 14,
      caloriesKcal: 310,
      fatG: 12,
      carbsG: 36,
      iconAsset: 'assets/images/illustrations/food_pizza.svg',
      description:
          'Oven-baked flatbread topped with tomato sauce, melted mozzarella, and aromatic herbs.',
    ),
    'ramen': _FoodMacroPreset(
      category: FoodCategory.meals,
      proteinG: 19,
      caloriesKcal: 410,
      fatG: 14,
      carbsG: 52,
      iconAsset: 'assets/images/illustrations/recipe_ramen.svg',
      description:
          'Japanese wheat noodle soup served in savory broth with scallions, egg, and fresh vegetables.',
    ),
    'caesar_salad': _FoodMacroPreset(
      category: FoodCategory.vegetables,
      proteinG: 12,
      caloriesKcal: 210,
      fatG: 14,
      carbsG: 11,
      iconAsset: 'assets/images/illustrations/cat_vegetables.svg',
      description:
          'Crisp romaine lettuce tossed with parmesan, toasted croutons, and classic Caesar dressing.',
    ),
    'greek_salad': _FoodMacroPreset(
      category: FoodCategory.vegetables,
      proteinG: 8,
      caloriesKcal: 190,
      fatG: 13,
      carbsG: 10,
      iconAsset: 'assets/images/illustrations/cat_vegetables.svg',
      description:
          'Fresh tomatoes, cucumber, Kalamata olives, and feta cheese drizzled with extra-virgin olive oil.',
    ),
    'grilled_salmon': _FoodMacroPreset(
      category: FoodCategory.meals,
      proteinG: 34,
      caloriesKcal: 365,
      fatG: 22,
      carbsG: 4,
      iconAsset: 'assets/images/illustrations/cat_vegetables.svg',
      description:
          'Omega-3 rich grilled Atlantic salmon fillet seasoned with herbs and fresh lemon.',
    ),
    'sushi': _FoodMacroPreset(
      category: FoodCategory.meals,
      proteinG: 20,
      caloriesKcal: 320,
      fatG: 6,
      carbsG: 48,
      iconAsset: 'assets/images/illustrations/cat_vegetables.svg',
      description:
          'Vinegared sushi rice paired with fresh fish, nori seaweed, and crisp cucumber.',
    ),
    'hot_dog': _FoodMacroPreset(
      category: FoodCategory.snacks,
      proteinG: 12,
      caloriesKcal: 290,
      fatG: 17,
      carbsG: 24,
      iconAsset: 'assets/images/illustrations/food_hotdog.svg',
      description:
          'Grilled sausage served in a warm split bun with mustard, lettuce, and relish.',
    ),
    'cup_cakes': _FoodMacroPreset(
      category: FoodCategory.snacks,
      proteinG: 4,
      caloriesKcal: 280,
      fatG: 12,
      carbsG: 39,
      iconAsset: 'assets/images/illustrations/food_cupcake.svg',
      description:
          'Individual baked vanilla sponge topped with buttercream frosting.',
    ),
    'tacos': _FoodMacroPreset(
      category: FoodCategory.meals,
      proteinG: 18,
      caloriesKcal: 330,
      fatG: 15,
      carbsG: 30,
      iconAsset: 'assets/images/illustrations/cat_snacks.svg',
      description:
          'Corn tortillas filled with seasoned protein, diced tomatoes, lettuce, and fresh salsa.',
    ),
    'french_fries': _FoodMacroPreset(
      category: FoodCategory.snacks,
      proteinG: 4,
      caloriesKcal: 312,
      fatG: 15,
      carbsG: 41,
      iconAsset: 'assets/images/illustrations/cat_snacks.svg',
      description:
          'Crispy golden potato strips lightly seasoned with sea salt.',
    ),
    'omelette': _FoodMacroPreset(
      category: FoodCategory.meals,
      proteinG: 18,
      caloriesKcal: 240,
      fatG: 17,
      carbsG: 3,
      iconAsset: 'assets/images/illustrations/cat_vegetables.svg',
      description:
          'Fluffy folded eggs cooked with herbs, diced peppers, and a touch of cheese.',
    ),
    'apple_pie': _FoodMacroPreset(
      category: FoodCategory.fruits,
      proteinG: 3,
      caloriesKcal: 296,
      fatG: 14,
      carbsG: 42,
      iconAsset: 'assets/images/illustrations/cat_fruits.svg',
      description:
          'Warm spiced apples baked inside a flaky golden pastry crust.',
    ),
  };
}

class _FoodMacroPreset {
  final FoodCategory category;
  final int proteinG;
  final int caloriesKcal;
  final int fatG;
  final int carbsG;
  final String iconAsset;
  final String description;

  const _FoodMacroPreset({
    required this.category,
    required this.proteinG,
    required this.caloriesKcal,
    required this.fatG,
    required this.carbsG,
    required this.iconAsset,
    required this.description,
  });
}
