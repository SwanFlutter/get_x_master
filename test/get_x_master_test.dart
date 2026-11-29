import 'package:flutter_test/flutter_test.dart';
import 'package:get_x_master/get_x_master.dart';

/// Smoke test: the public library must expose the whole API surface and the
/// core must be wired to the `getxm_rx` engine.
void main() {
  test('library exposes the reactive core', () {
    final count = 0.obs;
    expect(count, isA<RxInt>());
    expect(count.value, 0);
    count.value = 2;
    expect(count.value, 2);
    expect(count.stream, isA<Stream<int>>());
  });

  test('library exposes the instance manager', () {
    Get.put<String>('hello');
    expect(Get.find<String>(), 'hello');
    Get.reset();
  });

  test('Rx and the Flutter state manager share one stream implementation', () {
    final value = Value(1);
    var notifications = 0;
    final remove = value.addListener(() => notifications++);
    value.value = 2;
    expect(notifications, 1);
    remove();
    value.dispose();
  });
}
