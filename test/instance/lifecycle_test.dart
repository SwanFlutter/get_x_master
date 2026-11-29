import 'package:flutter_test/flutter_test.dart';

import 'package:get_x_master/get_x_master.dart';

/// The pattern from the bug report: an API client that extends GetConnect.
///
/// `GetConnectInterface` uses `with GetLifeCycleBase` and never calls
/// `$configureLifeCycle()`, so registering it threw
/// "Null check operator used on a null value" inside lifecycle.dart.
class ApiService extends GetConnect {}

/// The most minimal lifecycle user: the mixin, no base class.
class BareLifecycle with GetLifeCycleBase {
  int inits = 0;
  int readies = 0;
  int closes = 0;

  @override
  void onInit() {
    inits++;
    super.onInit();
  }

  @override
  void onReady() {
    readies++;
    super.onReady();
  }

  @override
  void onClose() {
    closes++;
    super.onClose();
  }
}

void main() {
  tearDown(Get.reset);

  test('a GetConnect subclass can be injected and deleted', () async {
    final api = Get.put(ApiService());

    expect(Get.isRegistered<ApiService>(), isTrue);
    expect(Get.find<ApiService>(), same(api));
    await Get.delete<ApiService>();
    expect(Get.isRegistered<ApiService>(), isFalse);
  });

  test(
    'a bare GetLifeCycleBase runs its lifecycle through the injector',
    () async {
      final instance = Get.put(BareLifecycle());

      expect(instance.inits, 1);

      await Get.delete<BareLifecycle>();
      expect(instance.closes, 1);
    },
  );

  test('a lazy GetConnect factory is started on first find', () {
    Get.smartLazyPut(() => ApiService(), autoRemove: false);

    expect(Get.isPrepared<ApiService>(), isTrue);
    final first = Get.find<ApiService>();
    expect(Get.isPrepared<ApiService>(), isFalse);
    expect(Get.find<ApiService>(), same(first));

    Get.deleteAll();
    expect(Get.find<ApiService>(), same(first), reason: 'permanent');
  });

  test('an unbound hook says what is wrong instead of a null crash', () {
    final hook = InternalFinalCallback<void>();

    expect(hook.isBound, isFalse);
    expect(hook.call, throwsA(isA<StateError>()));
  });
}
