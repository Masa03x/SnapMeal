import 'package:flutter_test/flutter_test.dart';
import 'package:snapmeal/figma_data.dart';
import 'package:snapmeal/figma_app.dart';

void main() {
  test('the previous four recipes were replaced by ten new recipes', () {
    expect(figmaRecipes.length, 10);
    expect(figmaRecipes.map((r) => r.id).toSet().length, 10);
    expect(figmaRecipes.every((r) => r.image.startsWith('assets/images/recipe_')), true);
    expect(figmaRecipes.every((r) => r.steps.isNotEmpty), true);
    expect(figmaRecipes.any((r) => r.id == 'pasta'), false);
  });

  test('each sample ingredient photo has at least one complete recipe', () {
    for (final photo in photos) {
      final fullMatches = sortedMeals(photo.ingredients, full: true);
      expect(fullMatches, isNotEmpty, reason: photo.label);
      expect(fullMatches.every((m) => m.missing.isEmpty), true,
          reason: photo.label);
    }
  });

  test('salmon ingredients match both salmon meals', () {
    final results = sortedMeals(photos[0].ingredients);
    expect(results.first.recipe.id, 'salmon-tray');
    expect(results.map((m) => m.recipe.id), contains('salmon-lemon'));
    expect(results.first.have.length, 6);
  });

  test('shrimp ingredients highlight a missing pantry staple', () {
    final matches = sortedMeals(photos[1].ingredients);
    final pasta = matches.firstWhere((m) => m.recipe.id == 'shrimp-pasta');
    expect(pasta.have.map((i) => i.name), contains('Shrimp'));
    expect(pasta.missing.map((i) => i.name), contains('Pasta'));
    expect(pasta.missing.map((i) => i.name), contains('Olive oil'));
  });

  test('only related recipes are suggested after selecting ingredients', () {
    final matches = sortedMeals(['Salmon', 'Asparagus']);
    expect(matches, isNotEmpty);
    expect(matches.every((m) => m.have.isNotEmpty), true);
    expect(matches.every((m) => m.recipe.name.contains('Salmon')), true);
    expect(sortedMeals(['Unknown food']), isEmpty);
  });

  test('quick meals filter removes meals over 25 minutes', () {
    expect(sortedMeals(photos[0].ingredients, quick: true)
        .every((m) => m.recipe.minutes <= 25), true);
  });

  test('browse mode still shows all recipes without a scan', () {
    expect(sortedMeals(const []).length, 10);
  });

  test('ingredient names are normalized and deduplicated', () {
    expect(ingredientKey('courgette'), 'zucchini');
    expect(ingredientKey('Prawns'), 'shrimp');
    expect(ingredientKey('Tomato'), 'tomatoes');
    expect(uniqueIngredients(['Tomato', 'tomatoes', ' Tomatoes ']), hasLength(1));
  });
}
