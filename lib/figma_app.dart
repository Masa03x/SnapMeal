
import 'dart:async';
import 'package:flutter/material.dart';
import 'figma_data.dart';

void main() => runApp(const SnapMealApp());

const bg = Color(0xFFF8F8F3);
const white = Color(0xFFFFFEFA);
const dark = Color(0xFF1F2C23);
const green = Color(0xFF375941);
const tint = Color(0xFFE9F0E3);
const muted = Color(0xFF526055);
const line = Color(0xFFE3E7DC);

class SnapMealApp extends StatelessWidget {
  const SnapMealApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SnapMeal', debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true, scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: green),
      appBarTheme: const AppBarThemeData(backgroundColor: white, foregroundColor: dark),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: green, foregroundColor: white,
        minimumSize: const Size(0, 49),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      )),
    ), home: const SnapMealFlow(),
  );
}

class PhotoSample {
  const PhotoSample(this.label, this.path, this.ingredients);
  final String label, path;
  final List<String> ingredients;
}

const photos = <PhotoSample>[
  PhotoSample('Salmon & asparagus', 'assets/images/sample_salmon.jpg',
    ['Salmon', 'Asparagus', 'Tomatoes', 'Lemon', 'Garlic', 'Dill']),
  PhotoSample('Shrimp & courgette', 'assets/images/sample_shrimp.jpg',
    ['Shrimp', 'Zucchini', 'Lemon', 'Chilli pepper', 'Garlic', 'Parsley']),
  PhotoSample('Beef & vegetables', 'assets/images/sample_beef.jpg',
    ['Ground beef', 'Tomatoes', 'Cheese', 'Lettuce', 'Bell pepper', 'Onion']),
  PhotoSample('Tofu & vegetables', 'assets/images/sample_tofu.jpg',
    ['Tofu', 'Broccoli', 'Carrots', 'Bell pepper', 'Mushrooms', 'Spring onion']),
  PhotoSample('Chicken & potatoes', 'assets/images/sample_chicken.jpg',
    ['Chicken thighs', 'Potatoes', 'Carrots', 'Onion', 'Garlic', 'Rosemary']),
];

class SnapMealFlow extends StatefulWidget {
  const SnapMealFlow({super.key});
  @override
  State<SnapMealFlow> createState() => _SnapMealFlowState();
}

class _SnapMealFlowState extends State<SnapMealFlow> {
  String screen = 'home', filter = 'All Meals', returnTo = 'home';
  bool hasScan = false;
  PhotoSample photo = photos.first;
  List<PhotoSample> capturedPhotos = [];
  List<String> ingredients = [];
  SnapRecipe currentRecipe = figmaRecipes.first;
  int stepIndex = 0, remainingSeconds = 0;
  bool timerRunning = false;
  Timer? scanner, countdown;

  @override
  void dispose() { scanner?.cancel(); countdown?.cancel(); super.dispose(); }

  void navigate(String next) {
    scanner?.cancel();
    if (screen == 'cooking') countdown?.cancel();
    setState(() { screen = next; timerRunning = false; });
  }

  void openCamera() {
    scanner?.cancel();
    setState(() {
      photo = photos.first;
      capturedPhotos = [];
      ingredients = [];
      hasScan = false;
      screen = 'camera';
    });
  }

  void addCurrentPhoto() {
    if (!capturedPhotos.any((p) => p.label == photo.label)) {
      capturedPhotos = [...capturedPhotos, photo];
    }
  }

  void addAnotherPhoto() {
    addCurrentPhoto();
    final remaining = photos.where(
      (p) => !capturedPhotos.any((taken) => taken.label == p.label),
    ).toList();
    if (remaining.isNotEmpty) photo = remaining.first;
    navigate('camera');
  }

  void finishPhotoSession() {
    if (capturedPhotos.isEmpty) return;
    final collected = uniqueIngredients(
      capturedPhotos.expand((p) => p.ingredients),
    );
    navigate('scanning');
    scanner = Timer(const Duration(milliseconds: 1250), () {
      if (!mounted || screen != 'scanning') return;
      setState(() {
        ingredients = collected;
        hasScan = false;
        screen = 'ingredients';
      });
    });
  }

  void startSampleScan() {
    addCurrentPhoto();
    finishPhotoSession();
  }

  void openRecipe(SnapRecipe r, String from) {
    currentRecipe = r; returnTo = from;
    navigate('recipe');
  }

  void changeStep(int index) {
    countdown?.cancel();
    setState(() {
      stepIndex = index; timerRunning = false;
      remainingSeconds = (currentRecipe.steps[index].timerMinutes ?? 0) * 60;
    });
  }

  void toggleTimer() {
    if (timerRunning) { countdown?.cancel(); setState(() => timerRunning = false); return; }
    if (remainingSeconds == 0) {
      remainingSeconds = (currentRecipe.steps[stepIndex].timerMinutes ?? 0) * 60;
    }
    setState(() => timerRunning = true);
    countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || screen != 'cooking') { t.cancel(); return; }
      setState(() {
        remainingSeconds = remainingSeconds > 0 ? remainingSeconds - 1 : 0;
        if (remainingSeconds == 0) { timerRunning = false; t.cancel(); }
      });
    });
  }

  Future<void> changeIngredient([String? old]) async {
    final text = TextEditingController(text: old ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: white,
        title: Text(old == null ? 'Add Ingredient' : 'Edit Ingredient'),
        content: TextField(controller: text, autofocus: true, maxLength: 45,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'e.g. Olive oil')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, text.text), child: const Text('Save')),
        ],
      ),
    );
    if (!mounted || value == null || value.trim().isEmpty) return;
    final updated = List<String>.of(ingredients);
    if (old == null) { updated.add(value); }
    else { updated[updated.indexOf(old)] = value; }
    setState(() => ingredients = uniqueIngredients(updated));
  }

  TextStyle get titleStyle => const TextStyle(
    color: dark, fontSize: 33, fontWeight: FontWeight.w900, letterSpacing: -1.3, height: 1.15);

  Widget photoAsset(String path, {double? height}) => Image.asset(
    path, width: double.infinity, height: height, fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => Container(
      height: height ?? 150, color: tint,
      child: const Icon(Icons.image_outlined, size: 38, color: green)),
  );

  Widget shell(Widget child, {double width = 1120}) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: ListView(padding: const EdgeInsets.fromLTRB(22, 23, 22, 48),
        children: [child]),
    ),
  );

  Widget tag(String label) => Text(label, style: const TextStyle(
    color: green, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5));

  Widget intro(String phase, String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      tag(phase), const SizedBox(height: 8),
      Text(title, style: titleStyle), const SizedBox(height: 9),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 15, height: 1.5)),
    ],
  );

  Widget back(String label, VoidCallback f) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: f, icon: const Icon(Icons.arrow_back, size: 17),
      label: Text(label), style: TextButton.styleFrom(foregroundColor: green)),
  );

  Widget panel(Widget child) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: white, border: Border.all(color: line),
      borderRadius: BorderRadius.circular(17)),
    child: child,
  );

  Widget action(String label, VoidCallback? f, {IconData icon = Icons.arrow_forward}) =>
    FilledButton.icon(onPressed: f, icon: Icon(icon, size: 18), label: Text(label));

  Widget recipeCard(SnapRecipe r, {MealMatch? match}) => InkWell(
    onTap: () => openRecipe(r, screen == 'home' ? 'home' : 'meals'),
    borderRadius: BorderRadius.circular(16),
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: white, border: Border.all(color: line),
        borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(aspectRatio: 1.8, child: photoAsset(r.image)),
        Padding(padding: const EdgeInsets.all(13),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.name, style: const TextStyle(color: dark, fontSize: 16,
              fontWeight: FontWeight.w900, height: 1.25)),
            const SizedBox(height: 7),
            Row(children: [
              const Icon(Icons.schedule, size: 15, color: muted),
              Text(' ' + r.minutes.toString() + ' min', style: const TextStyle(color: muted, fontSize: 12)),
              const SizedBox(width: 14),
              const Icon(Icons.signal_cellular_alt, color: muted, size: 15),
              const Text(' Easy', style: TextStyle(color: muted, fontSize: 12)),
              const Spacer(),
              const CircleAvatar(radius: 14, backgroundColor: tint,
                child: Icon(Icons.arrow_forward, color: green, size: 17)),
            ]),
            if (match != null) ...[
              const SizedBox(height: 11),
              Text(match.have.isEmpty ? 'No confirmed ingredients' :
                match.have.map((i) => i.name).join(', '),
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: green, fontSize: 12)),
              const SizedBox(height: 6),
              Text(match.missing.isEmpty ? 'You have everything' :
                '+' + match.missing.length.toString() + ' ingredients needed',
                style: const TextStyle(color: muted, fontSize: 12)),
            ],
          ])),
      ]),
    ),
  );

  Widget recipeGrid(List<MealMatch> list, {bool matched = false}) =>
    LayoutBuilder(builder: (context, dimensions) {
      final count = dimensions.maxWidth > 900 ? 4 : dimensions.maxWidth > 560 ? 2 : 1;
      final cardWidth = (dimensions.maxWidth - 14 * (count - 1)) / count;
      return Wrap(spacing: 14, runSpacing: 14,
        children: list.map((m) => SizedBox(width: cardWidth,
          child: recipeCard(m.recipe, match: matched ? m : null))).toList());
    });

  Widget header() => Container(
    color: white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
    child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1120),
      child: Row(children: [
        InkWell(onTap: () => navigate('home'), child: Row(children: [
          Container(width: 39, height: 39, decoration: BoxDecoration(
            color: green, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.camera_outlined, color: white)),
          const SizedBox(width: 9),
          const Text('Snap', style: TextStyle(color: dark, fontWeight: FontWeight.w900,
            letterSpacing: -1, fontSize: 24)),
          const Text('Meal', style: TextStyle(color: Color(0xFF577459),
            fontWeight: FontWeight.w900, letterSpacing: -1, fontSize: 24)),
        ])),
        const Spacer(),
        if (MediaQuery.sizeOf(context).width > 460)
          TextButton.icon(onPressed: () => navigate('home'),
            icon: const Icon(Icons.home_outlined, size: 18), label: const Text('Home')),
        TextButton.icon(onPressed: openCamera,
          icon: const Icon(Icons.crop_free, size: 18),
          label: Text(MediaQuery.sizeOf(context).width < 580 ? 'Scan' : 'Scan ingredients')),
      ]),
    )),
  );

  Widget home() => shell(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Center(child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(30)),
      child: tag('♧  COOK SMARTER, WASTE LESS'),
    )),
    const SizedBox(height: 15),
    Text('What are we cooking today?', style: titleStyle, textAlign: TextAlign.center),
    const SizedBox(height: 8),
    const Text('Turn what you already have into something delicious.',
      style: TextStyle(fontSize: 16, color: muted), textAlign: TextAlign.center),
    const SizedBox(height: 26),
    ClipRRect(borderRadius: BorderRadius.circular(24), child: SizedBox(
      height: 310, child: Stack(fit: StackFit.expand, children: [
        photoAsset('assets/images/figma_hero.jpg'),
        const DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xF515291D), Color(0xD015291D), Color(0x0015291D)],
            stops: [0, .48, 1],
          ),
        )),
        Align(alignment: Alignment.centerLeft, child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('FROM PHOTO TO PLATE', style: TextStyle(
                color: Color(0xFFD8EDC7), letterSpacing: 1.5,
                fontSize: 10, fontWeight: FontWeight.w800)),
              const SizedBox(height: 13),
              const Text('Got ingredients\nat home?',
                style: TextStyle(color: white, fontSize: 39,
                  height: 1.06, fontWeight: FontWeight.w900, letterSpacing: -1.6)),
              const SizedBox(height: 13),
              const Text('Take a picture and discover what you can make.',
                style: TextStyle(color: Color(0xFFE0E7DC), fontSize: 14)),
              const SizedBox(height: 17),
              FilledButton.icon(
                onPressed: openCamera,
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD8EDC7),
                  foregroundColor: dark),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Take a Photo')),
            ]),
        )),
      ]),
    )),
    const SizedBox(height: 18),
    Container(padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(color: const Color(0xFFFDF0DF),
        borderRadius: BorderRadius.circular(16)),
      child: const Row(children: [
        Icon(Icons.eco_outlined, color: Color(0xFF99673F), size: 27),
        SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Don’t let it go to waste!', style: TextStyle(
            color: Color(0xFF66452E), fontWeight: FontWeight.w800, fontSize: 16)),
          SizedBox(height: 4),
          Text('That handful of greens or last tomato could be the start of something delicious.',
            style: TextStyle(color: Color(0xFF80624F), fontSize: 12)),
        ])),
      ]),
    ),
    const SizedBox(height: 30),
    tag('RECIPE INSPIRATION'),
    Row(children: [
      const Expanded(child: Text('A little inspiration', style: TextStyle(
        color: dark, fontSize: 26, fontWeight: FontWeight.w900))),
      TextButton(onPressed: () { hasScan = false; filter = 'All Meals'; navigate('meals'); },
        child: const Text('Browse recipes →')),
    ]),
    const SizedBox(height: 13),
    recipeGrid(figmaRecipes.map((r) => matchMeal(r, const [])).toList()),
  ]));

  Widget camera() => Container(color: const Color(0xFF17211B),
    child: Column(children: [
      Row(children: [
        IconButton(onPressed: () => navigate('home'), color: white,
          icon: const Icon(Icons.close)),
        const Expanded(child: Text('Ingredient camera', textAlign: TextAlign.center,
          style: TextStyle(color: white, fontWeight: FontWeight.w800))),
        const SizedBox(width: 48),
      ]),
      Expanded(child: Stack(fit: StackFit.expand, children: [
        photoAsset(photo.path),
        Positioned.fill(child: Padding(
          padding: const EdgeInsets.all(35),
          child: Container(decoration: BoxDecoration(
            border: Border.all(color: const Color(0xCCF7FBED), width: 1.5),
            borderRadius: BorderRadius.circular(20))),
        )),
        const Positioned(top: 15, left: 17, child: Text('● SAMPLE PREVIEW',
          style: TextStyle(color: white, fontWeight: FontWeight.w800, fontSize: 11))),
      ])),
      Padding(padding: const EdgeInsets.all(12),
        child: Text(capturedPhotos.isEmpty
            ? 'Choose a photo of several ingredients, then tap the shutter.'
            : '${capturedPhotos.length} photo(s) added. Take another or finish.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: white, fontSize: 12))),
      SizedBox(height: 78, child: ListView.separated(
        scrollDirection: Axis.horizontal, itemCount: photos.length,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => setState(() => photo = photos[i]),
          child: Container(width: 78, clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),
              border: Border.all(color: photo == photos[i] ? white : Colors.transparent, width: 3)),
            child: Stack(fit: StackFit.expand, children: [
              photoAsset(photos[i].path),
              Align(alignment: Alignment.bottomCenter,
                child: Container(color: const Color(0xBB17211B),
                  child: Text(photos[i].label, textAlign: TextAlign.center,
                    style: const TextStyle(color: white, fontSize: 10)))),
            ]),
          ),
        ),
      )),
      if (capturedPhotos.isNotEmpty) ...[
        const SizedBox(height: 5),
        OutlinedButton.icon(
          onPressed: finishPhotoSession,
          icon: const Icon(Icons.check_circle_outline, size: 17),
          label: Text('Review ${capturedPhotos.length} photo(s)'),
          style: OutlinedButton.styleFrom(
            foregroundColor: white,
            side: const BorderSide(color: white),
          ),
        ),
      ],
      const SizedBox(height: 12),
      InkWell(onTap: () => navigate('preview'), child: Container(
        width: 68, height: 68, padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(shape: BoxShape.circle,
          border: Border.all(color: white, width: 2)),
        child: const CircleAvatar(backgroundColor: white))),
      const SizedBox(height: 15),
    ]),
  );

  Widget preview() => shell(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    back('Back', () => navigate('camera')),
    intro('01 / ADD A PHOTO', 'Does this look right?',
      'Check the ingredients in this photo. You can add more photos before finding recipes.'),
    const SizedBox(height: 22),
    ClipRRect(borderRadius: BorderRadius.circular(20), child: photoAsset(photo.path, height: 395)),
    const SizedBox(height: 22),
    Row(children: [
      Expanded(child: OutlinedButton.icon(
        onPressed: () => navigate('camera'), icon: const Icon(Icons.refresh),
        label: const Text('Retake'))),
      const SizedBox(width: 12),
      Expanded(child: OutlinedButton.icon(
        onPressed: addAnotherPhoto,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Add Another Photo'))),
    ]),
    const SizedBox(height: 12),
    action('Find Ingredients from All Photos', startSampleScan),
    if (capturedPhotos.isNotEmpty) ...[
      const SizedBox(height: 10),
      Text('${capturedPhotos.length} photo(s) already added',
        textAlign: TextAlign.center,
        style: const TextStyle(color: muted)),
    ],
  ]), width: 580);

  Widget scanning() => shell(Column(children: [
    ClipRRect(borderRadius: BorderRadius.circular(20),
      child: photoAsset(photo.path, height: 320)),
    const SizedBox(height: 23),
    const CircularProgressIndicator(color: green),
    const SizedBox(height: 22),
    intro('02 / INGREDIENT CHECK', 'Finding your ingredients...',
      'We’ll show you a list to check before we suggest anything.'),
  ]), width: 580);

  Widget review() => shell(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    back('Back to photos', () => navigate('camera')),
    intro('02 / INGREDIENT CHECK', 'Here’s what we found!',
      'Check the list below. Remove anything that’s not there, and add anything we missed.'),
    const SizedBox(height: 22),
    panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Your ingredient photos',
        style: TextStyle(color: dark, fontWeight: FontWeight.w800)),
      const SizedBox(height: 5),
      Text('${capturedPhotos.length} sample photo(s) · Please review',
        style: const TextStyle(color: muted, fontSize: 12)),
      const SizedBox(height: 11),
      SizedBox(height: 92, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: capturedPhotos.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (_, index) => ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(width: 104,
            child: photoAsset(capturedPhotos[index].path)),
        ),
      )),
      const Divider(height: 31, color: line),
      Row(children: [
        const Expanded(child: Text('Detected ingredients',
          style: TextStyle(color: dark, fontSize: 17, fontWeight: FontWeight.w900))),
        Text(ingredients.length.toString() + ' ingredients',
          style: const TextStyle(color: muted, fontSize: 12)),
      ]),
      const SizedBox(height: 15),
      if (ingredients.isEmpty) const Text('Add at least one ingredient to find meals.'),
      Wrap(spacing: 7, runSpacing: 7,
        children: ingredients.map((i) => InputChip(
          backgroundColor: tint, side: const BorderSide(color: line),
          label: Text(i, style: const TextStyle(color: green)),
          avatar: const Icon(Icons.check, color: green, size: 16),
          onPressed: () => changeIngredient(i),
          onDeleted: () => setState(() => ingredients.remove(i)),
        )).toList()),
      const SizedBox(height: 18),
      OutlinedButton.icon(onPressed: () => changeIngredient(),
        icon: const Icon(Icons.add), label: const Text('Add Ingredient')),
    ])),
    const SizedBox(height: 23),
    action('Find Meals', ingredients.isEmpty ? null : () {
      hasScan = true; filter = 'All Meals'; navigate('meals');
    }),
  ]), width: 580);

  Widget meals() {
    final results = sortedMeals(hasScan ? ingredients : const [],
      quick: filter == 'Quick Meals', full: filter == 'Use What I Have');
    return shell(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      back(hasScan ? 'Back to ingredients' : 'Back to home',
        () => navigate(hasScan ? 'ingredients' : 'home')),
      intro(hasScan ? '03 / MEAL MATCHES' : 'THE SNAPMEAL KITCHEN',
        hasScan ? 'Here’s what you can make!' : 'Find a little inspiration',
        hasScan ? 'Meal ideas based on the ingredients you already have.' :
        'Simple recipes that make the most of what’s in your kitchen.'),
      const SizedBox(height: 21),
      Wrap(spacing: 8, runSpacing: 8,
        children: ['All Meals', if (hasScan) 'Use What I Have', 'Quick Meals']
          .map((f) => ChoiceChip(label: Text(f), selected: filter == f,
            selectedColor: tint,
            onSelected: (_) => setState(() => filter = f))).toList()),
      const SizedBox(height: 13),
      Text(results.length.toString() + ' meals', style: const TextStyle(color: muted)),
      const SizedBox(height: 15),
      if (results.isNotEmpty) recipeGrid(results, matched: hasScan)
      else panel(Column(children: [
        const Text('No meals in this filter', style: TextStyle(
          color: dark, fontWeight: FontWeight.w800, fontSize: 22)),
        const SizedBox(height: 9),
        const Text('Our recipes need a few extras. Browse all meals to see what you’re closest to making.'),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: () => setState(() => filter = 'All Meals'),
          child: const Text('Show All Meals')),
      ])),
    ]));
  }

  Widget ingredientSection(String title, List<MealIngredient> list) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 16),
      Text(title, style: const TextStyle(color: dark, fontWeight: FontWeight.w900, fontSize: 17)),
      const SizedBox(height: 9),
      if (list.isEmpty) const Text('You already have everything for this recipe.'),
      ...list.map((i) => Padding(padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Expanded(child: Text(i.name, style: const TextStyle(color: dark))),
          Text(i.amount, style: const TextStyle(color: muted)),
        ]))),
    ],
  );

  Widget details() {
    final available = returnTo == 'meals' && hasScan ? ingredients : <String>[];
    final match = matchMeal(currentRecipe, available);
    return shell(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      back(returnTo == 'home' ? 'Back to home' : 'Back to meals',
        () => navigate(returnTo)),
      const SizedBox(height: 15),
      ClipRRect(borderRadius: BorderRadius.circular(20),
        child: photoAsset(currentRecipe.image, height: 255)),
      const SizedBox(height: 21),
      intro('THE SNAPMEAL KITCHEN', currentRecipe.name, currentRecipe.description),
      const SizedBox(height: 15),
      Wrap(spacing: 20, children: [
        Text('◷ ' + currentRecipe.minutes.toString() + ' min'),
        Text('♧ ' + currentRecipe.servings.toString() + ' servings'),
        const Text('▥ Easy'),
      ]),
      const SizedBox(height: 24),
      panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Ingredients', style: TextStyle(color: dark,
          fontSize: 23, fontWeight: FontWeight.w900)),
        ingredientSection('Ingredients you have', match.have),
        ingredientSection('You may also need', match.missing),
      ])),
      const SizedBox(height: 17),
      panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('How to make it', style: TextStyle(color: dark,
          fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 15),
        ...currentRecipe.steps.asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(backgroundColor: tint, child: Text((e.key + 1).toString(),
              style: const TextStyle(color: green, fontWeight: FontWeight.w800))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(e.value.title, style: const TextStyle(color: dark,
                fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text(e.value.instruction, style: const TextStyle(color: muted, height: 1.5)),
            ])),
          ]),
        )),
      ])),
      const SizedBox(height: 21),
      action('Start Cooking', () { changeStep(0); navigate('cooking'); },
        icon: Icons.restaurant_menu),
    ]), width: 790);
  }

  Widget cooking() {
    final step = currentRecipe.steps[stepIndex];
    final time = (remainingSeconds ~/ 60).toString() + ':' +
      (remainingSeconds % 60).toString().padLeft(2, '0');
    return shell(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      back('Back to recipe', () => navigate('recipe')),
      tag('COOKING MODE'), const SizedBox(height: 9),
      Text(currentRecipe.name, style: titleStyle),
      const SizedBox(height: 18),
      Row(children: List.generate(currentRecipe.steps.length, (i) => Expanded(
        child: Container(height: 6, margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(color: i <= stepIndex ? green : tint,
            borderRadius: BorderRadius.circular(10))),
      ))),
      const SizedBox(height: 24),
      panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        tag('STEP ' + (stepIndex + 1).toString() +
          ' OF ' + currentRecipe.steps.length.toString()),
        const SizedBox(height: 13),
        Text(step.title, style: const TextStyle(
          color: dark, fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 13),
        Text(step.instruction, style: const TextStyle(color: muted, height: 1.6)),
        if (step.timerMinutes != null) ...[
          const SizedBox(height: 25),
          Row(children: [
            const Icon(Icons.timer_outlined, color: green),
            const SizedBox(width: 10),
            Expanded(child: Text(time, style: const TextStyle(
              color: dark, fontWeight: FontWeight.w900, fontSize: 24))),
            OutlinedButton(onPressed: toggleTimer,
              child: Text(timerRunning ? 'Pause' : 'Start timer')),
            IconButton(onPressed: () { countdown?.cancel(); setState(() {
              remainingSeconds = step.timerMinutes! * 60; timerRunning = false;
            }); }, icon: const Icon(Icons.refresh)),
          ]),
        ],
      ])),
      const SizedBox(height: 21),
      Row(children: [
        Expanded(child: OutlinedButton.icon(
          onPressed: stepIndex == 0 ? null : () => changeStep(stepIndex - 1),
          icon: const Icon(Icons.arrow_back), label: const Text('Previous'))),
        const SizedBox(width: 12),
        Expanded(child: action(stepIndex == currentRecipe.steps.length - 1 ?
          'Finish Cooking' : 'Next Step', () {
            if (stepIndex == currentRecipe.steps.length - 1) {
              navigate('done');
            } else { changeStep(stepIndex + 1); }
          })),
      ]),
    ]), width: 580);
  }

  Widget done() => shell(panel(Column(children: [
    ClipRRect(borderRadius: BorderRadius.circular(16),
      child: photoAsset(currentRecipe.image, height: 230)),
    const SizedBox(height: 18),
    const CircleAvatar(backgroundColor: tint, radius: 32,
      child: Icon(Icons.check, color: green, size: 34)),
    const SizedBox(height: 16),
    tag('YOU MADE IT'),
    const SizedBox(height: 8),
    Text('Enjoy your meal!', style: titleStyle, textAlign: TextAlign.center),
    const SizedBox(height: 10),
    const Text('You found a way to use ingredients you already had.',
      textAlign: TextAlign.center, style: TextStyle(color: muted)),
    const SizedBox(height: 22),
    action('Back to Home', () => navigate('home'), icon: Icons.home_outlined),
  ])), width: 580);

  Widget current() {
    switch (screen) {
      case 'camera': return camera();
      case 'preview': return preview();
      case 'scanning': return scanning();
      case 'ingredients': return review();
      case 'meals': return meals();
      case 'recipe': return details();
      case 'cooking': return cooking();
      case 'done': return done();
      default: return home();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Column(children: [
      if (screen != 'camera') header(),
      Expanded(child: KeyedSubtree(key: ValueKey(screen), child: current())),
    ])),
  );
}
