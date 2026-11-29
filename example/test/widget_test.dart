import 'package:flutter_test/flutter_test.dart';

import 'package:example/hub/demo_entry.dart';
import 'package:example/hub/demo_registry.dart';

void main() {
  test('every demo is registered once', () {
    final titles = demoRegistry.map((entry) => entry.title).toList();
    expect(titles.toSet().length, titles.length);
    expect(demoRegistry.length, greaterThan(10));
  });

  test('every category has at least one demo', () {
    for (final category in DemoCategory.values) {
      expect(
        demoRegistry.any((entry) => entry.category == category),
        isTrue,
        reason: 'no demo in ${category.label}',
      );
    }
  });
}
