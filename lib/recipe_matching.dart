class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.emoji,
    required this.minutes,
    required this.ingredients,
    required this.steps,
    required this.description,
  });

  final String id;
  final String name;
  final String emoji;
  final int minutes;
  final List<String> ingredients;
  final List<String> steps;
  final String description;
}

class RecipeMatch {
  const RecipeMatch(this.recipe, this.available, this.missing);
  final Recipe recipe;
  final List<String> available;
  final List<String> missing;

  bool get fullMatch => missing.isEmpty;
}

class RecipeMatcher {
  const RecipeMatcher._();

  static String normalise(String name) {
    final value = name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    const aliases = <String, String>{
      'tomatoes': 'tomato',
      'cherry tomatoes': 'tomato',
      'red pepper': 'bell pepper',
      'peppers': 'bell pepper',
      'chicken': 'chicken breast',
      'onions': 'onion',
      'eggs': 'egg',
    };
    return aliases[value] ?? value;
  }

  static List<String> unique(Iterable<String> names) {
    final found = <String>{};
    final result = <String>[];
    for (final name in names) {
      final cleaned = name.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (cleaned.isNotEmpty && found.add(normalise(cleaned))) result.add(cleaned);
    }
    return result;
  }

  static List<RecipeMatch> match(
    Iterable<String> ingredients,
    List<Recipe> recipes,
  ) {
    final known = unique(ingredients).map(normalise).toSet();
    final matches = <RecipeMatch>[];
    for (final recipe in recipes) {
      final available = <String>[];
      final missing = <String>[];
      for (final item in recipe.ingredients) {
        if (known.contains(normalise(item))) {
          available.add(item);
        } else {
          missing.add(item);
        }
      }
      if (available.isNotEmpty) matches.add(RecipeMatch(recipe, available, missing));
    }
    matches.sort((a, b) {
      final count = b.available.length.compareTo(a.available.length);
      if (count != 0) return count;
      final missing = a.missing.length.compareTo(b.missing.length);
      if (missing != 0) return missing;
      return a.recipe.minutes.compareTo(b.recipe.minutes);
    });
    return matches;
  }
}

const sampleRecipes = <Recipe>[
  Recipe(
    id: 'chicken_pepper',
    name: 'Chicken & pepper pan',
    emoji: '🍗',
    minutes: 25,
    description: 'A colourful one-pan dinner.',
    ingredients: ['Chicken breast', 'Bell pepper', 'Onion', 'Tomato'],
    steps: [
      'Wash and chop the vegetables. Keep raw chicken separate.',
      'Cook chicken thoroughly in a pan.',
      'Add the pepper, tomato and onion and cook until tender.',
      'Check the chicken is fully cooked, season and serve.',
    ],
  ),
  Recipe(
    id: 'chicken_broccoli',
    name: 'Chicken & broccoli skillet',
    emoji: '🥦',
    minutes: 20,
    description: 'Chicken and vegetables in one pan.',
    ingredients: ['Chicken breast', 'Broccoli', 'Onion'],
    steps: [
      'Prepare the chicken and vegetables separately.',
      'Cook chicken thoroughly in a pan.',
      'Add broccoli and chopped onion with a splash of water.',
      'Cook until vegetables are tender and chicken is fully cooked.',
    ],
  ),
  Recipe(
    id: 'veggie_mix',
    name: 'Broccoli & pepper mix',
    emoji: '🥗',
    minutes: 15,
    description: 'A quick vegetable dish.',
    ingredients: ['Broccoli', 'Bell pepper', 'Onion'],
    steps: [
      'Wash and chop the vegetables.',
      'Soften chopped onion in a pan.',
      'Add broccoli and bell pepper with a splash of water.',
      'Cook until tender and season.',
    ],
  ),
  Recipe(
    id: 'salsa',
    name: 'Tomato & pepper salsa',
    emoji: '🍅',
    minutes: 10,
    description: 'Fresh topping for toast or wraps.',
    ingredients: ['Tomato', 'Bell pepper', 'Onion'],
    steps: [
      'Wash all vegetables.',
      'Finely chop the tomato, pepper and onion.',
      'Mix everything in a bowl.',
      'Serve as a side dish or topping.',
    ],
  ),
  Recipe(
    id: 'tomato_salad',
    name: 'Tomato & onion salad',
    emoji: '🥗',
    minutes: 8,
    description: 'A very simple fresh salad.',
    ingredients: ['Tomato', 'Onion'],
    steps: [
      'Wash and slice the tomato.',
      'Slice the onion.',
      'Mix and serve with a dressing if available.',
    ],
  ),
  Recipe(
    id: 'pasta',
    name: 'Simple tomato pasta',
    emoji: '🍝',
    minutes: 20,
    description: 'Pasta with easy tomato sauce.',
    ingredients: ['Tomato', 'Onion', 'Pasta', 'Garlic'],
    steps: [
      'Cook pasta according to its packet instructions.',
      'Gently cook onion and garlic.',
      'Add tomato and simmer into a sauce.',
      'Combine with the cooked pasta.',
    ],
  ),
  Recipe(
    id: 'rice',
    name: 'Chicken rice bowl',
    emoji: '🍚',
    minutes: 30,
    description: 'Chicken and onion on a bed of rice.',
    ingredients: ['Chicken breast', 'Onion', 'Rice'],
    steps: [
      'Cook rice according to its packet instructions.',
      'Cook chicken thoroughly.',
      'Soften the onion in a pan.',
      'Serve with the cooked rice.',
    ],
  ),
  Recipe(
    id: 'broccoli_bake',
    name: 'Cheesy broccoli bake',
    emoji: '🧀',
    minutes: 25,
    description: 'Warm baked broccoli with cheese.',
    ingredients: ['Broccoli', 'Cheese', 'Milk'],
    steps: [
      'Preheat the oven to 190°C.',
      'Steam the broccoli until tender.',
      'Place broccoli with milk and cheese in an oven dish.',
      'Bake until heated through and lightly golden.',
    ],
  ),
  Recipe(
    id: 'omelette',
    name: 'Vegetable omelette',
    emoji: '🍳',
    minutes: 15,
    description: 'A filling meal with eggs and vegetables.',
    ingredients: ['Tomato', 'Bell pepper', 'Onion', 'Eggs'],
    steps: [
      'Wash and chop the vegetables.',
      'Beat the eggs.',
      'Cook vegetables briefly.',
      'Add the egg mixture and cook until fully set.',
    ],
  ),
  Recipe(
    id: 'wrap',
    name: 'Quick veggie wrap',
    emoji: '🌯',
    minutes: 10,
    description: 'Fresh vegetables inside a tortilla.',
    ingredients: ['Tomato', 'Bell pepper', 'Onion', 'Tortilla'],
    steps: [
      'Wash and chop the vegetables.',
      'Warm a tortilla according to its packaging.',
      'Put the vegetables on the tortilla.',
      'Roll up and serve.',
    ],
  ),
];
