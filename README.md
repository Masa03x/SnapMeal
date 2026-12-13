# SnapMeal — Version 1 (Figma design)

This Flutter branch implements the layout and interaction flow from the [SnapMeal Figma Make prototype](https://www.figma.com/make/4QlxH7rex187Sj99WbC0L0/SnapMeal-Prototype).

The Figma-inspired interface includes: Home, ingredient camera, photo preview, scanning transition, ingredient review, meal matches, recipe detail, cooking mode and completion screen.

## Run locally

```bash
git switch version1-sample-photos
git pull --ff-only origin version1-sample-photos
flutter create . --project-name snapmeal --platforms=ios,android
flutter pub get
flutter analyze
flutter test
flutter run
```

**Important:** The six Figma photos must be added as local assets under `assets/images/`, named:
`figma_hero.jpg`, `figma_groceries.jpg`, `figma_pasta.jpg`, `figma_rice-bowl.jpg`, `figma_omelette.jpg`, and `figma_skillet.jpg`.
They are bundled in the matching image-asset ZIP supplied in chat. Without these files Flutter shows image placeholders. They are intentionally not yet on this GitHub branch.

## User-testing version

Camera page uses **built-in photos** for usability testing, including one sample groceries scene (with the same five default detected ingredients as the Figma prototype) and five individual ingredient photos. No real camera access, image detection or AI service is claimed.

The recipe data and visual flow follow the Figma example. Meals are scored using local ingredient-name matching without requiring a database. The cooking steps and timers are interactive.

## Notes

- `lib/main.dart` launches `lib/figma_app.dart`.
- `lib/figma_data.dart` contains the four Figma recipes and matching rules.
- `test/figma_matching_test.dart` tests matching and filtering.
- Run the app on your own machine to verify the visual match; the connected environment cannot run Flutter.
