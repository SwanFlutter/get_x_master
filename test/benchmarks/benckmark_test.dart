import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_x_master/get_x_master.dart';

int times = 30;

/// A controller with the smallest surface the injector and the notifier have
/// to deal with, used by the benchmarks below.
class DiBenchmarkController extends GetXController {}

Future<int> valueNotifier() {
  final c = Completer<int>();
  final value = ValueNotifier<int>(0);
  final timer = Stopwatch();
  timer.start();

  value.addListener(() {
    if (times == value.value) {
      timer.stop();
      debugPrint(
        """${value.value} listeners notified | [VALUE_NOTIFIER] time: ${timer.elapsedMicroseconds}ms""",
      );
      c.complete(timer.elapsedMicroseconds);
    }
  });

  for (var i = 0; i < times + 1; i++) {
    value.value = i;
  }

  return c.future;
}

Future<int> getValue() {
  final c = Completer<int>();
  final value = Value<int>(0);
  final timer = Stopwatch();
  timer.start();

  value.addListener(() {
    if (times == value.value) {
      timer.stop();
      debugPrint(
        """${value.value} listeners notified | [GETX_VALUE] time: ${timer.elapsedMicroseconds}ms""",
      );
      c.complete(timer.elapsedMicroseconds);
    }
  });

  for (var i = 0; i < times + 1; i++) {
    value.value = i;
  }

  return c.future;
}

Future<int> stream() {
  final c = Completer<int>();

  final value = StreamController<int>();
  final timer = Stopwatch();
  timer.start();

  value.stream.listen((v) {
    if (times == v) {
      timer.stop();
      debugPrint(
        """$v listeners notified | [STREAM] time: ${timer.elapsedMicroseconds}ms""",
      );
      c.complete(timer.elapsedMicroseconds);
      value.close();
    }
  });

  for (var i = 0; i < times + 1; i++) {
    value.add(i);
  }

  return c.future;
}

Future<int> getStream() {
  final c = Completer<int>();

  final value = GetStream<int>();
  final timer = Stopwatch();
  timer.start();

  value.listen((v) {
    if (times == v) {
      timer.stop();
      debugPrint(
        """$v listeners notified | [GET_STREAM] time: ${timer.elapsedMicroseconds}ms""",
      );
      c.complete(timer.elapsedMicroseconds);
    }
  });

  for (var i = 0; i < times + 1; i++) {
    value.add(i);
  }

  return c.future;
}

Future<int> miniStream() {
  final c = Completer<int>();

  final value = MiniStream<int>();
  final timer = Stopwatch();
  timer.start();

  value.listen((v) {
    if (times == v) {
      timer.stop();
      debugPrint(
        """$v listeners notified | [MINI_STREAM] time: ${timer.elapsedMicroseconds}ms""",
      );
      c.complete(timer.elapsedMicroseconds);
    }
  });

  for (var i = 0; i < times + 1; i++) {
    value.add(i);
  }

  return c.future;
}

void main() {
  test('dependency injection: find() returns the registered instance', () {
    debugPrint('============================================');
    debugPrint('GET_INSTANCE LOOKUP BENCHMARK');
    debugPrint('-----------');

    const iterations = 1000000;
    final controller = DiBenchmarkController();
    final instance = GetInstance()..put(controller);
    addTearDown(Get.reset);
    expect(instance.find<DiBenchmarkController>(), same(controller));

    // Warm up: the Type -> key cache has to be filled before it is measured.
    for (var i = 0; i < 1000; i++) {
      instance.find<DiBenchmarkController>();
    }

    var watch = Stopwatch()..start();
    for (var i = 0; i < iterations; i++) {
      instance.find<DiBenchmarkController>();
    }
    watch.stop();
    final fast = watch.elapsedMicroseconds;

    // The old path: "is it registered?", "is the factory prepared?", then find.
    // Three map accesses plus the string keys, repeated for every check.
    watch = Stopwatch()..start();
    for (var i = 0; i < iterations; i++) {
      if (instance.isRegistered<DiBenchmarkController>()) {
        instance.isPrepared<DiBenchmarkController>();
        instance.find<DiBenchmarkController>();
      }
    }
    watch.stop();
    final legacy = watch.elapsedMicroseconds;

    debugPrint(
      '$iterations find() in ${fast}us (${(fast * 1000 / iterations).toStringAsFixed(1)}ns each)',
    );
    debugPrint(
      '$iterations legacy lookups in ${legacy}us (${(legacy * 1000 / iterations).toStringAsFixed(1)}ns each)',
    );
    debugPrint(
      'find() is ${calculatePercentage(legacy, fast)}% faster than the legacy lookup',
    );
    debugPrint('-----------');
    // Relative wall-clock timings depend on the VM and machine load.
    expect(instance.find<DiBenchmarkController>(), same(controller));
  });

  test('update() notifies each active listener once', () {
    debugPrint('============================================');
    debugPrint('CONTROLLER UPDATE BENCHMARK');
    debugPrint('-----------');

    const iterations = 300000;
    final controller = DiBenchmarkController();

    // No listener at all: the notification must not walk any list.
    for (var i = 0; i < 5000; i++) {
      controller.update();
    }
    var watch = Stopwatch()..start();
    for (var i = 0; i < iterations; i++) {
      controller.update();
    }
    watch.stop();
    final silent = watch.elapsedMicroseconds;

    var notified = 0;
    final remove = controller.addListener(() => notified++);
    for (var i = 0; i < 5000; i++) {
      controller.update();
    }
    notified = 0;
    watch = Stopwatch()..start();
    for (var i = 0; i < iterations; i++) {
      controller.update();
    }
    watch.stop();
    final notifiedUs = watch.elapsedMicroseconds;
    remove();
    controller.update();
    controller.dispose();

    expect(notified, iterations);
    debugPrint('$iterations silent update() in ${silent}us');
    debugPrint('$iterations notified update() in ${notifiedUs}us');
    debugPrint('-----------');
  });

  test('percentage test', () {
    debugPrint('============================================');
    debugPrint('PERCENTAGE TEST');

    const referenceValue = 200;
    const requestedValue = 100;

    debugPrint(
      '''
referenceValue is ${calculatePercentage(referenceValue, requestedValue)}% more than requestedValue''',
    );
    expect(calculatePercentage(referenceValue, requestedValue), 100);
  });
  test('run benchmarks from ValueNotifier', () async {
    times = 30;
    debugPrint('============================================');
    debugPrint('VALUE_NOTIFIER X GETS_VALUE TEST');
    debugPrint('-----------');
    await getValue();
    await valueNotifier();
    debugPrint('-----------');

    times = 30000;
    final getx = await getValue();
    final dart = await valueNotifier();
    debugPrint('-----------');

    debugPrint('ValueNotifier delay $dart ms to made $times requests');
    debugPrint('GetValue delay $getx ms to made $times requests');
    debugPrint('-----------');
    debugPrint(
      '''
GetValue is ${calculatePercentage(dart, getx).round()}% faster than Default ValueNotifier with $times requests''',
    );
  });

  test('run benchmarks from Streams', () async {
    times = 30;
    debugPrint('============================================');
    debugPrint('DART STREAM X GET_STREAM X GET_MINI_STREAM TEST');
    debugPrint('-----------');
    var getx = await getStream();
    var mini = await miniStream();
    var dart = await stream();
    debugPrint('-----------');
    debugPrint(
      '''
GetStream is ${calculatePercentage(dart, mini).round()}% faster than Default Stream with $times requests''',
    );
    debugPrint('-----------');

    times = 30000;
    dart = await stream();
    getx = await getStream();
    mini = await miniStream();

    times = 60000;
    dart = await stream();
    getx = await getStream();
    mini = await miniStream();
    debugPrint('-----------');
    debugPrint('dart_stream delay $dart ms to made $times requests');
    debugPrint('getX_stream delay $getx ms to made $times requests');
    debugPrint('getX_mini_stream delay $mini ms to made $times requests');
    debugPrint('-----------');
    debugPrint(
      '''
GetStream is ${calculatePercentage(dart, mini).round()}% faster than Default Stream with $times requests''',
    );
  });
}

int calculatePercentage(int dart, int getX) {
  return (dart / getX * 100).round() - 100;
}
