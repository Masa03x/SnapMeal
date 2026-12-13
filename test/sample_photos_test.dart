import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snapmeal/figma_app.dart';
import 'package:snapmeal/figma_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('there are five sample photos and each contains multiple ingredients', () {
    expect(photos.length, 5);
    for (final photo in photos) {
      expect(photo.ingredients.length, greaterThanOrEqualTo(4),
          reason: photo.label);
    }
  });

  test('ingredients from several photos combine without duplicates', () {
    final ingredients = uniqueIngredients([
      ...photos[0].ingredients,
      ...photos[2].ingredients,
    ]);

    expect(ingredients, contains('Salmon'));
    expect(ingredients, contains('Ground beef'));
    expect(ingredients, contains('Tomatoes'));
    expect(ingredients, contains('Asparagus'));
    expect(ingredients.map(ingredientKey).toSet().length, ingredients.length);
  });

  test('every photo and recipe image is bundled in Flutter', () async {
    final paths = <String>{
      ...photos.map((p) => p.path),
      ...figmaRecipes.map((r) => r.image),
    };
    for (final path in paths) {
      final bytes = await rootBundle.load(path);
      expect(bytes.lengthInBytes, greaterThan(100), reason: path);
    }
  });
}
