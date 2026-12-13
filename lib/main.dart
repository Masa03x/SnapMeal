import 'package:flutter/material.dart';
import 'recipe_matching.dart';

void main() => runApp(const SnapMealApp());

const forest = Color(0xFF18543D);
const pale = Color(0xFFE7F2DF);
const paper = Color(0xFFFAF9F4);
const ink = Color(0xFF183328);

class SnapMealApp extends StatelessWidget {
  const SnapMealApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SnapMeal',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: paper,
      colorScheme: ColorScheme.fromSeed(seedColor: forest),
      appBarTheme: const AppBarThemeData(
        backgroundColor: paper,
        foregroundColor: forest,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: forest,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    ),
    home: const HomeScreen(),
  );
}

class PhotoOption {
  const PhotoOption(this.name, this.file);
  final String name;
  final String file;
}

const photoOptions = <PhotoOption>[
  PhotoOption('Tomato', 'assets/images/tomato.jpg'),
  PhotoOption('Broccoli', 'assets/images/broccoli.jpg'),
  PhotoOption('Chicken breast', 'assets/images/chicken.jpg'),
  PhotoOption('Bell pepper', 'assets/images/pepper.jpg'),
  PhotoOption('Onion', 'assets/images/onion.jpg'),
];

class SnapHeading extends StatelessWidget {
  const SnapHeading(this.title, this.subtitle, {super.key});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(
        color: ink, fontWeight: FontWeight.w800, fontSize: 28, height: 1.17,
      )),
      const SizedBox(height: 8),
      Text(subtitle, style: const TextStyle(
        color: Color(0xFF626E65), fontSize: 15, height: 1.4,
      )),
    ],
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('SnapMeal', style: TextStyle(fontWeight: FontWeight.w800))),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: forest, borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.eco_rounded, color: pale, size: 46),
                const SizedBox(height: 22),
                const Text('Make something good with what you have.',
                  style: TextStyle(
                    color: Colors.white, fontSize: 30,
                    fontWeight: FontWeight.w800, height: 1.2,
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Turn your ingredients into meal ideas instead of letting food go to waste.',
                  style: TextStyle(color: Colors.white, height: 1.5),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context, MaterialPageRoute<void>(builder: (_) => const PhotoPickerScreen()),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: pale, foregroundColor: forest,
                  ),
                  icon: const Icon(Icons.image_search_rounded),
                  label: const Text('Choose ingredients'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const SnapHeading('How SnapMeal works', 'Three easy steps to find a meal.'),
          const SizedBox(height: 18),
          const StepCard(Icons.photo_library_outlined, '1. Choose photos',
            'Select from five photos already in the app.'),
          const StepCard(Icons.checklist_rounded, '2. Check ingredients',
            'Correct or add ingredients before searching.'),
          const StepCard(Icons.restaurant_menu_rounded, '3. Find recipes',
            'See what you can cook and what you still need.'),
        ],
      ),
    ),
  );
}

class StepCard extends StatelessWidget {
  const StepCard(this.icon, this.title, this.description, {super.key});
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(18),
    ),
    child: Row(children: [
      CircleAvatar(backgroundColor: pale, child: Icon(icon, color: forest)),
      const SizedBox(width: 14),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: ink)),
          const SizedBox(height: 4),
          Text(description, style: const TextStyle(color: Color(0xFF626E65))),
        ],
      )),
    ]),
  );
}

class PhotoPickerScreen extends StatefulWidget {
  const PhotoPickerScreen({super.key});

  @override
  State<PhotoPickerScreen> createState() => _PhotoPickerScreenState();
}

class _PhotoPickerScreenState extends State<PhotoPickerScreen> {
  final Set<String> selected = <String>{};

  @override
  Widget build(BuildContext context) {
    final photos = photoOptions.where((photo) => selected.contains(photo.name)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('SnapMeal')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const SnapHeading('Choose your ingredients',
              'Select one or more ingredient photos to try the app.'),
            const SizedBox(height: 10),
            const Text('These are five built-in photos for the first user test.',
              style: TextStyle(color: Color(0xFF626E65))),
            const SizedBox(height: 18),
            LayoutBuilder(builder: (context, constraints) {
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: photoOptions.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: constraints.maxWidth > 640 ? 3 : 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.83,
                ),
                itemBuilder: (context, i) {
                  final photo = photoOptions[i];
                  final chosen = selected.contains(photo.name);
                  return Semantics(
                    label: photo.name + (chosen ? ', selected' : ', not selected'),
                    button: true,
                    child: InkWell(
                      onTap: () => setState(() {
                        if (chosen) {
                          selected.remove(photo.name);
                        } else {
                          selected.add(photo.name);
                        }
                      }),
                      child: Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(19),
                          border: Border.all(
                            color: chosen ? forest : const Color(0xFFE2E8DF),
                            width: chosen ? 3 : 1,
                          ),
                        ),
                        child: Column(children: [
                          Expanded(child: Stack(fit: StackFit.expand, children: [
                            Image.asset(photo.file, fit: BoxFit.cover),
                            Positioned(
                              right: 9, top: 9,
                              child: CircleAvatar(
                                radius: 15,
                                backgroundColor: chosen ? forest : Colors.white,
                                child: Icon(
                                  chosen ? Icons.check_rounded : Icons.circle_outlined,
                                  color: chosen ? Colors.white : forest, size: 19,
                                ),
                              ),
                            ),
                          ])),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(photo.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold, color: ink),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(22, 8, 22, 16),
        child: FilledButton.icon(
          onPressed: photos.isEmpty ? null : () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => IngredientReviewScreen(
              originalPhotos: photos,
            )),
          ),
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(photos.isEmpty ? 'Select at least one photo'
            : 'Continue with ' + photos.length.toString() + ' photo(s)'),
        ),
      ),
    );
  }
}

class IngredientReviewScreen extends StatefulWidget {
  const IngredientReviewScreen({super.key, required this.originalPhotos});
  final List<PhotoOption> originalPhotos;

  @override
  State<IngredientReviewScreen> createState() => _IngredientReviewScreenState();
}

class _IngredientReviewScreenState extends State<IngredientReviewScreen> {
  late List<String> ingredients;

  @override
  void initState() {
    super.initState();
    ingredients = widget.originalPhotos.map((p) => p.name).toList();
  }

  Future<void> changeIngredient({int? index}) async {
    final controller = TextEditingController(text: index == null ? '' : ingredients[index]);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(index == null ? 'Add ingredient' : 'Edit ingredient'),
        content: TextField(
          controller: controller, autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Ingredient name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save')),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || result == null || result.trim().isEmpty) return;
    setState(() {
      if (index == null) {
        ingredients.add(result.trim());
      } else {
        ingredients[index] = result.trim();
      }
      ingredients = RecipeMatcher.unique(ingredients);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Review ingredients')),
    body: SafeArea(child: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SnapHeading('Are these ingredients right?',
          'Check the names before finding matching recipes.'),
        const SizedBox(height: 20),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: widget.originalPhotos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(widget.originalPhotos[i].file,
                width: 110, height: 100, fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: 22),
        ...ingredients.asMap().entries.map((entry) => Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.check_circle, color: forest),
            title: Text(entry.value),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: 'Edit ingredient', icon: const Icon(Icons.edit_outlined),
                onPressed: () => changeIngredient(index: entry.key),
              ),
              IconButton(
                tooltip: 'Remove ingredient', icon: const Icon(Icons.delete_outline),
                onPressed: () => setState(() => ingredients.removeAt(entry.key)),
              ),
            ]),
          ),
        )),
        const SizedBox(height: 15),
        OutlinedButton.icon(
          onPressed: () => changeIngredient(),
          icon: const Icon(Icons.add),
          label: const Text('Add ingredient'),
        ),
      ],
    )),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(22, 8, 22, 16),
      child: FilledButton.icon(
        onPressed: ingredients.isEmpty ? null : () => Navigator.push(context,
          MaterialPageRoute<void>(builder: (_) => RecipeSuggestionsScreen(
            ingredients: List<String>.of(ingredients),
          )),
        ),
        icon: const Icon(Icons.restaurant_menu),
        label: const Text('Find recipes'),
      ),
    ),
  );
}

class RecipeSuggestionsScreen extends StatefulWidget {
  const RecipeSuggestionsScreen({super.key, required this.ingredients});
  final List<String> ingredients;

  @override
  State<RecipeSuggestionsScreen> createState() => _RecipeSuggestionsScreenState();
}

class _RecipeSuggestionsScreenState extends State<RecipeSuggestionsScreen> {
  bool onlyFull = false;
  bool quick = false;

  @override
  Widget build(BuildContext context) {
    final all = RecipeMatcher.match(widget.ingredients, sampleRecipes);
    final shown = all.where((m) =>
      (!onlyFull || m.missing.isEmpty) && (!quick || m.recipe.minutes <= 25)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Your recipes')),
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          SnapHeading('Meals for your ingredients',
            all.length.toString() + ' matching recipes found.'),
          const SizedBox(height: 16),
          Wrap(spacing: 10, children: [
            FilterChip(
              label: const Text('Use what I have'), selected: onlyFull,
              onSelected: (v) => setState(() => onlyFull = v),
            ),
            FilterChip(
              label: const Text('Quick meals'), selected: quick,
              onSelected: (v) => setState(() => quick = v),
            ),
          ]),
          const SizedBox(height: 16),
          if (shown.isEmpty)
            const Card(child: Padding(
              padding: EdgeInsets.all(25),
              child: Text('No recipes match these filters. Try changing your ingredients or filters.'),
            )),
          ...shown.map((match) => Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.push(context,
                MaterialPageRoute<void>(
                  builder: (_) => RecipeDetailsScreen(match: match),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(17),
                child: Row(children: [
                  Container(
                    width: 70, height: 80,
                    decoration: BoxDecoration(
                      color: pale, borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: Text(match.recipe.emoji,
                      style: const TextStyle(fontSize: 35))),
                  ),
                  const SizedBox(width: 15),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(match.recipe.name,
                        style: const TextStyle(fontSize: 17,
                          fontWeight: FontWeight.w800, color: ink)),
                      const SizedBox(height: 5),
                      Text(match.available.length.toString() + ' of ' +
                        match.recipe.ingredients.length.toString() + ' ingredients available',
                        style: const TextStyle(color: forest)),
                      const SizedBox(height: 4),
                      Text(match.recipe.minutes.toString() + ' min • ' +
                        (match.missing.isEmpty ? 'Everything available' :
                          match.missing.length.toString() + ' missing'),
                        style: const TextStyle(color: Color(0xFF68736B))),
                    ],
                  )),
                  const Icon(Icons.chevron_right, color: forest),
                ]),
              ),
            ),
          )),
        ],
      )),
    );
  }
}

class RecipeDetailsScreen extends StatelessWidget {
  const RecipeDetailsScreen({super.key, required this.match});
  final RecipeMatch match;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Recipe details')),
    body: SafeArea(child: ListView(
      padding: const EdgeInsets.all(23),
      children: [
        Center(child: Text(match.recipe.emoji, style: const TextStyle(fontSize: 84))),
        const SizedBox(height: 14),
        SnapHeading(match.recipe.name, match.recipe.description),
        const SizedBox(height: 8),
        Text(match.recipe.minutes.toString() + ' minutes',
          style: const TextStyle(fontWeight: FontWeight.w600, color: forest)),
        const SizedBox(height: 25),
        const Text('What you have',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink)),
        const SizedBox(height: 9),
        ...match.available.map((item) => ListTile(
          dense: true, leading: const Icon(Icons.check_circle, color: forest),
          title: Text(item),
        )),
        if (match.missing.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text('What you still need',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink)),
          ...match.missing.map((item) => ListTile(
            dense: true, leading: const Icon(Icons.shopping_basket_outlined),
            title: Text(item),
          )),
        ],
        const SizedBox(height: 22),
        const Text('How to make it',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink)),
        const SizedBox(height: 9),
        ...match.recipe.steps.asMap().entries.map((entry) => Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(
                radius: 17, backgroundColor: pale,
                child: Text((entry.key + 1).toString(),
                  style: const TextStyle(color: forest, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 13),
              Expanded(child: Text(entry.value)),
            ]),
          ),
        )),
        const SizedBox(height: 14),
        const Text('Check ingredient freshness and cook food safely. SnapMeal does not verify food safety.',
          style: TextStyle(color: Color(0xFF626E65))),
      ],
    )),
  );
}
