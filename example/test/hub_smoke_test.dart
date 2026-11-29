import 'package:flutter_test/flutter_test.dart';

import 'package:example/hub/hub_app.dart';
import 'package:example/hub/hub_settings.dart';
import 'package:get_x_master/get_x_master.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    Get.put(HubSettings(), permanent: true);
  });

  tearDown(Get.reset);

  testWidgets('the hub renders inside GetMaterialApp', (tester) async {
    await tester.pumpWidget(const HubApp());
    await tester.pumpAndSettle();

    expect(find.byType(GetMaterialApp), findsOneWidget);
    expect(find.text('GetX Master Examples'), findsOneWidget);
    // The list is lazy: only the visible rows are in the tree.
    expect(find.byType(ListTile), findsWidgets);
    expect(find.text('Reactive GetView demo'), findsOneWidget);
  });

  testWidgets('filtering narrows the list', (tester) async {
    await tester.pumpWidget(const HubApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'multi obx');
    await tester.pumpAndSettle();

    expect(find.text('Multi Obx'), findsOneWidget);
    expect(find.text('Reactive GetView demo'), findsNothing);
  });

  testWidgets('hub settings survive opening and closing a demo', (
    tester,
  ) async {
    await tester.pumpWidget(const HubApp());
    await tester.pumpAndSettle();

    const title = 'Responsive example';
    final settings = Get.find<HubSettings>();
    settings.mark(title, ok: true);
    await tester.enterText(find.byType(TextField), 'extended responsive');
    await tester.pumpAndSettle();

    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    expect(find.text('Enhanced Responsive Example'), findsOneWidget);

    Get.back();
    await tester.pumpAndSettle();

    expect(find.text('GetX Master Examples'), findsOneWidget);
    expect(Get.find<HubSettings>(), same(settings));
    expect(settings.passed, contains(title));
  });
}
