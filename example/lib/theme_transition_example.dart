import 'package:get_x_master/get_x_master.dart';

/// Standalone demo for the theme change animations of [GetMaterialApp].
///
/// Run it with:
/// ```sh
/// flutter run -t lib/theme_transition_example.dart
/// ```
///
/// `themeTransition` defaults to [ThemeTransition.none] (the plain instant
/// switch). Pick any other value here and toggle the theme to see it.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(ThemeTransitionDemoController());
  runApp(const ThemeTransitionExampleApp());
}

class ThemeTransitionDemoController extends GetXController {
  static const List<Color> seeds = <Color>[
    Colors.indigo,
    Colors.teal,
    Colors.deepOrange,
    Colors.pink,
    Colors.green,
  ];

  final Rx<ThemeTransition> transition = ThemeTransition.circularReveal.obs;
  final Rx<ThemeTransitionOrigin> origin = ThemeTransitionOrigin.center.obs;
  final RxInt durationMs = 700.obs;
  final Rx<Color> seed = Colors.indigo.obs;
  final Rx<ThemeMode> mode = ThemeMode.light.obs;

  ThemeData themeOf(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seed.value,
      brightness: brightness,
    ),
    useMaterial3: true,
  );

  ThemeData get lightTheme => themeOf(Brightness.light);

  ThemeData get darkTheme => themeOf(Brightness.dark);

  /// Switches the theme through the package API, so the transition plays.
  void toggleMode() {
    final next = mode.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    mode.value = next;
    Get.changeThemeMode(next);
  }

  /// Replaces the theme data itself (not only the mode).
  void changeSeed(Color color) {
    seed.value = color;
    Get.changeTheme(lightTheme);
  }
}

class ThemeTransitionExampleApp extends StatelessWidget {
  const ThemeTransitionExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ThemeTransitionDemoController>();

    return Obx(
      () => GetMaterialApp(
        title: 'Theme transition',
        debugShowCheckedModeBanner: false,
        theme: controller.lightTheme,
        darkTheme: controller.darkTheme,
        themeMode: controller.mode.value,
        themeTransition: controller.transition.value,
        themeTransitionDuration: Duration(
          milliseconds: controller.durationMs.value,
        ),
        themeTransitionOrigin: controller.origin.value,
        home: const ThemeTransitionDemoPage(),
      ),
    );
  }
}

class ThemeTransitionDemoPage extends StatelessWidget {
  const ThemeTransitionDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ThemeTransitionDemoController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme transition'),
        actions: <Widget>[
          Obx(
            () => Switch(
              value: controller.mode.value == ThemeMode.dark,
              onChanged: (_) => controller.toggleMode(),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _Section(
            title: 'Animation (themeTransition)',
            child: Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final transition in ThemeTransition.values)
                    ChoiceChip(
                      label: Text(transition.name),
                      selected: controller.transition.value == transition,
                      onSelected: (_) =>
                          controller.transition.value = transition,
                    ),
                ],
              ),
            ),
          ),
          _Section(
            title: 'Origin (themeTransitionOrigin)',
            child: Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final origin in ThemeTransitionOrigin.values)
                    ChoiceChip(
                      label: Text(origin.name),
                      selected: controller.origin.value == origin,
                      onSelected:
                          controller.transition.value ==
                              ThemeTransition.circularReveal
                          ? (_) => controller.origin.value = origin
                          : null,
                    ),
                ],
              ),
            ),
          ),
          _Section(
            title: 'Duration (themeTransitionDuration)',
            child: Obx(
              () => Slider(
                value: controller.durationMs.value.toDouble(),
                min: 200,
                max: 1500,
                divisions: 13,
                label: '${controller.durationMs.value} ms',
                onChanged: (value) =>
                    controller.durationMs.value = value.round(),
              ),
            ),
          ),
          _Section(
            title: 'Seed color (Get.changeTheme)',
            child: Obx(
              () => Wrap(
                spacing: 12,
                children: <Widget>[
                  for (final color in ThemeTransitionDemoController.seeds)
                    InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => controller.changeSeed(color),
                      child: CircleAvatar(
                        backgroundColor: color,
                        child: controller.seed.value == color
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const _PreviewCard(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.toggleMode,
        icon: const Icon(Icons.dark_mode),
        label: const Text('Toggle theme'),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: context.textTheme.titleMedium),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

/// A few themed widgets, so the change is easy to see.
class _PreviewCard extends StatelessWidget {
  const _PreviewCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Preview', style: context.textTheme.titleLarge),
            const SizedBox(height: 6),
            const Text('Cards, buttons and inputs repaint with the new theme.'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton(onPressed: () {}, child: const Text('Filled')),
                ElevatedButton(onPressed: () {}, child: const Text('Elevated')),
                OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
                const Chip(label: Text('Chip')),
              ],
            ),
            const SizedBox(height: 16),
            const LinearProgressIndicator(value: 0.6),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: 'Text field',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.favorite),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
