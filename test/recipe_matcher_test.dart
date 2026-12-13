import 'package:flutter_test/flutter_test.dart';
import 'package:snapmeal/recipe_matching.dart';

void main() {
  test('recognises a full match', () {
    final matches = RecipeMatcher.match(['Tomato', 'Onion'], sampleRecipes);
    final salad = matches.firstWhere((m) => m.recipe.id == 'tomato_salad');
    expect(salad.fullMatch, true);
    expect(salad.missing, isEmpty);
  });

  test('shows missing ingredients', () {
    final matches = RecipeMatcher.match(['Tomato'], sampleRecipes);
    final salad = matches.firstWhere((m) => m.recipe.id == 'tomato_salad');
    expect(salad.missing, ['Onion']);
  });

  test('normalises case, extra spaces and aliases', () {
    expect(RecipeMatcher.normalise('  TOMATOES  '), 'tomato');
    expect(RecipeMatcher.normalise('Red  Pepper'), 'bell pepper');
    expect(RecipeMatcher.normalise(' chicken '), 'chicken breast');
  });

  test('does not count the same ingredient twice', () {
    expect(RecipeMatcher.unique(['Tomato', 'tomatoes', ' TOMATO ']), hasLength(1));
  });

  test('sorts by number of available ingredients', () {
    final matches = RecipeMatcher.match(
      ['Chicken breast', 'Tomato', 'Bell pepper', 'Onion'],
      sampleRecipes,
    );
    expect(matches.first.recipe.id, 'chicken_pepper');
    expect(matches.first.available.length, 4);
  });

  test('does not show unrelated recipes', () {
    expect(RecipeMatcher.match(['Unknown ingredient'], sampleRecipes), isEmpty);
  });
}
