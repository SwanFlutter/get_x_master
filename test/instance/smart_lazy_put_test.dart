import 'package:flutter_test/flutter_test.dart';
import 'package:get_x_master/get_x_master.dart';
import 'package:material_ui/material_ui.dart';

/// A controller that behaves like a real theme + initial-data controller:
/// it holds state that must survive navigation.
class ThemeController extends GetXController {
  ThemeController() {
    instances++;
  }

  static int instances = 0;
  static int inits = 0;

  static void resetCounters() {
    instances = 0;
    inits = 0;
  }

  final themeMode = ThemeMode.light.obs;
  final items = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    inits++;
    items.add('loaded-from-storage');
  }

  void toggle() {
    themeMode.value = themeMode.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }
}

class SecondController extends GetXController {
  SecondController() {
    instances++;
  }

  static int instances = 0;
}

class _HomePage extends StatelessWidget {
  const _HomePage({this.title = 'home'});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<ThemeController>(
        builder: (controller) => Column(
          children: [
            Text('$title|${controller.items.length}'),
            Text('mode:${controller.themeMode.value.name}'),
            TextButton(
              onPressed: () => Get.toNamed('/second'),
              child: const Text('go'),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  final loggedErrors = <String>[];

  setUp(() {
    ThemeController.resetCounters();
    SecondController.instances = 0;
    loggedErrors.clear();
    Get.log = (text, {bool isError = false}) {
      if (isError) loggedErrors.add(text);
    };
  });

  tearDown(() {
    Get.log = defaultLogWriterCallback;
    Get.reset();
    Get.smartManagement = SmartManagement.full;
  });

  group('registration', () {
    test('a fresh smartLazyPut does not report an error', () {
      Get.smartLazyPut(() => ThemeController());
      expect(loggedErrors, isEmpty);
      expect(Get.isRegistered<ThemeController>(), isTrue);
      expect(ThemeController.instances, 0, reason: 'must stay lazy');
    });

    test('a repeated smartLazyPut does not replace the factory', () {
      Get.smartLazyPut(() => ThemeController());
      final first = Get.find<ThemeController>();
      Get.smartLazyPut(() => ThemeController());
      expect(Get.find<ThemeController>(), same(first));
      expect(ThemeController.instances, 1);
      expect(loggedErrors, isEmpty);
    });

    test('smartLazyPut can mark an instance as permanent', () {
      Get.smartLazyPut(() => ThemeController(), permanent: true);
      Get.find<ThemeController>();
      GetInstance().delete<ThemeController>();
      expect(Get.isRegistered<ThemeController>(), isTrue);
      expect(ThemeController.instances, 1);
    });

    test('autoRemove: false keeps the instance across a full delete', () {
      Get.smartLazyPut(() => ThemeController(), autoRemove: false);
      final first = Get.find<ThemeController>();
      Get.deleteAll();
      expect(Get.find<ThemeController>(), same(first));
      expect(ThemeController.instances, 1);
      expect(loggedErrors, isEmpty);
    });
  });

  group('widget lifecycle', () {
    Future<void> pumpApp(WidgetTester tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          initialBinding: BindingsBuilder(
            () => Get.smartLazyPut(() => ThemeController(), autoRemove: false),
          ),
          initialRoute: '/',
          getPages: [
            GetPage(name: '/', page: () => const _HomePage()),
            GetPage(
              name: '/second',
              page: () => const _HomePage(title: '2nd'),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the controller survives a push + pop', (tester) async {
      await pumpApp(tester);
      expect(find.text('home|1'), findsOneWidget);

      final first = Get.find<ThemeController>();
      Get.find<ThemeController>().toggle();
      await tester.pumpAndSettle();

      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(Get.find<ThemeController>(), same(first));

      Get.back();
      await tester.pumpAndSettle();

      expect(Get.find<ThemeController>(), same(first));
      expect(ThemeController.instances, 1);
      expect(ThemeController.inits, 1);
      expect(first.themeMode.value, ThemeMode.dark);
      expect(loggedErrors, isEmpty);
    });

    testWidgets('a GetBuilder that did not create the controller keeps it', (
      tester,
    ) async {
      Get.smartLazyPut(() => ThemeController(), autoRemove: false);
      final first = Get.find<ThemeController>();

      await tester.pumpWidget(
        MaterialApp(
          home: GetBuilder<ThemeController>(
            builder: (controller) => Text('${controller.items.length}'),
          ),
        ),
      );
      await tester.pump();

      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pump();

      expect(Get.isRegistered<ThemeController>(), isTrue);
      expect(Get.find<ThemeController>(), same(first));
      expect(ThemeController.instances, 1);
      expect(loggedErrors, isEmpty);
    });

    testWidgets(
      'a builder-owned controller is still released with the widget',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: GetBuilder<ThemeController>(
              init: ThemeController(),
              builder: (controller) => Text('${controller.items.length}'),
            ),
          ),
        );
        await tester.pump();

        await tester.pumpWidget(const MaterialApp(home: SizedBox()));
        await tester.pump();

        expect(Get.isRegistered<ThemeController>(), isFalse);
        expect(loggedErrors, isEmpty);
      },
    );
  });
}
