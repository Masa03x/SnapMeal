// Recipe data for SnapMeal Version 1 sample-photo user tests.
// Every recipe is linked to one of the five ingredient scenes.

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
    required this.id, required this.name, required this.image,
    required this.description, required this.minutes, required this.servings,
    required this.ingredients, required this.steps,
  });
  final String id, name, image, description;
  final int minutes, servings;
  final List<MealIngredient> ingredients;
  final List<CookingStep> steps;
}

String ingredientKey(String name) {
  final value = name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  const aliases = <String, String>{
    'tomato': 'tomatoes',
    'cherry tomatoes': 'tomatoes',
    'bell peppers': 'bell pepper',
    'pepper': 'bell pepper',
    'courgette': 'zucchini',
    'prawns': 'shrimp',
    'prawn': 'shrimp',
    'chili pepper': 'chilli pepper',
    'scallions': 'spring onion',
    'scallion': 'spring onion',
    'green onion': 'spring onion',
    'carrot': 'carrots',
    'potato': 'potatoes',
    'chicken thigh': 'chicken thighs',
    'minced beef': 'ground beef',
    'beef mince': 'ground beef',
    'garlic cloves': 'garlic',
  };
  return aliases[value] ?? value;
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
  final List<MealIngredient> have, missing;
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
  final known = selected.map(ingredientKey).toSet();
  final results = figmaRecipes
      .map((recipe) => matchMeal(recipe, known))
      .where((match) =>
          (known.isEmpty || match.have.isNotEmpty) &&
          (!quick || match.recipe.minutes <= 25) &&
          (!full || match.missing.isEmpty))
      .toList();
  results.sort((a, b) {
    final count = b.have.length.compareTo(a.have.length);
    if (count != 0) return count;
    final missing = a.missing.length.compareTo(b.missing.length);
    if (missing != 0) return missing;
    return a.recipe.minutes.compareTo(b.recipe.minutes);
  });
  return results;
}

const figmaRecipes = <SnapRecipe>[
  SnapRecipe(
    id: "salmon-lemon",
    name: "Lemon Dill Salmon & Asparagus",
    image: "assets/images/recipe_salmon_lemon.jpg",
    description: "Tender salmon baked with green asparagus, garlic, fresh dill and lemon.",
    minutes: 25,
    servings: 2,
    ingredients: [
      MealIngredient("Salmon", "2 fillets (about 300 g)"),
      MealIngredient("Asparagus", "250 g"),
      MealIngredient("Lemon", "1"),
      MealIngredient("Garlic", "2 cloves"),
      MealIngredient("Dill", "2 tbsp"),
    ],
    steps: [
      CookingStep("Prepare the vegetables", "Heat the oven to 200°C. Wash and trim the asparagus. Finely chop the garlic and dill."),
      CookingStep("Season the salmon", "Place salmon and asparagus on a lined tray. Rub with chopped garlic, dill and lemon zest; add lemon slices."),
      CookingStep("Bake until cooked", "Roast for 12–16 minutes, depending on thickness, until the salmon is opaque, flakes easily and reaches 63°C in the thickest part.", timerMinutes: 14),
      CookingStep("Serve", "Squeeze fresh lemon over the fish and serve with asparagus."),
    ],
  ),
  SnapRecipe(
    id: "salmon-tray",
    name: "Tomato & Herb Salmon Traybake",
    image: "assets/images/recipe_salmon_tray.jpg",
    description: "Juicy roasted tomatoes and asparagus with flaky, lemony salmon.",
    minutes: 30,
    servings: 2,
    ingredients: [
      MealIngredient("Salmon", "2 fillets (about 300 g)"),
      MealIngredient("Tomatoes", "200 g"),
      MealIngredient("Asparagus", "200 g"),
      MealIngredient("Lemon", "1"),
      MealIngredient("Garlic", "2 cloves"),
      MealIngredient("Dill", "2 tbsp"),
    ],
    steps: [
      CookingStep("Preheat and prepare", "Heat the oven to 200°C. Halve the tomatoes, trim the asparagus and chop the garlic."),
      CookingStep("Set up the tray", "Arrange vegetables and salmon on a lined baking tray. Top with lemon, garlic and dill."),
      CookingStep("Roast together", "Bake for 15–18 minutes until salmon is cooked through to 63°C and the vegetables are tender.", timerMinutes: 17),
      CookingStep("Serve warm", "Spoon the roasted tomato juices over the salmon and finish with lemon."),
    ],
  ),
  SnapRecipe(
    id: "shrimp-chilli",
    name: "Chilli Garlic Shrimp & Courgette",
    image: "assets/images/recipe_shrimp_chilli.jpg",
    description: "Fast, zesty shrimp with sautéed courgette, chilli and parsley.",
    minutes: 20,
    servings: 2,
    ingredients: [
      MealIngredient("Shrimp", "250 g, raw and peeled"),
      MealIngredient("Zucchini", "1 medium"),
      MealIngredient("Chilli pepper", "½"),
      MealIngredient("Garlic", "2 cloves"),
      MealIngredient("Lemon", "½"),
      MealIngredient("Parsley", "2 tbsp"),
    ],
    steps: [
      CookingStep("Prepare", "Slice the courgette, finely chop the chilli and garlic, and pat the shrimp dry."),
      CookingStep("Cook the courgette", "Cook courgette in a non-stick pan with a splash of water until slightly softened.", timerMinutes: 5),
      CookingStep("Add shrimp", "Add garlic, chilli and shrimp. Cook the shrimp until opaque, pink and cooked through; timing depends on size.", timerMinutes: 5),
      CookingStep("Finish with lemon", "Stir in chopped parsley and squeeze lemon over the pan. Serve hot."),
    ],
  ),
  SnapRecipe(
    id: "shrimp-pasta",
    name: "Lemon & Parsley Shrimp Linguine",
    image: "assets/images/recipe_shrimp_linguine.jpg",
    description: "A bright and garlicky shrimp pasta with lemon and fresh parsley.",
    minutes: 25,
    servings: 2,
    ingredients: [
      MealIngredient("Shrimp", "250 g"),
      MealIngredient("Garlic", "2 cloves"),
      MealIngredient("Lemon", "1"),
      MealIngredient("Parsley", "2 tbsp"),
      MealIngredient("Pasta", "180 g"),
      MealIngredient("Olive oil", "1 tbsp"),
    ],
    steps: [
      CookingStep("Boil the pasta", "Cook linguine or any pasta in water until al dente. Reserve a cup of cooking water.", timerMinutes: 9),
      CookingStep("Cook the shrimp", "Heat the oil, add minced garlic and cook shrimp until pink, opaque and cooked through.", timerMinutes: 5),
      CookingStep("Make the sauce", "Add lemon juice and zest to the shrimp pan with a splash of pasta cooking water."),
      CookingStep("Toss and serve", "Toss in cooked pasta and chopped parsley. Serve immediately."),
    ],
  ),
  SnapRecipe(
    id: "beef-pepper",
    name: "Beef & Bell Pepper Stir-Fry",
    image: "assets/images/recipe_beef_stirfry.jpg",
    description: "Savoury minced beef with sweet peppers, tomatoes and onion.",
    minutes: 20,
    servings: 2,
    ingredients: [
      MealIngredient("Ground beef", "250 g"),
      MealIngredient("Bell pepper", "1"),
      MealIngredient("Onion", "1 small"),
      MealIngredient("Tomatoes", "2"),
    ],
    steps: [
      CookingStep("Chop the vegetables", "Wash and slice the pepper, onion and tomatoes."),
      CookingStep("Brown the beef", "Cook the ground beef in a non-stick skillet, breaking up lumps. Cook to 71°C and drain excess fat if needed.", timerMinutes: 8),
      CookingStep("Add the vegetables", "Add onion and pepper. Cook until soft, then add tomatoes.", timerMinutes: 6),
      CookingStep("Serve", "Let the tomatoes form a light sauce. Season to taste and serve."),
    ],
  ),
  SnapRecipe(
    id: "beef-cheesy",
    name: "Cheesy Beef & Pepper Skillet",
    image: "assets/images/recipe_beef_pepper.jpg",
    description: "One-pan beef and vegetables finished with melting cheese.",
    minutes: 25,
    servings: 2,
    ingredients: [
      MealIngredient("Ground beef", "250 g"),
      MealIngredient("Bell pepper", "1"),
      MealIngredient("Onion", "1 small"),
      MealIngredient("Tomatoes", "2"),
      MealIngredient("Cheese", "60 g"),
    ],
    steps: [
      CookingStep("Prepare", "Dice pepper, onion and tomatoes; grate or slice the cheese."),
      CookingStep("Brown beef", "Cook ground beef in a non-stick skillet until thoroughly cooked to 71°C.", timerMinutes: 8),
      CookingStep("Simmer vegetables", "Add onion, pepper and tomatoes, then cook until tender.", timerMinutes: 7),
      CookingStep("Melt the cheese", "Scatter cheese on top, cover briefly to melt, then serve."),
    ],
  ),
  SnapRecipe(
    id: "tofu-broccoli",
    name: "Tofu & Broccoli Vegetable Stir-Fry",
    image: "assets/images/recipe_tofu_vegetables.jpg",
    description: "Fresh broccoli, peppers and tender tofu in a colourful, easy vegetable dish.",
    minutes: 20,
    servings: 2,
    ingredients: [
      MealIngredient("Tofu", "250 g, firm"),
      MealIngredient("Broccoli", "½ head"),
      MealIngredient("Carrots", "2"),
      MealIngredient("Bell pepper", "1"),
      MealIngredient("Mushrooms", "120 g"),
      MealIngredient("Spring onion", "2"),
    ],
    steps: [
      CookingStep("Prepare", "Drain tofu and cut into cubes. Wash broccoli and slice carrots, mushrooms, pepper and spring onions."),
      CookingStep("Brown tofu", "Cook tofu cubes in a dry non-stick pan until lightly golden on several sides.", timerMinutes: 6),
      CookingStep("Add vegetables", "Add the vegetables with a few spoonfuls of water. Stir-fry until the broccoli is tender-crisp.", timerMinutes: 8),
      CookingStep("Serve", "Toss with sliced spring onion and season to taste."),
    ],
  ),
  SnapRecipe(
    id: "tofu-mushroom-rice",
    name: "Mushroom & Tofu Rice Bowl",
    image: "assets/images/recipe_tofu_mushroom_rice.jpg",
    description: "Comforting mushroom rice with vegetables and tofu for a hearty plant-based dinner.",
    minutes: 35,
    servings: 2,
    ingredients: [
      MealIngredient("Tofu", "220 g"),
      MealIngredient("Mushrooms", "150 g"),
      MealIngredient("Spring onion", "2"),
      MealIngredient("Carrots", "1"),
      MealIngredient("Rice", "160 g"),
      MealIngredient("Soy sauce", "1 tbsp"),
    ],
    steps: [
      CookingStep("Cook rice", "Prepare the rice according to its packet directions.", timerMinutes: 15),
      CookingStep("Brown the tofu", "Drain and cube tofu, then cook in a non-stick pan until lightly golden."),
      CookingStep("Cook mushrooms", "Add sliced mushrooms and carrots with a splash of water and cook until tender.", timerMinutes: 8),
      CookingStep("Assemble bowls", "Serve the tofu and mushrooms over rice, finishing with sliced spring onion and soy sauce."),
    ],
  ),
  SnapRecipe(
    id: "chicken-roast",
    name: "Rosemary Chicken & Roast Potatoes",
    image: "assets/images/recipe_chicken_roast.jpg",
    description: "Crispy rosemary chicken thighs with golden potatoes, carrot and garlic.",
    minutes: 45,
    servings: 2,
    ingredients: [
      MealIngredient("Chicken thighs", "2 large pieces, about 400 g"),
      MealIngredient("Potatoes", "350 g"),
      MealIngredient("Carrots", "2"),
      MealIngredient("Onion", "1"),
      MealIngredient("Garlic", "3 cloves"),
      MealIngredient("Rosemary", "2 sprigs"),
    ],
    steps: [
      CookingStep("Preheat and chop", "Heat the oven to 200°C. Cut the potatoes, carrots and onion into similar-sized pieces."),
      CookingStep("Season chicken", "Place chicken thighs and vegetables on a baking tray with garlic and rosemary."),
      CookingStep("Roast", "Bake for about 35–40 minutes, until potatoes are tender and the chicken reaches at least 74°C internally.", timerMinutes: 38),
      CookingStep("Serve", "Rest the chicken briefly before serving with the roasted vegetables."),
    ],
  ),
  SnapRecipe(
    id: "chicken-bowl",
    name: "Chicken & Vegetable Rice Bowl",
    image: "assets/images/recipe_chicken_bowl.jpg",
    description: "A colourful chicken bowl with rice and vegetables.",
    minutes: 30,
    servings: 2,
    ingredients: [
      MealIngredient("Chicken thighs", "2 boneless pieces"),
      MealIngredient("Carrots", "2"),
      MealIngredient("Onion", "½"),
      MealIngredient("Garlic", "1 clove"),
      MealIngredient("Rice", "150 g"),
      MealIngredient("Tomatoes", "2"),
    ],
    steps: [
      CookingStep("Prepare rice", "Cook rice according to the package directions.", timerMinutes: 15),
      CookingStep("Cook chicken", "Slice chicken thighs and cook them in a pan until the thickest part reaches 74°C."),
      CookingStep("Sauté vegetables", "Cook chopped onion, grated carrot, tomatoes and garlic until tender.", timerMinutes: 7),
      CookingStep("Build bowls", "Divide the rice into bowls and top with chicken and cooked vegetables."),
    ],
  ),
];