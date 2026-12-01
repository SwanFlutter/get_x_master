import 'package:flutter_test/flutter_test.dart';
import 'package:get_x_master/get_x_master.dart';

Widget _home() => Scaffold(
  appBar: AppBar(title: const Text('t')),
  body: const Text('b'),
);

void main() {
  tearDown(Get.reset);

  testWidgets('GetMaterialApp (material_ui) provides MaterialLocalizations', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        locale: const Locale('fa', 'IR'),
        fallbackLocale: const Locale('fa', 'IR'),
        home: _home(),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    final ctx = tester.element(find.byType(AppBar));
    expect(MaterialLocalizations.of(ctx), isNotNull);
  });

  testWidgets('GetMaterialApp loads Persian Material localizations', (
    tester,
  ) async {
    const persian = Locale('fa', 'IR');
    const customColor = Color(0xFF1565C0);
    await tester.pumpWidget(
      GetMaterialApp(
        locale: persian,
        supportedLocales: const [persian],
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: customColor),
        ),
        home: _home(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final ctx = tester.element(find.byType(AppBar));
    expect(Localizations.localeOf(ctx), persian);
    expect(MaterialLocalizations.of(ctx), isA<MaterialLocalizationFa>());
    expect(
      Theme.of(ctx).colorScheme,
      ColorScheme.fromSeed(seedColor: customColor),
    );
  });

  testWidgets('GetMaterialApp.router loads Persian Material localizations', (
    tester,
  ) async {
    const persian = Locale('fa', 'IR');
    await tester.pumpWidget(
      GetMaterialApp.router(
        locale: persian,
        supportedLocales: const [persian],
        getPages: [GetPage(name: '/', page: _home)],
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final ctx = tester.element(find.byType(AppBar));
    expect(Localizations.localeOf(ctx), persian);
    expect(MaterialLocalizations.of(ctx), isA<MaterialLocalizationFa>());
  });

  testWidgets('GetMaterialApp gives custom localization delegates priority', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        locale: const Locale('en', 'US'),
        localizationsDelegates: const [DefaultMaterialLocalizations.delegate],
        home: _home(),
      ),
    );
    await tester.pumpAndSettle();

    final ctx = tester.element(find.byType(AppBar));
    expect(MaterialLocalizations.of(ctx), isA<DefaultMaterialLocalizations>());
  });
}
