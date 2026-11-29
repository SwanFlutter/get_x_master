// Web compile/run smoke app.
//
// It touches every module of `get_x_master` (state, DI, routing, HTTP,
// sockets, platform, utils) so that
//   flutter build web --no-deprecated-js-interop
// proves the whole library stays WebAssembly / `package:web` friendly.
import 'package:flutter/foundation.dart';
import 'package:get_x_master/get_x_master.dart';
import 'package:material_ui/material_ui.dart';

class ThemeController extends GetXController {
  final themeMode = ThemeMode.light.obs;
  final settings = <String, String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    // "initial data": must survive navigation.
    settings['appName'] = 'web_smoke';
  }

  void toggle() {
    themeMode.value = themeMode.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    update();
  }
}

class HomeController extends GetXController {
  final count = 0.obs;
  final status = 'idle'.obs;

  late final Worker _debounce;

  @override
  void onInit() {
    super.onInit();
    _debounce = debounce(count, (value) => status.value = 'saved:$value');
    ever<bool>(true.obs, (_) {});
  }

  void increment() => count.value++;

  @override
  void onClose() {
    _debounce.dispose();
    super.onClose();
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final controller = context.find<HomeController>();
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // GetBuilder: rebuilds on controller.update()
            GetBuilder<HomeController>(
              builder: (c) => Text('builds with ${c.count.value}'),
            ),
            // Obx: rebuilds on the Rx read inside the builder
            Obx(() => Text('mode: ${theme.themeMode.value.name}')),
            Obx(() => Text('status: ${controller.status.value}')),
            GetBuilderObs<HomeController>(
              builder: (c) => Text('obs ${c.count.value}'),
            ),
            MultiObx(
              observables: [controller.count, controller.status],
              builder: () => Text('${controller.count.value}'),
            ),
            Text('isWeb: ${GetPlatform.isWeb}'),
            Text('email: ${GetUtils.isEmail('a@b.com')}'),
            FilledButton(
              onPressed: () => Get.toNamed('/second'),
              child: const Text('open second'),
            ),
            FilledButton(
              onPressed: theme.toggle,
              child: const Text('toggle theme'),
            ),
            FilledButton(
              onPressed: controller.increment,
              child: const Text('increment'),
            ),
            FilledButton(
              onPressed: () => Get.snackbar('hello', 'web smoke'),
              child: const Text('snackbar'),
            ),
            FilledButton(
              onPressed: () =>
                  Get.dialog(const AlertDialog(content: Text('dialog'))),
              child: const Text('dialog'),
            ),
            FilledButton(
              onPressed: () async {
                // Compiles the web HTTP implementation (XMLHttpRequest over
                // dart:js_interop + package:web).
                final client = GetConnect()
                  ..timeout = const Duration(seconds: 5);
                final response = await client.get('/assets/AssetManifest.bin');
                if (kDebugMode) print('status: ${response.statusCode}');
                client.dispose();
              },
              child: const Text('http'),
            ),
          ],
        ),
      ),
    );
  }
}

class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Same instance as on the first page: registered with autoRemove: false.
    final theme = Get.smartFind<ThemeController>();
    return Scaffold(
      body: Center(child: Obx(() => Text('second ${theme.settings.length}'))),
    );
  }
}

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.smartLazyPut(() => HomeController());
  }
}

void main() {
  // Global controller: theme + bootstrap data, alive for the whole app.
  Get.smartLazyPut(() => ThemeController(), autoRemove: false);
  runApp(const SmokeApp());
}

class SmokeApp extends StatelessWidget {
  const SmokeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    return Obx(
      () => GetMaterialApp(
        title: 'web smoke',
        theme: ThemeData(useMaterial3: true),
        darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
        themeMode: theme.themeMode.value,
        initialRoute: '/',
        initialBinding: HomeBinding(),
        getPages: [
          GetPage(
            name: '/',
            page: () => const HomePage(),
            binding: HomeBinding(),
          ),
          GetPage(name: '/second', page: () => const SecondPage()),
        ],
      ),
    );
  }
}
