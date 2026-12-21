# GetX Master Bindings, Injection and Lifecycle Management

A comprehensive guide to dependency injection with `GetInstance` / `Get`,
Bindings, and the lifecycle management capabilities around them.

## Table of Contents

- [Overview](#overview)
- [Bindings](#bindings)
- [BindingsBuilder](#bindingsbuilder)
- [Registration Rules and Resolution Cost](#registration-rules-and-resolution-cost)
- [Lifecycle Management](#lifecycle-management)
- [Best Practices](#best-practices)
- [Examples](#examples)

## Overview

GetX provides a sophisticated binding system that allows you to manage dependencies efficiently across your application's routes and widgets. The binding system works seamlessly with GetX's navigation and state management features.

> ⭐ **NEW in `1.3.0`** — routes are registered with `GetPage.typed(PageClass.new)` and
> navigated with the page class (`Get.toNamed(PageClass)`), so a misspelled route is a
> compile error. Bindings are unchanged: `binding:` / `bindings:` work exactly as before.
> The examples below use the typed form; see
> [`lib/src/get_navigation/README.md`](../get_navigation/README.md) for the full guide.

## Bindings

### What are Bindings?

Bindings are classes that extend or implement the `Bindings` abstract class. They define which dependencies should be injected when navigating to a specific route.

### Basic Binding Implementation

```dart
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Register your dependencies here
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<ApiService>(() => ApiService());
    Get.put<DatabaseHelper>(DatabaseHelper(), permanent: true);
  }
}
```

### Using Bindings with Routes

```dart
GetMaterialApp(
  initialRoute: '/home',
  getPages: [
    GetPage.typed(HomeView.new, binding: HomeBinding()),
    GetPage.typed(ProfileView.new, binding: ProfileBinding()),
  ],
)
```

`GetPage.typed(HomeView.new)` derives the route name from the class name (`HomeView` →
`/home`). Pass `path:` when the URL must be exact:

```dart
GetPage.typed(HomeView.new, path: '/', binding: HomeBinding()),
```

## BindingsBuilder

### What is BindingsBuilder?

`BindingsBuilder` is a simplified way to create bindings from a single callback function, eliminating the need to create custom binding classes for simple scenarios.

### Basic BindingsBuilder Usage

```dart
GetPage.typed(
  DashboardView.new,
  binding: BindingsBuilder(() {
    Get.lazyPut(() => DashboardController());
    Get.lazyPut(() => NotificationService());
  }),
)
```

### BindingsBuilder Factory Methods

#### 1. BindingsBuilder.put()

For immediate dependency injection:

```dart
GetPage.typed(
  SettingsView.new,
  binding: BindingsBuilder.put(() => SettingsController()),
)
```

#### 2. BindingsBuilder.lazyPut()

For lazy dependency injection with enhanced memory management:

```dart
GetPage.typed(
  ProductsView.new,
  binding: BindingsBuilder.lazyPut(
    () => ProductsController(),
    fenix: true, // Recreate if deleted
    permanent: false, // Follow smart management
  ),
)
```

#### 3. BindingsBuilder.smartLazyPut() ⭐ **Recommended**

Registers the builder only when nothing is registered for that type yet, so it
is safe to call twice and it never logs a bogus "not registered" error.

```dart
GetPage.typed(
  ChatView.new,
  binding: BindingsBuilder.smartLazyPut(
    () => ChatController(),
    fenix: true,        // keep the factory after the route is disposed
    autoRemove: true,   // SmartManagement may delete it again
  ),
)
```

Parameters, and what each one is really for:

| Parameter | Default | Effect |
|-----------|---------|--------|
| `fenix`   | `Get.smartManagement == keepFactory` | The factory survives a delete, so the next `find()` builds a **new** instance. State is *not* preserved. |
| `autoRemove` | `true` | `false` registers the instance as **permanent**: SmartManagement, `deleteAll()` and `GetBuilder` disposal all leave it alone. |
| `permanent` | `false` | Same as `autoRemove: false`, spelled out. |
| `tag`     | `null` | Registers under a keyed name so two instances of one type can coexist. |

For anything that owns app-wide state — theme, locale, an auth/session store,
data loaded during startup — use `autoRemove: false`, from `main()` or from the
first binding:

```dart
// main(), before runApp(): the theme and its loaded data must outlive
// every route, and must never be rebuilt with fresh state.
Get.smartLazyPut(() => ThemeController(), autoRemove: false);
```

Before this behavior existed, `smartLazyPut()` could not express that: it had no
`permanent` parameter, and the combination of `fenix: true` with route disposal
silently rebuilt the controller, so the theme snapped back and loaded data was
lost.

### Advanced BindingsBuilder Examples

#### Multiple Dependencies

```dart
GetPage.typed(
  ShopView.new,
  binding: BindingsBuilder(() {
    // Core controller
    Get.smartLazyPut(() => ShopController());
    
    // Services
    Get.lazyPut(() => PaymentService(), fenix: true);
    Get.lazyPut(() => CartService(), fenix: true);
    
    // Permanent services
    Get.put(AnalyticsService(), permanent: true);
  }),
)
```

#### Conditional Dependencies

```dart
GetPage.typed(
  AdminView.new,
  binding: BindingsBuilder(() {
    // Always inject basic controller
    Get.smartLazyPut(() => AdminController());
    
    // Conditional service injection
    if (UserManager.hasAdminRights()) {
      Get.lazyPut(() => AdminService());
      Get.lazyPut(() => UserManagementService());
    }
  }),
)
```

#### Tagged Dependencies

```dart
GetPage.typed(
  TenantView.new,
  path: '/multi-tenant/:tenantId',
  binding: BindingsBuilder(() {
    final tenantId = Get.parameters['tenantId'];
    
    // Tenant-specific controllers with tags
    Get.smartLazyPut(
      () => TenantController(tenantId!), 
      tag: tenantId,
    );
    
    Get.lazyPut(
      () => TenantDataService(tenantId!), 
      tag: 'data_$tenantId',
    );
  }),
)
```

## Lifecycle Management

### GetLifeCycle Mixin

The `GetLifeCycle` mixin provides automatic lifecycle management for your controllers:

```dart
class MyController extends GetxController with GetLifeCycle {
  MyController() {
    // Lifecycle is automatically configured
    print('Controller created');
  }

  @override
  void onInit() {
    super.onInit();
    print('Controller initialized');
    // Initialize your data here
  }

  @override
  void onReady() {
    super.onReady();
    print('Controller ready');
    // Perfect place for navigation events, snackbars, etc.
  }

  @override
  void onClose() {
    print('Controller closing');
    // Dispose resources here
    super.onClose();
  }
}
```

### GetLifeCycleBase Mixin

`GetLifeCycleBase` is the low-level half of the lifecycle: it owns the `onInit`
/ `onReady` / `onClose` contract and the `onStart` / `onDelete` hooks the
injector calls. Everything above it (`GetLifeCycle`, `DisposableInterface`,
`GetXController`, `GetxService`) is just this mixin plus a constructor that
wires it up.

```dart
class CustomService with GetLifeCycleBase {
  // No $configureLifeCycle() call needed any more: the hooks bind themselves
  // the first time the injector touches onStart / onDelete.
  @override
  void onInit() {
    print('Service initializing...');
    // Your initialization logic
  }

  @override
  void onClose() {
    print('Service closing...');
    // Your cleanup logic
  }
}
```

`$configureLifeCycle()` is still available and still throws if you call it
twice, but calling it is now optional. That matters for classes that reach the
mixin through a library type rather than through `GetLifeCycle`:

```dart
class ApiService extends GetConnect {}   // GetConnectInterface uses the mixin

Get.put(ApiService()); // onInit runs, and onClose runs when it is deleted
```

Registering such a class used to crash with
`TypeError (Null check operator used on a null value)` inside `lifecycle.dart`:
the mixin's hooks were only bound by `$configureLifeCycle()`, which
`GetConnectInterface` never called, so `Get.put()` threw the moment it tried to
run `onInit()`. A hook that is genuinely unbound now fails with a
`StateError` that names the missing step instead of a bare null-check.

### Lifecycle Methods

| Method | Description | When Called |
|--------|-------------|-------------|
| `onInit()` | Initialize controller data | Immediately after allocation |
| `onReady()` | Ready for navigation events | 1 frame after onInit() |
| `onClose()` | Cleanup before destruction | Before controller deletion |

### GetxServiceMixin

Mark services that should have special lifecycle management:

```dart
class ApiService extends GetxService with GetxServiceMixin {
  // This service will have extended lifecycle management
}
```

## Registration Rules and Resolution Cost

Every registration ends up in one map keyed by `"<Type><tag>"`, holding a small
factory record. Knowing what that record does is enough to predict the whole
behaviour:

| Registered with | `isSingleton` | Survives `delete()` | Deleted by SmartManagement |
|-----------------|---------------|---------------------|----------------------------|
| `Get.put(instance)` | yes | no | yes, unless `permanent: true` |
| `Get.putAsync(build)` | yes | no | yes, unless `permanent: true` |
| `Get.lazyPut(builder)` | yes | only with `fenix: true` | yes, unless `permanent: true` |
| `Get.smartLazyPut(builder)` | yes | by default (`fenix`) | yes, unless `autoRemove: false` |
| `Get.create(builder)` | **no** | n/a — a new object per `find()` | no |

Resolution rules that the API guarantees:

- `find()` resolves in **one** map lookup once the instance is initialized, and
  `isPrepared()` never logs an error for an unknown type. `smartLazyPut()` uses
  a single lookup instead of `isRegistered() + isPrepared()`, which used to
  print `Instance "X" is not registered.` on the happy path.
- `find()` on an unregistered type throws a `StateError` naming the type, the
  tag and the registration calls that would fix it.
- A permanent instance is never linked to a route, so route disposal does not
  try to delete it, and `deleteAll()` skips it up front. `GetBuilder` also skips
  it on dispose. Previously each of those produced an error log per navigation.
- `delete()` on a permanent instance returns `false` and logs at info level, not
  as an error: the protection is working as configured.
- `update<T>()` finds an initialized instance without constructing it, so it is
  safe to call from a setter; use `isPrepared<T>()` if you want to notify only
  when a widget is already listening.

The lookups are also measurably cheaper. `test/benchmarks/benckmark_test.dart`
compares a single `find()` against the old "check registered, check prepared,
then find" sequence over 1 000 000 iterations on the host VM:

```
find() 1 lookup      : 100.8 ns each
legacy 3 lookups     : 249.1 ns each
```

One `Type`-to-key cache entry is created per registered type, so no string is
built per lookup.

## Best Practices

### 1. Choose the Right Binding Method

```dart
// ✅ Good: Use smartLazyPut for most controllers
binding: BindingsBuilder.smartLazyPut(() => HomeController()),

// ✅ Good: Use lazyPut for services that might not be needed
binding: BindingsBuilder.lazyPut(() => OptionalService()),

// ✅ Good: Use put for services that must be immediately available
binding: BindingsBuilder.put(() => CriticalService()),

// ❌ Avoid: Using put for controllers that might not be used
binding: BindingsBuilder.put(() => MaybeUnusedController()),
```

### 2. Lifecycle Management

```dart
class WellManagedController extends GetxController {
  late StreamSubscription _subscription;
  late AnimationController _animationController;

  @override
  void onInit() {
    super.onInit();
    _initializeResources();
  }

  @override
  void onReady() {
    super.onReady();
    _startDataFetching();
  }

  @override
  void onClose() {
    // ✅ Good: Always dispose resources
    _subscription.cancel();
    _animationController.dispose();
    super.onClose();
  }

  void _initializeResources() {
    _animationController = AnimationController(
      duration: Duration(seconds: 1),
      vsync: this,
    );
  }

  void _startDataFetching() {
    _subscription = DataService.stream.listen(onData);
  }
}
```

### 3. Dependency Organization

```dart
// ✅ Good: Organize dependencies logically
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Controllers first
    Get.smartLazyPut(() => HomeController());
    
    // Then services
    Get.lazyPut(() => UserService());
    Get.lazyPut(() => NotificationService());
    
    // Finally, permanent/shared services
    Get.put(AnalyticsService(), permanent: true);
  }
}
```

## Examples

### Complete Route with Bindings

```dart
// main.dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'GetX Bindings Example',
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
    );
  }
}

// app_pages.dart
abstract class AppPages {
  AppPages._();

  static const INITIAL = '/home';

  static final routes = [
    GetPage.typed(HomeView.new, binding: HomeBinding()),
    GetPage.typed(
      ProfileView.new,
      binding: BindingsBuilder.smartLazyPut(() => ProfileController()),
    ),
    GetPage.typed(
      ShopView.new,
      binding: BindingsBuilder(() {
        Get.smartLazyPut(() => ShopController());
        Get.lazyPut(() => CartService(), fenix: true);
        Get.lazyPut(() => PaymentService(), fenix: true);
      }),
    ),
  ];
}

// home_binding.dart
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.smartLazyPut<HomeController>(() => HomeController());
    Get.lazyPut<ApiService>(() => ApiService());
  }
}

// home_controller.dart
class HomeController extends GetxController {
  final ApiService apiService = Get.find();
  
  final _isLoading = false.obs;
  final _userData = Rxn<User>();

  bool get isLoading => _isLoading.value;
  User? get userData => _userData.value;

  @override
  void onInit() {
    super.onInit();
    print('HomeController initialized');
  }

  @override
  void onReady() {
    super.onReady();
    fetchUserData();
  }

  @override
  void onClose() {
    print('HomeController disposed');
    super.onClose();
  }

  Future<void> fetchUserData() async {
    try {
      _isLoading.value = true;
      final user = await apiService.getCurrentUser();
      _userData.value = user;
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch user data');
    } finally {
      _isLoading.value = false;
    }
  }
}
```

### Advanced Binding with Conditional Logic

```dart
class DynamicBinding extends Bindings {
  @override
  void dependencies() {
    // Always register core controller
    Get.smartLazyPut(() => CoreController());
    
    // Conditional service registration
    final userRole = AuthService.getCurrentUserRole();
    
    switch (userRole) {
      case UserRole.admin:
        Get.lazyPut(() => AdminService());
        Get.lazyPut(() => UserManagementService());
        break;
      case UserRole.moderator:
        Get.lazyPut(() => ModerationService());
        break;
      case UserRole.user:
        Get.lazyPut(() => BasicUserService());
        break;
    }
    
    // Feature flag based registration
    if (FeatureFlags.isPaymentEnabled) {
      Get.lazyPut(() => PaymentService(), fenix: true);
    }
    
    // Environment based registration
    if (kDebugMode) {
      Get.lazyPut(() => DebugService());
    }
  }
}
```

### Testing with Bindings

```dart
// test/bindings_test.dart
void main() {
  group('HomeBinding Tests', () {
    setUp(() {
      Get.reset(); // Clean state before each test
    });

    testWidgets('should register all dependencies', (tester) async {
      // Arrange
      final binding = HomeBinding();
      
      // Act
      binding.dependencies();
      
      // Assert
      expect(Get.isRegistered<HomeController>(), isTrue);
      expect(Get.isRegistered<ApiService>(), isTrue);
    });

    testWidgets('should create controller when found', (tester) async {
      // Arrange
      final binding = HomeBinding();
      binding.dependencies();
      
      // Act
      final controller = Get.find<HomeController>();
      
      // Assert
      expect(controller, isA<HomeController>());
      expect(controller.initialized, isTrue);
    });
  });
}
```

---

## Summary

GetX Bindings provide a powerful and flexible way to manage dependencies in your Flutter applications. By using the appropriate binding method and following lifecycle best practices, you can create maintainable and efficient applications.

**Key Takeaways:**
- Use `BindingsBuilder.smartLazyPut()` for most controllers
- Implement proper lifecycle management with `onInit()`, `onReady()`, and `onClose()`
- Organize dependencies logically in your binding classes
- Consider using conditional logic for dynamic dependency registration
- Always clean up resources in `onClose()` to prevent memory leaks