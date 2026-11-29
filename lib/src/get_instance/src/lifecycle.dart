import '../../get_core/get_core.dart';

/// Special callable class to keep the contract of a regular method, and avoid
/// overrides if you extend the class that uses it, as Dart has no final
/// methods.
/// Used in `DisposableInterface` to avoid the danger of overriding onStart.
class InternalFinalCallback<T> {
  ValueUpdater<T>? _callback;

  InternalFinalCallback({ValueUpdater<T>? callback}) : _callback = callback;

  /// Whether a lifecycle method is bound to this hook.
  bool get isBound => _callback != null;

  T call() {
    final callback = _callback;
    if (callback == null) {
      throw StateError(
        'A lifecycle callback was called on an object that never bound it. '
        'A class that uses "with GetLifeCycleBase" must call '
        r'$configureLifeCycle'
        '() from its constructor - extending GetLifeCycle, GetXController or '
        'GetxService does it for you.',
      );
    }
    return callback();
  }
}

/// The [GetLifeCycle]
///
/// ```dart
/// class SomeController with GetLifeCycle {
///   SomeController() {
///     configureLifeCycle();
///   }
/// }
/// ```
mixin GetLifeCycleBase {
  /// Called at the exact moment the widget is allocated in memory.
  /// It uses an internal "callable" type, to avoid any @overrides in subclases.
  /// This method should be internal and is required to define the
  /// lifetime cycle of the subclass.
  final InternalFinalCallback<void> _onStartHook =
      InternalFinalCallback<void>();

  /// Called at the exact moment the instance is allocated in memory.
  /// It uses an internal "callable" type, to avoid any @overrides in
  /// subclasses. This method should be internal and is required to define the
  /// lifetime cycle of the subclass.
  ///
  /// The hooks bind themselves on first use, so a class that only mixes in
  /// [GetLifeCycleBase] (like `GetConnect`) works even when it never calls
  /// [$configureLifeCycle] from its constructor.
  InternalFinalCallback<void> get onStart {
    if (!_bound) _bindHooks();
    return _onStartHook;
  }

  final InternalFinalCallback<void> _onDeleteHook =
      InternalFinalCallback<void>();

  /// Internal callback that starts the cycle of this controller.
  InternalFinalCallback<void> get onDelete {
    if (!_bound) _bindHooks();
    return _onDeleteHook;
  }

  bool _bound = false;

  void _bindHooks() {
    _onStartHook._callback = _onStart;
    _onDeleteHook._callback = _onDelete;
    _bound = true;
  }

  /// Called immediately after the widget is allocated in memory.
  /// You might use this to initialize something for the controller.
  void onInit() {}

  /// Called 1 frame after onInit(). It is the perfect place to enter
  /// navigation events, like snackbar, dialogs, or a new route, or
  /// async request.
  void onReady() {}

  /// Called before [onDelete] method. [onClose] might be used to
  /// dispose resources used by the controller. Like closing events,
  /// or streams before the controller is destroyed.
  /// Or dispose objects that can potentially create some memory leaks,
  /// like TextEditingControllers, AnimationControllers.
  /// Might be useful as well to persist some data on disk.
  void onClose() {}

  bool _initialized = false;

  /// Checks whether the controller has already been initialized.
  bool get initialized => _initialized;

  // Internal callback that starts the cycle of this controller.
  void _onStart() {
    if (_initialized) return;
    onInit();
    _initialized = true;
  }

  bool _isClosed = false;

  /// Checks whether the controller has already been closed.
  bool get isClosed => _isClosed;

  // Internal callback that starts the cycle of this controller.
  void _onDelete() {
    if (_isClosed) return;
    _isClosed = true;
    onClose();
  }

  void $configureLifeCycle() {
    _checkIfAlreadyConfigured();
    _bindHooks();
  }

  void _checkIfAlreadyConfigured() {
    if (_initialized) {
      throw """You can only call configureLifeCycle once. 
The proper place to insert it is in your class's constructor 
that inherits GetLifeCycle.""";
    }
  }
}

abstract class GetLifeCycle with GetLifeCycleBase {
  GetLifeCycle() {
    $configureLifeCycle();
  }
}

/// Allow track difference between GetxServices and GetxControllers
mixin GetxServiceMixin {}

/// GetxService is a special type of GetxController that persists in memory.
/// It's never removed and is ideal for services that need to be available
/// throughout the entire app lifecycle.
///
/// Example:
/// ```dart
/// class AuthService extends GetxService {
///   final isLoggedIn = false.obs;
///
///   Future<void> login(String email, String password) async {
///     // Login logic
///     isLoggedIn.value = true;
///   }
///
///   void logout() {
///     isLoggedIn.value = false;
///   }
/// }
///
/// // Register in InitialBinding
/// class InitialBinding extends Bindings {
///   @override
///   void dependencies() {
///     Get.put(AuthService(), permanent: true);
///   }
/// }
/// ```
abstract class GetxService extends GetLifeCycle with GetxServiceMixin {
  GetxService() : super();
}
