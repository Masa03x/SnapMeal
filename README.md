# SnapMeal — Version 1 (sample-photo user testing)

Flutter app based on the [SnapMeal Figma Make prototype](https://www.figma.com/make/4QlxH7rex187Sj99WbC0L0/SnapMeal-Prototype). This branch is a usability prototype, not automatic image recognition.

## What's included

- **Home screen:** the exact Italian food-spread photo supplied for the hero, re-exported at 1560 × 876 pixels to avoid the previous tiny-asset scaling. The original source was 780 × 438; enlarging does not recreate detail beyond that original.
- **Five multi-ingredient sample photos:** salmon, shrimp, beef, tofu and chicken.
- **Multiple-photo sessions:** select and add more than one sample before reviewing a combined, deduplicated ingredient list.
- **Ingredient check:** add, edit and remove ingredients before suggestions.
- **Ten new recipes** replacing the four original Figma recipes; two meal ideas per ingredient group.
- **Ten recipe image files** with 1200 × 675 pixel exports, separate from the sample ingredient images.
- **Recipe matching and filtering:** after a scan, show recipes that match at least one selected ingredient, rank by matches, and show missing ingredients. Browse mode still shows all ten.
- **Cooking instructions and timers** in the existing Figma-inspired screen flow.

### Recipe groups

| Sample photo | New recipes |
| --- | --- |
| Salmon & asparagus | Lemon Dill Salmon & Asparagus; Tomato & Herb Salmon Traybake |
| Shrimp & courgette | Chilli Garlic Shrimp & Courgette; Lemon & Parsley Shrimp Linguine |
| Beef & vegetables | Beef & Bell Pepper Stir-Fry; Cheesy Beef & Pepper Skillet |
| Tofu & vegetables | Tofu & Broccoli Vegetable Stir-Fry; Mushroom & Tofu Rice Bowl |
| Chicken & potatoes | Rosemary Chicken & Roast Potatoes; Chicken & Vegetable Rice Bowl |

The meal photos are illustrative examples assembled from generated photography and available project imagery. A few have been cropped and upscaled, so image dimensions alone do not guarantee genuine photographic detail. In particular, some tofu and beef dishes use illustrative images rather than an exact photograph of every cooked ingredient. They can be replaced individually later.

## How to run on your Mac

First make sure no Git rebase is running and local changes are saved or stashed.

```bash
git switch version1-sample-photos
git fetch origin
git pull --ff-only origin version1-sample-photos
flutter pub get
flutter analyze
flutter test
flutter run
```

If you cloned a brand-new repository without the Flutter platform folders, run:

```bash
flutter create . --project-name snapmeal --platforms=ios,android
```

After updating image assets, **stop and restart the app**. If old images persist:

```bash
flutter clean
flutter pub get
flutter run
```

All assets are in `assets/images/` and registered by `pubspec.yaml`. You do not need a separate ZIP.

## Key files

- `lib/main.dart`: app entry point.
- `lib/figma_app.dart`: screens, photo selection and navigation.
- `lib/figma_data.dart`: ten recipe definitions and ingredient matching.
- `test/figma_matching_test.dart`: recipe matching, filters and full matches per sample.
- `test/sample_photos_test.dart`: photo mappings and asset references.

## Scope of this version

The image contents and ingredient lists are predefined for user testing. This version does **not** operate the camera, identify ingredients with an AI model, estimate food freshness, guarantee dietary suitability, or verify food safety. Match suggestions are ingredient-name comparisons only. Cook meat, poultry and seafood safely.

The implementation has been checked at the GitHub file/reference level. `flutter analyze` and `flutter test` must be run on a machine with the Flutter SDK; they have not been executed in this environment.
