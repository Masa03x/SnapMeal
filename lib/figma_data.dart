
class MealIngredient {
  const MealIngredient(this.name, this.amount);
  final String name;
  final String amount;
}

class CookingStep {
  const CookingStep(this.title, this.instruction, {this.timerMinutes});
  final String title;
  final String instruction;
  final int? timerMinutes;
}

class SnapRecipe {
  const SnapRecipe({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
  });
  final String id;
  final String name;
  final String image;
  final String description;
  final int minutes;
  final int servings;
  final List<MealIngredient> ingredients;
  final List<CookingStep> steps;
}

const figmaIngredients = <String>[
  'Chicken breast', 'Tomatoes', 'Spinach', 'Cheese', 'Onion',
];

String ingredientKey(String name) {
  final key = name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  const aliases = <String, String>{
    'chicken': 'chicken breast',
    'chicken breasts': 'chicken breast',
    'tomato': 'tomatoes',
    'cherry tomatoes': 'tomatoes',
    'baby spinach': 'spinach',
    'onions': 'onion',
    'yellow onion': 'onion',
    'egg': 'eggs',
    'cheddar': 'cheese',
    'parmesan': 'cheese',
    'heavy cream': 'cooking cream',
  };
  return aliases[key] ?? key;
}

List<String> uniqueIngredients(Iterable<String> names) {
  final seen = <String>{};
  final out = <String>[];
  for (final name in names) {
    final trimmed = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isNotEmpty && seen.add(ingredientKey(trimmed))) out.add(trimmed);
  }
  return out;
}

class MealMatch {
  const MealMatch(this.recipe, this.have, this.missing);
  final SnapRecipe recipe;
  final List<MealIngredient> have;
  final List<MealIngredient> missing;
}

MealMatch matchMeal(SnapRecipe recipe, Iterable<String> selected) {
  final known = selected.map(ingredientKey).toSet();
  return MealMatch(
    recipe,
    recipe.ingredients.where((item) => known.contains(ingredientKey(item.name))).toList(),
    recipe.ingredients.where((item) => !known.contains(ingredientKey(item.name))).toList(),
  );
}

List<MealMatch> sortedMeals(Iterable<String> selected, {bool quick = false, bool full = false}) {
  final list = figmaRecipes.map((item) => matchMeal(item, selected)).where((match) =>
    (!quick || match.recipe.minutes <= 25) && (!full || match.missing.isEmpty)).toList();
  list.sort((a, b) {
    final n = b.have.length.compareTo(a.have.length);
    return n != 0 ? n : a.missing.length.compareTo(b.missing.length);
  });
  return list;
}

const figmaRecipes = <SnapRecipe>[
  SnapRecipe(
    id: 'pasta',
    name: 'Creamy Chicken & Spinach Pasta',
    image: 'assets/images/figma_pasta.jpg',
    description: 'Golden chicken, tender spinach and penne tossed in a silky cheese sauce. A comforting one-pan sauce for an easy weeknight dinner.',
    minutes: 30,
    servings: 2,
    ingredients: [
      MealIngredient('Chicken breast', '250 g'),
      MealIngredient('Spinach', '2 handfuls'),
      MealIngredient('Cheese', '40 g, grated'),
      MealIngredient('Onion', '½ small'),
      MealIngredient('Pasta', '180 g'),
      MealIngredient('Cooking cream', '150 ml'),
      MealIngredient('Olive oil', '1 tbsp'),
    ],
    steps: [
      CookingStep('Boil the pasta', 'Cook the pasta according to the package directions until just tender. Scoop out a mug of pasta water, then drain.', timerMinutes: 9),
      CookingStep('Sear the chicken', 'Slice the chicken and finely chop the onion. Heat the olive oil and cook the chicken until it reaches 74°C in the thickest piece. Set aside.'),
      CookingStep('Make the cream sauce', 'Soften the onion in the same pan. Stir in the spinach until wilted, then add cream and grated cheese. Simmer gently until smooth.', timerMinutes: 3),
      CookingStep('Toss and serve', 'Add the drained pasta and chicken to the sauce. Toss well and loosen with a splash of pasta water if needed.'),
    ],
  ),
  SnapRecipe(
    id: 'rice-bowl',
    name: 'Chicken and Tomato Rice Bowl',
    image: 'assets/images/figma_rice-bowl.jpg',
    description: 'Juicy tomatoes and golden chicken over a bowl of fluffy rice. The pan juices make a bright, simple sauce.',
    minutes: 25,
    servings: 2,
    ingredients: [
      MealIngredient('Chicken breast', '250 g'),
      MealIngredient('Tomatoes', '200 g'),
      MealIngredient('Onion', '½ small'),
      MealIngredient('Rice', '150 g, dry'),
      MealIngredient('Olive oil', '1 tbsp'),
    ],
    steps: [
      CookingStep('Cook the rice', 'Rinse the rice and cook it according to package directions. Keep covered while you prepare the toppings.', timerMinutes: 15),
      CookingStep('Pan-sear the chicken', 'Heat half the oil in a pan and cook the chicken on both sides until the centre reaches 74°C. Let it rest before slicing.'),
      CookingStep('Blister the tomatoes', 'Add the remaining oil and chopped onion. Once softened, add the chopped tomatoes and cook until juicy.', timerMinutes: 4),
      CookingStep('Build your bowls', 'Divide the rice between two bowls. Top with sliced chicken, tomatoes and onion, then drizzle with the pan juices.'),
    ],
  ),
  SnapRecipe(
    id: 'omelette',
    name: 'Cheesy Spinach Omelette',
    image: 'assets/images/figma_omelette.jpg',
    description: 'A golden, fluffy omelette with melty cheese and a handful of greens. A quick breakfast that works just as well for dinner.',
    minutes: 15,
    servings: 1,
    ingredients: [
      MealIngredient('Spinach', '1 handful'),
      MealIngredient('Cheese', '30 g, grated'),
      MealIngredient('Onion', '¼ small'),
      MealIngredient('Eggs', '2 large'),
      MealIngredient('Olive oil', '1 tsp'),
    ],
    steps: [
      CookingStep('Prepare the filling', 'Finely chop the onion and grate the cheese. Beat the eggs until the whites and yolks are combined.'),
      CookingStep('Soften the vegetables', 'Warm the oil in a nonstick pan. Soften onion, add spinach and stir until wilted.', timerMinutes: 3),
      CookingStep('Cook and fold', 'Pour eggs into the pan over medium-low heat. When almost set, add the filling and cheese to one half. Fold and cook until fully set.'),
    ],
  ),
  SnapRecipe(
    id: 'skillet',
    name: 'Chicken & Vegetable Skillet',
    image: 'assets/images/figma_skillet.jpg',
    description: 'The fridge-raid dinner: golden chicken, sweet tomatoes and spinach finished with a little melted cheese.',
    minutes: 20,
    servings: 2,
    ingredients: [
      MealIngredient('Chicken breast', '250 g'),
      MealIngredient('Tomatoes', '200 g'),
      MealIngredient('Spinach', '2 handfuls'),
      MealIngredient('Onion', '½ small'),
      MealIngredient('Cheese', '30 g, grated'),
    ],
    steps: [
      CookingStep('Chop the ingredients', 'Cut chicken into bite-size pieces. Use a clean board to slice onion and chop tomatoes. Grate the cheese.'),
      CookingStep('Cook the chicken', 'Cook the chicken in a nonstick skillet, turning until the centre reaches 74°C. Move to a clean plate.'),
      CookingStep('Soften the vegetables', 'Add onion and tomatoes to the skillet with a splash of water. Cook until soft, then stir in spinach.', timerMinutes: 4),
      CookingStep('Finish with cheese', 'Return the chicken to the pan. Sprinkle with cheese and cover briefly until it melts.'),
    ],
  ),
];
