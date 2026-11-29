import 'dart:async' show Completer;

import 'package:flutter/semantics.dart' show SemanticsBinding;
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
  final transportStatus = 'transport: idle'.obs;

  late final Worker _debounce;

  @override
  void onInit() {
    super.onInit();
    _debounce = debounce(count, (value) => status.value = 'saved:$value');
    ever<bool>(true.obs, (_) {});
  }

  void increment() => count.value++;

  Future<void> checkTransport() async {
    transportStatus.value = 'transport: running';
    final client = GetConnect()..timeout = const Duration(seconds: 3);
    try {
      final response = await client.get<Map<String, dynamic>>('/smoke-json');
      if (response.statusCode != 200 ||
          response.body?['message'] != 'browser OK' ||
          (await response.bodyBytes!.expand((chunk) => chunk).toList())
              .isEmpty) {
        throw StateError('HTTP JSON or response bytes failed');
      }
      final empty = await client.get<void>('/smoke-empty');
      if (empty.statusCode != 204 || empty.bodyString?.isNotEmpty == true) {
        throw StateError('HTTP 204 failed');
      }
      final retry = await client.get<String>('/smoke-retry');
      final error = ExceptionHandler.fromResponse(retry);
      if (error is! ServiceUnavailableException ||
          (error.retryAfter?.inSeconds ?? 0) < 1) {
        throw StateError('HTTP Retry-After failed');
      }
      final slowClient = GetConnect()
        ..timeout = const Duration(milliseconds: 200);
      try {
        final slow = await slowClient.get<String>('/smoke-slow');
        if (slow.isOk) throw StateError('HTTP timeout was not enforced');
      } finally {
        slowClient.dispose();
      }

      final endpoint = Uri.base.resolve('/smoke-ws');
      final socket = client.socket(
        endpoint
            .replace(scheme: endpoint.scheme == 'https' ? 'wss' : 'ws')
            .toString(),
      );
      final echoed = Completer<void>();
      var gotText = false;
      var gotBytes = false;
      void finishIfReady() {
        if (gotText && gotBytes && !echoed.isCompleted) echoed.complete();
      }

      socket.on('echo', (value) {
        gotText = value == 'browser OK';
        finishIfReady();
      });
      socket.onMessage((value) {
        if (value is List<int>) {
          gotBytes = value.join(',') == '1,2,255';
          finishIfReady();
        }
      });
      socket.onOpen(() {
        socket.emit('echo', 'browser OK');
        socket.send(<int>[1, 2, 255]);
      });
      socket.connect();
      await echoed.future.timeout(const Duration(seconds: 3));
      socket.close();
      transportStatus.value = 'transport: passed';
    } catch (error) {
      transportStatus.value = 'transport: failed ($error)';
    } finally {
      client.dispose();
    }
  }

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
            Obx(() => Text(controller.transportStatus.value)),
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
              onPressed: () => Get.dialog(
                AlertDialog(
                  content: const Text('smoke dialog'),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back<void>(),
                      child: const Text('close dialog'),
                    ),
                  ],
                ),
              ),
              child: const Text('dialog'),
            ),
            FilledButton(
              onPressed: controller.checkTransport,
              child: const Text('check transport'),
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
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => Text('second ${theme.settings.length}')),
            FilledButton(
              onPressed: () => Get.back<void>(),
              child: const Text('go back'),
            ),
          ],
        ),
      ),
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
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();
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
