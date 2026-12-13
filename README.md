# SnapMeal — Version 1 (sample photos)

Flutter implementation of the [SnapMeal Figma Make prototype](https://www.figma.com/make/4QlxH7rex187Sj99WbC0L0/SnapMeal-Prototype). This branch is a user-testing version, **not real ingredient recognition**.

## Included screens and images

- Figma-inspired home screen with the original food hero image and recipe inspiration cards.
- All four local recipe images: pasta, rice bowl, omelette, and skillet.
- Five original-style, **high-resolution multi-ingredient** sample photos: salmon, shrimp, beef, tofu and chicken with vegetables and herbs.
- Camera-style sample selector → photo preview → **Add Another Photo** or **Find Ingredients**.
- You can take **several simulated photos**, each depicting multiple ingredients, before reviewing the combined list.
- Ingredient names from all selected photos are merged, with duplicates removed.
- Users can add, edit and remove ingredients before getting matching recipe suggestions.
- Recipe detail, cooking steps and cooking timer flow.

All required image assets are committed under `assets/images/`. You **do not need to download images separately**.

## Run locally

Make sure your local branch is `version1-sample-photos` and that no unfinished rebase is in progress. Back up or stash local edits before pulling.

```bash
git fetch origin
git pull --ff-only origin version1-sample-photos
flutter pub get
flutter analyze
flutter test
flutter run
```

If `android/` or `ios/` are absent in a new clone, first run:

```bash
flutter create . --project-name snapmeal --platforms=ios,android
```

After pulling changed assets, **stop and restart the running Flutter app** rather than relying on hot reload. If it still displays old images, use `flutter clean`, then `flutter pub get` and `flutter run`.

## Important limitations

The five scenes are prerecorded sample images. The five sample scenes are generated photographs styled after the original Figma ingredient flat-lay, each with a predefined list of the ingredients actually visible in it. The app does **not** operate the camera, identify ingredients with an AI model, estimate quantities or judge food safety. Ingredients are assigned to each sample image in code and can be corrected by users. Recipes are stored locally; no database or cloud backend is necessary for this version.

## Project structure

- `lib/main.dart` launches the redesigned interface.
- `lib/figma_app.dart` contains the UI and navigation for the testing version.
- `lib/figma_data.dart` defines recipe data and ingredient matching.
- `test/` includes recipe matching and photo/asset checks.

The original high-resolution Figma images can be used to replace the compressed repository preview assets later if sharper photography is needed. Flutter execution still needs verification on a Mac with a Flutter SDK.
