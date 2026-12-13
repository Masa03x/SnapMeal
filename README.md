# SnapMeal

SnapMeal is a Flutter mobile app concept that helps people turn ingredients they have into recipe ideas.

## Version 1 — Five sample photos

This branch is the **user-testing prototype**. Users can select from five built-in ingredient photos: tomato, broccoli, chicken breast, bell pepper, and onion. They can add, edit and remove ingredients before seeing ten matching recipes. Matches are sorted by the number of available ingredients, and each recipe shows missing items and cooking steps.

The sample images **do not perform automatic photo recognition**. A later branch can replace the photo source with a real camera/recognition workflow while keeping the ingredient review and recipe matching.

## Running

Flutter SDK and a simulator/device are required. If the cloned repository does not yet have platform folders, run:

```bash
flutter create . --project-name snapmeal --platforms=ios,android
flutter pub get
flutter analyze
flutter test
flutter run
```

On an already initialized Flutter project, simply run `flutter pub get` and `flutter run` after pulling this branch.

This version stores recipes locally; it does not need a database, user accounts or an internet connection. Recipe suggestions are based on ingredient names only—not quantity, freshness, dietary requirements or food safety.

## GitHub

Keep new development on `version1-sample-photos`. The real-camera version should be developed on a **different branch** after testing this version.
