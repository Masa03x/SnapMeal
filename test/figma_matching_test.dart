import 'package:flutter_test/flutter_test.dart';
import 'package:snapmeal/figma_data.dart';

void main() {
  test('sample groceries match the skillet exactly', () {
    final skillet = matchMeal(figmaRecipes.last, figmaIngredients);
    expect(skillet.have.length, 5);
    expect(skillet.missing, isEmpty);
  });

  test('matching reports missing recipe ingredients', () {
    final pasta = matchMeal(figmaRecipes.first, figmaIngredients);
    expect(pasta.have.length, 4);
    expect(pasta.missing.map((i) => i.name), contains('Pasta'));
  });

  test('ingredients can be edited without duplicates', () {
    expect(uniqueIngredients(['Tomato', 'tomatoes', 'Onion']), hasLength(2));
  });

  test('full matches appear before partial matches', () {
    expect(sortedMeals(figmaIngredients).first.recipe.id, 'skillet');
    expect(sortedMeals(figmaIngredients, full: true).length, 1);
  });

  test('quick meals only shows recipes up to 25 minutes', () {
    expect(sortedMeals(figmaIngredients, quick: true).every((m) => m.recipe.minutes <= 25), true);
  });
}
