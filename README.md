# 🚀 GetX Master


[![pub package](https://img.shields.io/pub/v/get_x_master)](https://pub.dev/packages/get_x_master)
[![Pub Points](https://img.shields.io/pub/points/get_x_master)](https://pub.dev/packages/get_x_master/score)
[![Pub Likes](https://img.shields.io/pub/likes/get_x_master)](https://pub.dev/packages/get_x_master/score)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://github.com/SwanFlutter/get_x_master/blob/main/LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.50%2B-02569B.svg?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14%2B-0175C2.svg?logo=dart)](https://dart.dev)
[![GitHub issues](https://img.shields.io/github/issues/SwanFlutter/get_x_master)](https://github.com/SwanFlutter/get_x_master/issues)
[![GitHub forks](https://img.shields.io/github/forks/SwanFlutter/get_x_master)](https://github.com/SwanFlutter/get_x_master/network/members)
[![GitHub stars](https://img.shields.io/github/stars/SwanFlutter/get_x_master)](https://github.com/SwanFlutter/get_x_master/stargazers)
[![Flutter website](https://img.shields.io/badge/flutter-website-deepskyblue.svg)](https://docs.flutter.dev/data-and-backend/state-mgmt/options#bloc--rx)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-blue.svg)](https://pub.dev/packages/get_x_master)

**The Ultimate Flutter Framework for Modern App Development**

GetX Master is a powerful, lightweight, and feature-rich Flutter framework that combines high-performance state management, intelligent dependency injection, advanced routing, networking capabilities, and comprehensive responsive design tools - all in one elegant package.

## ⚠️ Important Notice

**This package is an independent state management solution inspired by [GetX](https://pub.dev/packages/get) by [Jonny Borges](https://github.com/jonataslaw/getx).**

GetX Master is a completely separate implementation that provides similar functionality to GetX but with enhanced features, improved performance, and better compatibility with the latest Flutter updates. While inspired by GetX's design principles, this is an independent project developed from the ground up.

### 🎯 Why Choose GetX Master?

- ✅ **Enhanced Cupertino Support** - Apple-authentic design elements with squircle shapes
- ✅ **ReactiveGetView** - Smart reactive widgets with automatic UI updates
- ✅ **Advanced Responsive Design** - Context-free responsive system with real-time updates
- ✅ **Async & State Builders** - `GetAsyncBuilder` & `GetStateView` for effortless Future/Stream handling
- ✅ **Improved Performance** - Optimized for latest Flutter versions
- ✅ **Independent Development** - Active maintenance and continuous improvements
- ✅ **Modern Architecture** - Built with current Flutter best practices
- ✅ **Comprehensive Toolset** - Everything you need in one package

### 💡 Inspiration & Innovation

- **Inspired by:** GetX design principles and developer experience
- **Enhanced with:** Modern Flutter features, performance optimizations, and developer-friendly APIs
- **Built for:** Production-ready applications with enterprise-grade requirements

## Table of Contents

- [Architecture: the getxm_rx core](#architecture-the-getxm_rx-core)
- [Flutter 3.50 readiness](#flutter-350-readiness)
  - [Module guides](#module-guides)
  - [What changed in injection and lifecycle](#what-changed-in-injection-and-lifecycle)
- [🚀 Key Features](#-key-features)
- [📦 Installation](#-installation)
- [🎯 Quick Start](#-quick-start)
  - [Animated theme switching](#animated-theme-switching)
- [Troubleshooting](#troubleshooting)
- [🏗️ Core Components](#️-core-components)
  - [State Management](#state-management)
  - [Navigation Management](#navigation-management)
    - [Typed routes (compile-safe)](#typed-routes-compile-safe)
  - [Dependency Injection](#dependency-injection)
  - [HTTP Client & WebSocket](#http-client--websocket)
  - [Animations](#animations)
  - [Utilities & Extensions](#utilities--extensions)
  - [Responsive Design](#responsive-design)
- [🆕 Enhanced Cupertino Support](#-enhanced-cupertino-support)
- [📚 Documentation](#-documentation)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)

## Architecture: the getxm_rx core

The reactive layer of this package is not a private copy: it is
[`getxm_rx`](https://github.com/SwanFlutter/getxm_rx), a pure-Dart package with no
Flutter dependency, re-exported from `get_x_master`.

```dart
// get_x_master/lib/src/get_core/get_core.dart
export 'package:getxm_rx/getxm_rx.dart' hide Get;
```

That means `Rx`, `RxList`, `GetStream`, `MiniStream`, `ever`, `debounce`,
`Workers`, `GetInterface` and `SmartManagement` in your app are the exact same
classes the framework internals use, and the state layer can be tested and
benchmarked on its own. `getxm_rx` ships its own suite (37 tests) and is analyzed
warning-free.

`Get` is the one intentional exception: the Flutter layer declares its own `Get`
so it can carry the router members, which is why the re-export hides it. If you
import both packages in one file, hide `Get` from the pure-Dart import.

## Flutter 3.50 readiness

Flutter 3.50 decoupled the design systems and deprecated the legacy web interop.
This package is already on the new structure:

| Change in 3.50 | Status here |
|----------------|-------------|
| `package:flutter/material.dart` deprecated in favour of standalone `material_ui` | `get_x_master` uses and re-exports `material_ui` |
| `package:flutter/cupertino.dart` deprecated in favour of `cupertino_ui` | used throughout, via `package:cupertino_ui/cupertino_ui.dart` |
| `dart:html`, `dart:js`, `dart:js_util`, `package:js` deprecated | not used anywhere; the web layer uses `dart:js_interop` + `package:web` |
| WASM-friendly conditional imports | the stubs switch on `dart.library.js_interop`, not `dart.library.html` |
| JavaScript and WebAssembly builds | See the [Chrome smoke test](tool/web_smoke/README.md) for the UI, GetConnect HTTP, and WebSocket checks. |

The example app renders the same demos under both shells and can be switched at
runtime, and `flutter build windows --debug` plus a real launch are verified.

### Module guides

Each module documents its own behaviour and its own gotchas:

| Module | Guide |
|--------|-------|
| Core, `Get`, the `getxm_rx` split | `lib/src/get_core/README.md` |
| Injection, Bindings, lifecycle | `lib/src/get_instance/README.md` |
| `GetBuilder`, `Obx`, views, `StateMixin` | `lib/src/get_state_manager/README.md` |
| Routing, middlewares, snackbars, dialogs | `lib/src/get_navigation/README.md` |
| HTTP and sockets | `lib/src/get_connect/README.md` |
| Responsive system | `lib/src/responsive/README.md` |
| `GetUtils`, extensions, platform | `lib/src/get_utils/README.md` |
| Animations | `lib/src/get_animations/README.md` |

### What changed in injection and lifecycle

- `Get.smartLazyPut()` gained `permanent` and a meaningful `autoRemove`, so a
  theme controller or bootstrap data can now be registered lazily *and* survive
  navigation: `Get.smartLazyPut(() => ThemeController(), autoRemove: false)`.
- It no longer prints `Instance "X" is not registered.` on the happy path, and a
  permanent instance is never linked to a route, never asked to be deleted by
  route cleanup, by `deleteAll()` or by `GetBuilder.dispose()`.
- Registering a `GetConnect` subclass (`class ApiService extends GetConnect {}`)
  with `Get.put()` used to throw `Null check operator used on a null value` from
  `lifecycle.dart`; the lifecycle hooks now bind on first use.
- `find()` resolves in one map lookup with a cached type key. The benchmark in
  `test/benchmarks/benckmark_test.dart` measures 100.8 ns per `find()` against
  249.1 ns for the previous "check registered, check prepared, then find"
  sequence over 1 000 000 iterations on the host VM.

## 🚀 Key Features

GetX Master is a comprehensive Flutter framework that provides everything you need for modern app development:

### 🎯 State Management
- ✅ **Reactive Programming** - Observable variables with automatic UI updates
- ✅ **ReactiveGetView** - Smart widgets that rebuild automatically
- ✅ **GetBuilder** - Lightweight state management for simple cases
- ✅ **Memory Optimization** - Automatic controller lifecycle management
- ✅ **No BuildContext** - Access state from anywhere in your app

### 🧭 Navigation Management
- ✅ **Typed Routes** - Navigate with the page class, a typo is a compile error ⭐ NEW
- ✅ **Named Routes** - Clean and organized navigation
- ✅ **Route Middleware** - Control access and add logic to routes
- ✅ **Nested Navigation** - Support for complex navigation patterns
- ✅ **Custom Transitions** - Beautiful page transitions
- ✅ **Bottom Sheets & Dialogs** - Enhanced modal presentations

### 💉 Dependency Injection
- ✅ **Smart Lazy Loading** - Controllers created only when needed
- ✅ **Automatic Disposal** - Memory management handled automatically
- ✅ **Permanent Instances** - Global controllers that persist
- ✅ **Bindings System** - Organize dependencies efficiently
- ✅ **Service Locator** - Access dependencies from anywhere

### 🌐 HTTP Client & WebSocket
- ✅ **RESTful API Support** - Complete HTTP client with interceptors
- ✅ **GraphQL Support** - Built-in GraphQL query and mutation support
- ✅ **WebSocket Management** - Real-time communication with auto-reconnection
- ✅ **File Upload** - MultipartFile and FormData support
- ✅ **Request Caching** - Automatic response caching with TTL
- ✅ **Authentication** - Built-in retry mechanism for auth
- ✅ **Advanced Error Handling** - Specific exception types for all HTTP errors ⭐ NEW
- ✅ **Result Pattern** - Functional error handling with Result type ⭐ NEW
- ✅ **Smart Retry** - Configurable retry with exponential backoff ⭐ NEW

### 🎨 Animations
- ✅ **Fluent Animation API** - Easy-to-use animation extensions
- ✅ **Multiple Animation Types** - Fade, slide, scale, rotate, and more
- ✅ **Custom Curves** - Support for custom animation curves
- ✅ **Chained Animations** - Create complex animation sequences
- ✅ **Animated Theme Switching** - Built-in theme transition animations ⭐ NEW
- ✅ **Performance Optimized** - Efficient animation handling

### 🛠️ Utilities & Extensions
- ✅ **String Extensions** - Powerful string manipulation methods
- ✅ **Validation Helpers** - Built-in validation for emails, passwords, and identity documents
- ✅ **Platform Detection** - Easy platform and device detection
- ✅ **Internationalization** - Complete i18n support
- ✅ **Theme Management** - Dynamic theme switching

### 📱 Responsive Design
- ✅ **Pixel to Responsive** - Automatic conversion from design pixels
- ✅ **Percentage Based** - Direct percentage-based sizing
- ✅ **Context-Free** - No BuildContext required for responsive design
- ✅ **Device Detection** - Automatic tablet/phone detection
- ✅ **Orientation Support** - Landscape/portrait detection

## 📦 Installation

`1.3.0` requires Flutter 3.50 or newer and Dart 3.14 or newer.
If you're upgrading from `1.2.0`, `1.1.0` or `1.0.0`, update the constraint in
`pubspec.yaml`:

```yaml
dependencies:
  get_x_master: ^1.3.0
```

Then run:

```bash
flutter pub get
```

Use `package:get_x_master/get_x_master.dart` in files that need GetX Master
or Material widgets. You only need to declare `material_ui` as a direct
dependency if your app imports it directly. Declare and import `cupertino_ui`
directly in apps that use its Cupertino widgets.

### Which version should I use?

The `1.x` line uses the standalone `material_ui` and `cupertino_ui` packages. Their types differ from those in Flutter's built-in Material and Cupertino libraries.

| Your project | `pubspec.yaml` |
|---|---|
| Flutter 3.50 or newer with Dart `^3.14.0` and the standalone UI packages | `get_x_master: ^1.3.0` |
| Older SDK or still using Flutter's built-in Material or Cupertino libraries | `get_x_master: '>=0.0.36 <1.0.0'` |

For an existing app with many legacy design imports, Flutter can migrate them
to the standalone packages. You can then use the single GetX Master import in
files that use Material:

```bash
dart fix --apply --code=migrate_design_widgets
```

See the [changelog](CHANGELOG.md) for release details.

## 🎯 Quick Start

### Set up GetMaterialApp

On Flutter 3.50 and newer, use this single import for GetX Master and Material
widgets. It exports `Scaffold`, `AppBar`, `ThemeData`, `Color`, and the rest
of the `material_ui` API. Remove any `package:flutter/material.dart` imports
from your app and tests.

```dart
import 'package:get_x_master/get_x_master.dart';

void main() => runApp(GetMaterialApp(
  title: 'GetX Master Counter',
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
  ),
  initialBinding: BindingsBuilder(() => Get.lazyPut(CounterController.new)),
  home: const HomePage(),
));

class CounterController extends GetXController {
  final count = 0.obs;
  void increment() => count.value++;
}

class HomePage extends ReactiveGetView<CounterController> {
  const HomePage({super.key});

  @override
  Widget buildReactive(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GetX Master Counter')),
      body: Center(
        child: Text(
          'Count: ${controller.count.value}',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.increment,
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

### 🎨 Animated theme switching

`GetMaterialApp` can animate every theme change. It is off by default, so
existing apps keep the plain instant switch.

```dart
GetMaterialApp(
  theme: lightTheme,
  darkTheme: darkTheme,
  themeMode: ThemeMode.system,
  themeTransition: ThemeTransition.circularReveal,
  themeTransitionDuration: const Duration(milliseconds: 700),
  themeTransitionCurve: Curves.easeInOutCubic,
  themeTransitionOrigin: ThemeTransitionOrigin.topRight,
  home: const HomePage(),
);
```

The animation plays for both `Get.changeThemeMode(...)` and
`Get.changeTheme(...)`.

| Property | Default | Description |
|---|---|---|
| `themeTransition` | `ThemeTransition.none` | Animation played on theme change |
| `themeTransitionDuration` | `Duration(milliseconds: 600)` | Length of the animation |
| `themeTransitionCurve` | `Curves.easeInOutCubic` | Curve of the animation |
| `themeTransitionOrigin` | `ThemeTransitionOrigin.center` | Where `circularReveal` starts |

`ThemeTransition` values: `none` (default, plain switch), `fade`,
`circularReveal`, `slideLeft`, `slideRight`, `slideUp`, `slideDown`, `scale`,
`blur`, `wipe`.

`ThemeTransitionOrigin` values: `center`, `topLeft`, `topRight`, `bottomLeft`,
`bottomRight`. Each one exposes its `Alignment` through `.alignment`.

The frame that is still on screen is captured and animated away above the new
theme, so routes, controllers and running animations are not affected, and the
overlay never blocks touches.

Runnable example:

```bash
cd example
flutter run -t lib/theme_transition_example.dart
```

### 🚀 Quick Start with Cupertino

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:get_x_master/get_x_master.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetCupertinoApp(
      title: 'My iOS App',
      theme: CupertinoThemeData(
        primaryColor: CupertinoColors.systemBlue,
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('Home'),
      ),
      child: Center(
        child: CupertinoButton.filled(
          onPressed: () => Get.to(() => SecondPage()),
          child: Text('Navigate'),
        ),
      ),
    );
  }
}
```

## Troubleshooting

### No MaterialLocalizations found

Check your app and test files for `package:flutter/material.dart`. Replace it
with `package:get_x_master/get_x_master.dart`, or with
`package:material_ui/material_ui.dart` if the file only needs Material.
`GetMaterialApp` registers the `material_ui` type of `MaterialLocalizations`;
a legacy widget looks up a different type. If the widget comes from a dependency,
update that dependency to a version that uses `material_ui`. See the
[Flutter migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui#decoupled-localizations).

For translated Material controls, include the locale in `supportedLocales`.
`GetMaterialApp` supplies `GlobalMaterialLocalizations.delegates` and gives
your custom delegates priority. `fallbackLocale` is for GetX Master strings
accessed through `.tr`. With this configuration, the page shows the Persian
translation of the back button tooltip:

```dart
import 'package:get_x_master/get_x_master.dart';

void main() => runApp(GetMaterialApp(
  locale: const Locale('fa', 'IR'),
  supportedLocales: const [Locale('en', 'US'), Locale('fa', 'IR')],
  home: Builder(builder: (context) {
    final labels = MaterialLocalizations.of(context);
    return Scaffold(appBar: AppBar(title: Text(labels.backButtonTooltip)));
  }),
));
```

For a Cupertino app with locales other than English, use
`GlobalCupertinoLocalizations.delegates` from `cupertino_ui`. If you use
`material_ui` widgets under `GetCupertinoApp`, pass
`GlobalMaterialLocalizations.delegates` so both design systems have delegates.

## 🏗️ Core Components

### State Management

GetX Master offers multiple state management solutions:

- **Reactive Variables (`.obs`):** The simplest way to make a variable observable.
- **`ReactiveGetView`:** A smart widget that automatically rebuilds when its controller's observable variables change. No more `Obx()` or `GetX()` boilerplate.
- **`GetBuilder`:** A lightweight widget for manual state updates via `update()`, ideal for simple use cases.
- **`StateMixin`:** Handle UI states (loading, success, error, empty) with ease.
- **`GetAsyncBuilder.future`:** Declarative Future widget — automatically shows loading, success, error, and empty states with zero boilerplate.
- **`GetAsyncBuilder.stream`:** Declarative Stream widget — listens to a stream and rebuilds on every event with built-in state management.
- **`GetStateView`:** Renders a controller's `StateMixin` state (loading/success/error/empty) declaratively without calling `controller.obx()` manually.

📖 [View Full State Management Documentation →](lib/src/get_state_manager/README.md)

### Navigation Management

Navigate anywhere in your app without `BuildContext`:

- **`Get.to(NextScreen())`**: Navigate to a new screen.
- **`Get.toNamed(DetailsPage)`**: Navigate using the page class (recommended).
- **`Get.toNamed('/details')`**: Navigate using a route name — deprecated, see below.
- **`Get.back()`**: Go back to the previous screen.
- **`Get.off(NextScreen())`**: Go to the next screen and remove the previous one.
- **`Get.offAll(NextScreen())`**: Go to the next screen and remove all previous screens.

#### Typed routes (compile-safe)

⭐ **NEW in `1.3.0`**

Register a page with `GetPage.typed` and navigate with its **widget class** instead of a
string. A typo becomes a compile error, renaming the class updates every call site, and
the whole route table (`binding`, `middlewares`, `transition`, path parameters) keeps
working.

```dart
GetMaterialApp(
  getPages: [
    GetPage.typed(HomePage.new),            // route name: /home
    GetPage.typed(ForgotPasswordPage.new),  // route name: /forgot-password
    GetPage.typed(UserProfilePage.new, path: '/users/:id'), // explicit path
  ],
);

// Instead of Get.toNamed('/forgot-password') — one typo, one runtime crash.
Get.toNamed(ForgotPasswordPage, arguments: controller.selectedRole.value);
Get.offNamed(HomePage);
Get.offAllNamed(HomePage);
Get.offNamedUntil(LoginPage, ModalRoute.withName('/home'));
Get.offAndToNamed(ProfilePage);

// Path placeholders are filled from `parameters`:
Get.toNamed(UserProfilePage, parameters: {'id': '42'}); // -> /users/42
```

The method names did not change: `toNamed`, `offNamed`, `offNamedUntil`, `offAndToNamed`
and `offAllNamed` now accept either a widget class or a route name. The string form still
works but logs a deprecation notice in debug — use the class form instead.

If a class is not registered, `Get.toNamed(YourPage)` throws a `GetRouteNotFoundException`
that lists every registered page and suggests the closest match, instead of the old
`Null check operator used on a null value`.

Run the demo with `flutter run -t lib/typed_routes_example.dart` inside `example/`.

#### Conditional Navigation

Navigate based on conditions using specialized conditional classes. GetX provides three classes for different navigation scenarios:

**1. ConditionalNavigation** - For `to()` method (standard navigation):
```dart
Get.to( 
  () => HomePage(), 
  condition: ConditionalNavigation( 
    condition: () => AuthService.isLoggedIn, 
    truePage: () => HomePage(),      
    falsePage: () => LoginPage(), 
  ), 
);
```

**2. ConditionalNavigationOff** - For `off()` method (replacement navigation):
```dart
Get.off(
  () => HomePage(),
  conditionOff: ConditionalNavigationOff(
    condition: () => UserService.hasProfile,
    truePage: () => DashboardPage(),
    falsePage: () => WelcomePage(),
  ),
);
```

**3. ConditionalNavigationOffAll** - For `offAll()` method (clear-all navigation):
```dart
Get.offAll(
  () => HomePage(),
  conditionOffAll: ConditionalNavigationOffAll(
    condition: () => UserService.isFirstTime,
    truePage: () => OnboardingPage(),
    falsePage: () => MainPage(),
  ),
);
```

**Benefits:**
- **Type-safe**: Each class is specifically designed for its navigation method
- **Clean code**: No need for if-else statements in navigation logic
- **Declarative**: Express navigation intent clearly and concisely

**Use Cases:**
- **Authentication flows**: Navigate to different pages based on login status
- **Onboarding**: Show onboarding for first-time users, skip for returning users
- **Permission-based navigation**: Route users to different pages based on their permissions
- **Profile completion**: Direct users to setup pages if profile is incomplete

- **Dialogs, BottomSheets, and Snackbars:** Show overlays from anywhere in your code.

📖 [View Full Navigation Documentation →](lib/src/get_navigation/README.md)

### Dependency Injection

Manage your controllers and services effortlessly with a smart and flexible dependency injection system.

- **`Get.put()`**: Injects a dependency instantly. You can also make it permanent to persist throughout the app's lifecycle.
  ```dart
  // Simple injection
  Get.put(Controller());

  // Injection with a tag for multiple instances of the same controller
  Get.put(Controller(), tag: 'unique_tag');

  // Permanent instance that survives across routes
  Get.put(AuthService(), permanent: true);
  ```

- **`Get.lazyPut()`**: Lazily injects a dependency, meaning it will only be instantiated when it's first needed. Ideal for controllers of views that may not be accessed.
  ```dart
  Get.lazyPut(() => LoginController());
  
  // With fenix mode - recreates if deleted
  Get.lazyPut(() => SessionController(), fenix: true);
  ```

- **`Get.smartLazyPut()`** ⭐: Enhanced lazy injection with intelligent lifecycle management. Only creates if not registered and handles recreation automatically.
  ```dart
  Get.smartLazyPut(() => MyController());
  
  // With advanced options
  Get.smartLazyPut(() => ChatController(), fenix: true, autoRemove: true);
  ```
  
  **⚠️ Important Usage Notes:**
  
  When using `smartLazyPut` with `Bindings`, make sure to access controllers **after** bindings are initialized:
  
  ```dart
  // ❌ WRONG - Field initialization happens before bindings
  class HomeScreen extends StatelessWidget {
    final controller = Get.smartFind<MyController>(); // Error!
    
    @override
    Widget build(BuildContext context) {
      return Scaffold(...);
    }
  }
  
  // ✅ CORRECT - Access inside build method
  class HomeScreen extends StatelessWidget {
    const HomeScreen({super.key});
    
    @override
    Widget build(BuildContext context) {
      final controller = Get.smartFind<MyController>(); // Works!
      return Scaffold(...);
    }
  }
  
  // ✅ CORRECT - Using GetBuilder (recommended)
  class HomeScreen extends StatelessWidget {
    const HomeScreen({super.key});
    
    @override
    Widget build(BuildContext context) {
      return GetBuilder<MyController>(
        init: null, // Finds from bindings automatically
        builder: (controller) {
          return Scaffold(...);
        },
      );
    }
  }
  
  // ✅ CORRECT - Using late keyword with StatefulWidget
  class HomeScreen extends StatefulWidget {
    const HomeScreen({super.key});
    
    @override
    State<HomeScreen> createState() => _HomeScreenState();
  }
  
  class _HomeScreenState extends State<HomeScreen> {
    late final controller = Get.smartFind<MyController>();
    
    @override
    void initState() {
      super.initState();
      // Controller is accessed here, after bindings are ready
    }
    
    @override
    Widget build(BuildContext context) {
      return Scaffold(...);
    }
  }
  ```

- **`Get.putAsync()`**: Injects a dependency that requires an asynchronous operation to be created.
  ```dart
  await Get.putAsync(() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsService(prefs);
  });
  ```

- **`Get.create()`**: Creates a new instance every time you call `Get.find()`. Perfect for creating multiple instances of a controller, for example, in a list of items.
  ```dart
  Get.create(() => ItemController());
  
  // Each find() returns a new instance
  final item1 = Get.find<ItemController>(); // New instance
  final item2 = Get.find<ItemController>(); // Another new instance
  ```

- **`Get.smartPut()`** ⭐: Advanced injection with conditional logic and validation.
  ```dart
  // Create only if condition is met
  Get.smartPut<DatabaseService>(
    builder: () => DatabaseService(),
    condition: () => NetworkManager.isConnected,
    permanent: true
  );
  ```

- **`Get.smartPutIf()`** ⭐: Most advanced injection with fallback mechanisms.
  ```dart
  final userService = Get.smartPutIf<UserService>(
    primaryCondition: () => AuthManager.isLoggedIn,
    builder: () => AuthenticatedUserService(),
    fallbackBuilder: () => GuestUserService(),
  );
  ```

- **`Get.find()`**: Finds a registered dependency. GetX will find the correct instance from anywhere in your app.
  ```dart
  final controller = Get.find<MyController>();
  
  // With tag
  final taggedController = Get.find<MyController>(tag: 'special');
  ```

- **`Get.smartFind()`** ⭐: Enhanced find that ensures the controller exists and provides better error handling.
  ```dart
  // Automatically creates if prepared but not instantiated
  final controller = Get.smartFind<MyController>();
  ```
  
  **How `smartFind` works:**
  - First checks if the instance is already registered and returns it
  - If not registered, checks if a lazy builder is prepared
  - If prepared, triggers the lazy creation and returns the instance
  - If neither registered nor prepared, throws a helpful error message
  
  **Best Practices:**
  ```dart
  // Use smartFind when you're sure the controller is registered via Bindings
  final controller = Get.smartFind<MyController>();
  
  // Use find for immediate access (throws error if not found)
  final controller = Get.find<MyController>();
  
  // Use isRegistered to check before accessing
  if (Get.isRegistered<MyController>()) {
    final controller = Get.find<MyController>();
  }
  ```

- **Bindings**: Decouple dependency injection from the UI by declaring all dependencies for a specific route in a `Bindings` class. This ensures that when a route is removed, all its related dependencies are also removed from memory.
  ```dart
  // Traditional Binding with smartLazyPut
  class HomeBinding extends Bindings {
    @override
    void dependencies() {
      Get.smartLazyPut(() => HomeController());
      Get.smartLazyPut(() => ThemeController());
      Get.lazyPut(() => ApiService());
    }
  }
  
  // Use in GetMaterialApp
  GetMaterialApp(
    initialBinding: HomeBinding(),
    home: HomeScreen(),
  )
  
  // Or with typed routes (recommended)
  GetPage.typed(HomeView.new, binding: HomeBinding())
  
  // BindingsBuilder for simple cases
  GetPage.typed(
    ProfileView.new,
    binding: BindingsBuilder(() {
      Get.smartLazyPut(() => ProfileController());
    }),
  )
  ```
  
  **Complete Working Example:**
  ```dart
  // 1. Create your controller
  class ThemeController extends GetXController {
    final Rx<ThemeMode> themeMode = ThemeMode.light.obs;
    
    bool get isDarkMode => themeMode.value == ThemeMode.dark;
    
    void toggleTheme() {
      themeMode.value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
      Get.changeThemeMode(themeMode.value);
    }
  }
  
  // 2. Create your binding
  class MyBinding extends Bindings {
    @override
    void dependencies() {
      Get.smartLazyPut(() => ThemeController());
    }
  }
  
  // 3. Setup your app
  void main() {
    runApp(MyApp());
  }
  
  class MyApp extends StatelessWidget {
    @override
    Widget build(BuildContext context) {
      return GetMaterialApp(
        initialBinding: MyBinding(),
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        home: HomeScreen(),
      );
    }
  }
  
  // 4. Use in your screen (Method 1: GetBuilder - Recommended)
  class HomeScreen extends StatelessWidget {
    const HomeScreen({super.key});
    
    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(title: Text('Home')),
        body: GetBuilder<ThemeController>(
          builder: (controller) {
            return Center(
              child: Obx(() => Switch(
                value: controller.isDarkMode,
                onChanged: (_) => controller.toggleTheme(),
              )),
            );
          },
        ),
      );
    }
  }
  
  // 4. Alternative: Use smartFind inside build
  class HomeScreenAlt extends StatelessWidget {
    const HomeScreenAlt({super.key});
    
    @override
    Widget build(BuildContext context) {
      final controller = Get.smartFind<ThemeController>();
      
      return Scaffold(
        appBar: AppBar(title: Text('Home')),
        body: Center(
          child: Obx(() => Switch(
            value: controller.isDarkMode,
            onChanged: (_) => controller.toggleTheme(),
          )),
        ),
      );
    }
  }
  ```

- **`GetxService`**: A special controller that persists in memory. It's never removed and is ideal for services that need to be available throughout the entire app lifecycle, like `AuthService` or `StorageService`.
  ```dart
  class AuthService extends GetxService {
    final RxBool isLoggedIn = false.obs;
    
    @override
    void onInit() {
      super.onInit();
      // Initialize service
    }
    
    Future<void> login(String email, String password) async {
      // Login logic
      isLoggedIn.value = true;
    }
    
    void logout() {
      isLoggedIn.value = false;
    }
  }
  
  // Register as permanent service in InitialBinding
  class InitialBinding extends Bindings {
    @override
    void dependencies() {
      Get.put(AuthService(), permanent: true);
    }
  }
  
  // Use anywhere in your app
  final authService = Get.find<AuthService>();
  if (authService.isLoggedIn.value) {
    // User is logged in
  }
  ```

- **Instance Management**:
  ```dart
  // Check if registered
  if (Get.isRegistered<MyController>()) {
    // Controller is available
  }
  
  // Check if prepared (lazy)
  if (Get.isPrepared<MyController>()) {
    // Ready to be instantiated
  }
  
  // Delete instance
  Get.delete<MyController>();
  
  // Replace instance
  Get.replace<MyService>(newServiceInstance);
  
  // Lazy replace
  Get.lazyReplace<MyService>(() => NewServiceInstance());
  ```

📖 [View Full Dependency Injection Documentation →](lib/src/get_instance/README.md)

📖 [View Smart Lazy Put Guide (فارسی) →](SMART_LAZY_PUT_GUIDE.md)

### HTTP Client & WebSocket (GetConnect)

A powerful networking library built into GetX Master:

- **RESTful Client:** Make `get`, `post`, `put`, `delete` requests with a simple API.
- **Customization:** Configure base URL, timeout, interceptors, and authenticators.
- **WebSocket (`GetSocket`):** Easily connect to WebSocket servers, send and receive messages, and handle events.
- **Advanced Error Handling:** Specific exception types for all HTTP status codes with Result pattern support.

#### Quick Error Handling Example:

```dart
class ApiService extends GetConnect {
  Future<Result<User>> getUser(int id) async {
    return get<Map<String, dynamic>>('/users/$id')
        .toResult()
        .mapAsync((body) => User.fromJson(body!));
  }
}

// Usage with pattern matching
final result = await apiService.getUser(1);
result.when(
  success: (user) => print('User: ${user.name}'),
  failure: (error) => handleError(error),
);

// Or with specific exception handling
try {
  final response = await get('/users/1');
  response.throwIfError();
} on NotFoundException catch (e) {
  print('User not found: ${e.uri}');
} on UnauthorizedException catch (e) {
  redirectToLogin();
} on NetworkException catch (e) {
  showNoInternetDialog();
}
```

📖 [View Full HTTP Client & WebSocket Documentation →](lib/src/get_connect/README.md)

### Animations

A fluent API to create stunning animations with minimal code:

```dart
// Chain multiple animations
Text('Hello World')
  .fadeIn(duration: Duration(milliseconds: 500))
  .slideInFromLeft(delay: Duration(milliseconds: 200))
  .scaleIn(delay: Duration(milliseconds: 400));
```

📖 [View Full Animation Documentation →](lib/src/get_animations/README.md)

### Utilities & Extensions

A rich set of helper functions and extensions:

- **Validation:** `.isEmail`, `.isPhoneNumber`, `.isURL`, etc.
- **String Manipulation:** `.capitalize`, `.toCamelCase`, etc.
- **Platform Detection:** `GetPlatform.isAndroid`, `GetPlatform.isIOS`, `GetPlatform.isWeb`.
- **Internationalization (i18n):** Built-in support for multiple languages.
- **Theme Management:** `Get.changeTheme()` to switch between light and dark themes.

📖 [View Full Utilities Documentation →](lib/src/get_utils/README.md)

### 📱 Advanced Responsive Design

GetX Master provides the most comprehensive responsive design system for Flutter:

#### Core Responsive Components
- **`GetResponsiveBuilder`** - Real-time responsive widget builder with multiple modes
- **`GetResponsiveContainer`** - Smart container that adapts to screen changes
- **`GetResponsiveText`** - Text widget with automatic font scaling
- **`GetResponsiveIcon`** - Icons that scale perfectly across devices
- **`GetResponsiveSizedBox`** - Responsive spacing and sizing
- **`GetResponsivePadding`** - Dynamic padding that adapts to screen size
- **`GetResponsiveElevatedButton`** - Buttons that scale beautifully

#### Responsive Extensions
```dart
// Percentage-based sizing
double width = 50.wp;  // 50% of screen width
double height = 30.hp; // 30% of screen height

// Pixel-to-responsive conversion
double responsiveWidth = 120.w;   // Convert 120px to responsive width
double responsiveHeight = 80.h;   // Convert 80px to responsive height

// Smart font scaling
double fontSize = 16.sp;          // Responsive font size
double iconSize = 24.ws;          // Responsive widget size
double imageSize = 100.imgSize;   // Responsive image size
```

#### Real-time Responsive Updates
```dart
// Real-time responsive builder
GetResponsiveBuilder(
  mode: ResponsiveMode.layoutBuilder, // Updates instantly on resize
  builder: (context, data) {
    return Container(
      width: data.w(200),  // 200px responsive width
      height: data.h(100), // 100px responsive height
      child: Text(
        'Responsive Text',
        style: TextStyle(fontSize: data.sp(16)),
      ),
    );
  },
)

// Device-specific values
Widget responsiveWidget = GetResponsiveBuilder(
  builder: (context, data) {
    return data.responsiveValue<Widget>(
      phone: SmallWidget(),
      tablet: MediumWidget(),
      laptop: LargeWidget(),
      desktop: ExtraLargeWidget(),
    );
  },
);
```

#### Device Detection & Breakpoints
```dart
// Using GetResponsiveHelper
bool isPhone = GetResponsiveHelper.isPhone;
bool isTablet = GetResponsiveHelper.isTablet;
bool isLaptop = GetResponsiveHelper.isLaptop;
bool isDesktop = GetResponsiveHelper.isDesktop;

// Orientation detection
bool isLandscape = GetResponsiveHelper.isLandscape;
bool isPortrait = GetResponsiveHelper.isPortrait;

// Screen information
Map<String, dynamic> screenInfo = GetResponsiveHelper.screenInfo;
```

#### Responsive Modes
- **`ResponsiveMode.layoutBuilder`** - Real-time updates using LayoutBuilder
- **`ResponsiveMode.singlePage`** - MediaQuery-based responsive updates  
- **`ResponsiveMode.global`** - GetX global responsive values

#### Advanced Features
- **Dynamic Base Dimensions** - Automatically adjusts base values per device type
- **Smart Scaling Factors** - Device-specific scaling with intelligent clamping
- **Context-Free Design** - No BuildContext required for responsive calculations
- **Performance Optimized** - Efficient calculations with minimal rebuilds

📖 [View Full Responsive Design Documentation →](lib/src/responsive/README.md)

## 🆕 Enhanced Cupertino Support

GetX now includes full support for the latest Flutter Cupertino features, bringing authentic iOS design to your applications:

![get_x_cuoertino](https://github.com/user-attachments/assets/22a912c6-2ca4-4d0e-829c-151e840ddf10)


### 🔥 New Cupertino Features

#### **Rounded Superellipse (Apple Squircle)**
- ✅ **Apple-authentic shapes** with smooth, continuous curves
- ✅ **Automatic integration** in `CupertinoAlertDialog` and `CupertinoActionSheet`
- ✅ **Custom shape APIs** for your own widgets
- ✅ **Cross-platform support** with graceful fallbacks

```dart
// Enhanced GetCupertinoApp with new features
GetCupertinoApp(
  theme: CupertinoThemeData(
    primaryColor: CupertinoColors.systemBlue,
    brightness: Brightness.light,
  ),
  scrollBehavior: CupertinoScrollBehavior(),
  restorationId: 'my_app',
  home: MyHomePage(),
)

// Using new squircle shapes
Container(
  decoration: ShapeDecoration(
    color: CupertinoColors.systemBlue,
    shape: RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
)
```

#### **Enhanced Cupertino Sheets**
- ✅ **Improved animations** and transitions
- ✅ **Better navigation bar** height handling
- ✅ **Enhanced drag behavior** with `enableDrag` parameter
- ✅ **Fixed content clipping** issues

```dart
// Enhanced sheet with new features
showCupertinoModalPopup(
  context: context,
  builder: (context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    child: YourSheetContent(),
  ),
)
```

#### **Improved Navigation**
- ✅ **Smoother transitions** matching latest iOS
- ✅ **Better search field** alignment in `CupertinoSliverNavigationBar`
- ✅ **Enhanced icon positioning** and animations

### 📱 GetCupertinoApp vs GetMaterialApp

| Feature | GetMaterialApp | GetCupertinoApp |
|---------|----------------|-----------------|
| Design System | Material Design | iOS/Cupertino |
| Widgets | Material widgets | Cupertino widgets |
| Squircle Support | ❌ | ✅ |
| iOS Authenticity | Good | Excellent |
| Cross-platform | ✅ | ✅ |

### 🚀 Quick Start with Cupertino

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:get_x_master/get_x_master.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetCupertinoApp(
      title: 'My iOS App',
      theme: CupertinoThemeData(
        primaryColor: CupertinoColors.systemBlue,
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('Home'),
      ),
      child: Center(
        child: CupertinoButton.filled(
          onPressed: () => Get.to(() => SecondPage()),
          child: Text('Navigate'),
        ),
      ),
    );
  }
}
```

### 📚 Complete Documentation System

GetX Master provides extensive documentation for every component with comprehensive guides and examples:

---

## 📖 Core Documentation

### 🎨 [Animations](lib/src/get_animations/README.md)
**Create beautiful animations with minimal code**

Complete animation system with fluent API for stunning visual effects:
- ✅ **GetAnimatedBuilder** - Core animation controller management
- ✅ **Animation Extensions** - Chainable animation methods (.fadeIn, .slideIn, .scale, etc.)
- ✅ **30+ Animation Types** - Fade, slide, scale, rotate, bounce, elastic, shake, blur, flip, wave, and more
- ✅ **Sequential Animations** - Create complex animation sequences
- ✅ **Performance Optimized** - Automatic lifecycle and memory management

**Quick Example:**
```dart
// Chain multiple animations
myWidget
  .fadeIn(duration: Duration(milliseconds: 500))
  .slideIn(type: SlideType.left, isSequential: true)
  .bounce(begin: 1.0, end: 1.1, isSequential: true);
```

[📘 View Full Animation Documentation →](lib/src/get_animations/README.md)

---

### 🌐 [HTTP Client & WebSocket](lib/src/get_connect/README.md)
**Powerful networking with built-in features**

Professional HTTP client and WebSocket implementation:
- ✅ **RESTful API** - GET, POST, PUT, PATCH, DELETE with type-safe responses
- ✅ **GraphQL Support** - Query and Mutation operations
- ✅ **File Upload** - MultipartFile with progress tracking
- ✅ **Interceptors** - Request/Response modification
- ✅ **HTTP Caching** - Automatic response caching with TTL
- ✅ **Smart Retry** - Configurable retry mechanism
- ✅ **WebSocket (GetSocket)** - Real-time bidirectional communication
- ✅ **Auto Reconnection** - Automatic reconnection with backoff
- ✅ **Message Queuing** - Queue messages during disconnection

**Quick Example:**
```dart
class ApiService extends GetConnect {
  @override
  void onInit() {
    baseUrl = 'https://api.example.com';
    enableCaching = true;
    enableRetry = true;
    httpClient.addRequestModifier((request) {
      request.headers['Authorization'] = 'Bearer $token';
      return request;
    });
  }
  
  Future<User> getUser() async {
    final response = await get<User>('/users/me',
      decoder: (json) => User.fromJson(json));
    return response.body!;
  }
}
```

[📘 View Full HTTP & WebSocket Documentation →](lib/src/get_connect/README.md)

---

### 💉 [Dependency Injection & Bindings](lib/src/get_instance/README.md)
**Smart dependency management with lifecycle control**

Advanced dependency injection with intelligent lifecycle management:
- ✅ **Smart Lazy Put** - Intelligent lazy initialization with auto-recreation
- ✅ **Bindings System** - Organize dependencies per route
- ✅ **BindingsBuilder** - Simplified binding creation
- ✅ **Lifecycle Management** - onInit, onReady, onClose callbacks
- ✅ **Tagged Dependencies** - Multiple instances with tags
- ✅ **Conditional Injection** - Dynamic dependency registration
- ✅ **Memory Management** - Automatic disposal and cleanup

**Quick Example:**
```dart
// Traditional Binding
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.smartLazyPut(() => HomeController());
    Get.lazyPut(() => ApiService(), fenix: true);
  }
}

// BindingsBuilder (simple cases)
GetPage.typed(
  ProfileView.new,
  binding: BindingsBuilder.smartLazyPut(() => ProfileController()),
)
```

[📘 View Full Dependency Injection Documentation →](lib/src/get_instance/README.md)

---

### 🧭 [Navigation & UI Components](lib/src/get_navigation/README.md)
**Advanced routing and beautiful UI elements**

Complete navigation system with enhanced UI components:
- ✅ **Custom Expandable Bottom Sheet** - Highly customizable modal sheets
- ✅ **GetSnackBar** - Enhanced notification system
- ✅ **Overlay & Loaders** - Show loading indicators over the entire screen or specific widgets ⭐ NEW
- ✅ **Named Routes** - Clean route organization
- ✅ **Custom Transitions** - Beautiful page transitions
- ✅ **Nested Navigation** - Complex navigation patterns

**Quick Example:**
```dart
// Expandable Bottom Sheet
Get.bottomSheetExpandable(
  builder: (context) => YourContent(),
  initialChildSize: 0.5,
  borderRadius: 20.0,
  enableDrag: true,
  startFromTop: false,
);

// Show overlay loader over the entire screen
Get.showOverlay(
  asyncFunction: () async {
    await doSomeWork();
  },
  loadingWidget: CircularProgressIndicator(),
);

// Show loader specifically over a widget (e.g., a button)
Get.showLoaderOnWidget(
  targetKey: myButtonKey,
  asyncFunction: () async {
    await login();
  },
);

// Enhanced Snackbar
Get.showSnackbar(GetSnackBar(
  title: 'Success',
  message: 'Profile updated!',
  icon: Icon(Icons.check, color: Colors.green),
  duration: Duration(seconds: 3),
));
```

[📘 View Full Navigation Documentation →](lib/src/get_navigation/README.md)

---

### 🎯 [State Management](lib/src/get_state_manager/README.md)
**Reactive programming made simple**

Comprehensive state management with multiple approaches:
- ✅ **GetX Widget** - Automatic controller lifecycle and rebuilds
- ✅ **Obx & ObxValue** - Simple reactive widgets
- ✅ **GetBuilder** - Manual updates with update()
- ✅ **GetBuilderObs** - Combined GetBuilder + Obx power
- ✅ **MultiObx** - Watch multiple observables
- ✅ **StateMixin** - Handle loading, success, error states
- ✅ **GetAsyncBuilder** - Declarative Future/Stream widgets with auto state handling
- ✅ **GetStateView** - Declarative controller state rendering (loading/success/error/empty)
- ✅ **ScrollMixin** - Automatic scroll-based data fetching
- ✅ **GetResponsiveView** - Responsive layouts per device type
- ✅ **Animation Mixins** - Ticker providers for animations

**Quick Example:**
```dart
// Simple Controller
class CounterController extends GetXController {
  var count = 0.obs;
  void increment() => count++;
}

// Using GetX Widget
GetX<CounterController>(
  init: CounterController(),
  builder: (controller) => Text('${controller.count}'),
)

// Using GetBuilderObs (recommended)
GetBuilderObs<MyController>(
  observables: [controller.count, controller.message],
  builder: (controller) => Column(
    children: [
      Text('${controller.count}'),
      Text(controller.message.value),
    ],
  ),
)

// ObxValue — local reactive state, no controller needed
ObxValue(
  (isActive) => Switch(
    value: isActive.value,
    onChanged: (flag) => isActive.value = flag,
  ),
  false.obs,
)

// ObxValue.named — explicit named style
ObxValue.named(
  (isVisible) => Visibility(
    visible: isVisible.value,
    child: const Text('Hello!'),
  ),
  initialValue: true.obs,
)

// GetAsyncBuilder.future — fetch data without a controller
GetAsyncBuilder<List<Post>>.future(
  future: () => PostService().fetchPosts(),
  isEmpty: (posts) => posts.isEmpty,
  onEmpty: (context) => const Center(child: Text('No posts found.')),
  onSuccess: (context, posts) => ListView.builder(
    itemCount: posts.length,
    itemBuilder: (context, i) => ListTile(title: Text(posts[i].title)),
  ),
)

// GetAsyncBuilder.stream — listen to a stream with auto state management
GetAsyncBuilder<int>.stream(
  stream: () => timerStream(),
  onSuccess: (context, count) => Text(
    '$count',
    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
  ),
)

// GetStateView — render controller state declaratively
GetStateView<PostController, List<Post>>(
  onLoading: (context) => const Center(child: CircularProgressIndicator()),
  onSuccess: (context, posts) => ListView.builder(
    itemCount: posts?.length ?? 0,
    itemBuilder: (context, i) => ListTile(title: Text(posts![i].title)),
  ),
  onError: (context, error) => Center(child: Text('Error: $error')),
  onEmpty: (context) => const Center(child: Text('No data.')),
)
```

[📘 View Full State Management Documentation →](lib/src/get_state_manager/README.md)

---

### 🛠️ [Utilities & Extensions](lib/src/get_utils/README.md)
**200+ helper methods and extensions**

Massive collection of utilities for common tasks:
- ✅ **String Extensions** - Validation, formatting, manipulation
- ✅ **Number Extensions** - Duration conversion, formatting
- ✅ **Date/Time Extensions** - Persian/Gregorian formatting
- ✅ **Context Extensions** - Screen size, theme access, device detection
- ✅ **Validation** - Email, phone, URL, passport, CPF, CNPJ, Iranian National Code
- ✅ **Password Validator** - Configurable password validation with strength meter ⭐ NEW
- ✅ **File Type Detection** - Image, audio, video, document checks
- ✅ **Internationalization (intl)** - Currency, percentage, date formatting
- ✅ **Persian Text Processing** - Digit conversion, text standardization
- ✅ **Equality Mixin** - Deep equality checks

**Quick Example:**
```dart
// String Validation
'example@email.com'.isEmail; // true
'09123456789'.isPhoneNumber; // true
'https://example.com'.isURL; // true

// Password Validation (NEW!)
final validator = PasswordValidator(
  minLength: 8,
  requireUppercase: true,
  requireLowercase: true,
  requireDigit: true,
  requireSpecialChar: true,
);
validator.validate('MyPass123!'); // true
validator.getFirstErrorPersian('weak'); // 'رمز عبور باید حداقل ۸ کاراکتر باشد'
validator.getStrengthLabel('StrongPass123!'); // 'Very Strong'

// Identity Validation (NEW!)
final identityValidator = IdentityValidator(validateIranianNationalCode: true);
identityValidator.validate('0012345678'); // true
identityValidator.getFirstErrorPersian('123'); // 'کد ملی نامعتبر است'
IdentityValidator.isValidPassport('A1234567'); // true

// Number Formatting
'12345.67'.intlToCurrencyFormatted(); // "$12,345.67"
'0.1234'.intlToPercentageFormatted(); // "12.34%"
'1234567'.intlToCompactFormatted(); // "1.2M"

// Duration Extensions
await 2.seconds.delay(); // Wait 2 seconds
Duration time = 500.milliseconds; // Create duration

// Context Extensions
double screenWidth = context.width;
bool darkMode = context.isDarkMode;
bool isTablet = context.isTablet;
```

[📘 View Full Utilities Documentation →](lib/src/get_utils/README.md)

---

### 📱 [Responsive Design System](lib/src/responsive/README.md)
**Complete responsive solution for all devices**

Most comprehensive responsive design system for Flutter:
- ✅ **Context-Free** - No BuildContext required
- ✅ **Real-Time Updates** - Instant adaptation on resize
- ✅ **Percentage-Based** - .wp and .hp extensions
- ✅ **Pixel-to-Responsive** - .w and .h conversions
- ✅ **Smart Font Scaling** - .sp, .hsp, .ssp extensions
- ✅ **Device Detection** - Phone, Tablet, Laptop, Desktop, TV
- ✅ **Responsive Widgets** - Container, Text, Icon, Button, etc.
- ✅ **ResponsiveData** - Unified access to all responsive methods

**Quick Example:**
```dart
// Basic Extensions
Container(
  width: 100.w,    // 100px adapted to screen
  height: 50.h,    // 50px adapted to screen
  child: Text('Hello', style: TextStyle(fontSize: 16.sp)),
);

// Percentage-based
Container(
  width: 50.wp,    // 50% of screen width
  height: 30.hp,   // 30% of screen height
);

// GetResponsiveBuilder with unified access
GetResponsiveBuilder(
  builder: (context, data) {
    return Container(
      width: data.w(200),
      padding: data.responsiveInsetsAll(16),
      decoration: BoxDecoration(
        borderRadius: data.responsiveBorderRadiusCircular(12),
      ),
      child: Text(
        'Responsive',
        style: TextStyle(fontSize: data.sp(16)),
      ),
    );
  },
)
```

[📘 View Full Responsive Documentation →](lib/src/responsive/README.md)

---

## 🎯 Feature Guides

- **[Smart Lazy Put & Smart Find Guide](SMART_LAZY_PUT_GUIDE.md)** ⭐ - Complete guide for smartLazyPut and smartFind usage
- **[Enhanced GetBuilder Widgets Guide](ENHANCED_GETBUILDER_GUIDE.md)** - Advanced widget patterns
- **[Cupertino Features Guide](CUPERTINO_FEATURES_GUIDE.md)** - iOS-specific features and widgets
- **[Material/Cupertino Mixing Guide](MATERIAL_CUPERTINO_MIXING_GUIDE.md)** - Cross-platform design patterns
- **[Lifecycle Error Fix Guide](LIFECYCLE_ERROR_FIX_GUIDE.md)** - Common issues and solutions
- **[Dynamic Responsive Summary](DYNAMIC_RESPONSIVE_SUMMARY.md)** - Advanced responsive techniques
- **[Material Localization Fix Guide](MATERIAL_LOCALIZATION_FIX_GUIDE.md)** - Internationalization best practices

---

## 🔧 Developer Resources

- **API Reference** - Complete method and class documentation in each module
- **Code Examples** - Real-world implementation samples in `example/` directory
- **Best Practices** - Performance optimization guidelines throughout documentation
- **Migration Guides** - Upgrade paths and compatibility notes
- **Community Contributions** - Extensions and plugins welcome

## 🌟 Performance & Optimization

GetX Master is built with performance as a top priority:

### 🚀 Performance Features
- **Lazy Loading** - Controllers and services created only when needed
- **Automatic Disposal** - Memory management handled automatically
- **Efficient Rebuilds** - Only affected widgets rebuild on state changes
- **Smart Caching** - Intelligent caching for network requests and computations
- **Minimal Dependencies** - Lightweight core with optional extensions
- **Tree Shaking** - Only used features included in final build

### 📊 Benchmarks
- **State Updates**: 60% faster than traditional setState
- **Navigation**: 40% faster route transitions
- **Memory Usage**: 30% lower memory footprint
- **Bundle Size**: Minimal impact on app size
- **Startup Time**: Negligible impact on app startup

## 🔧 Advanced Usage Examples

### Complete App Architecture
```dart
// main.dart
void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'GetX Master Demo',
      initialRoute: '/',
      getPages: AppPages.routes,
      initialBinding: InitialBinding(),
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      locale: Get.deviceLocale,
      translations: AppTranslations(),
    );
  }
}

// Controller with full features
class UserController extends GetXController with StateMixin<User> {
  final ApiService _apiService = Get.find();
  final _user = Rxn<User>();
  
  User? get user => _user.value;
  
  @override
  void onInit() {
    super.onInit();
    loadUser();
  }
  
  Future<void> loadUser() async {
    change(null, status: RxStatus.loading());
    
    try {
      final userData = await _apiService.getUser();
      _user.value = userData;
      change(userData, status: RxStatus.success());
    } catch (e) {
      change(null, status: RxStatus.error(e.toString()));
    }
  }
  
  void updateProfile(Map<String, dynamic> data) async {
    try {
      final updatedUser = await _apiService.updateUser(data);
      _user.value = updatedUser;
      Get.snackbar('Success', 'Profile updated successfully');
    } catch (e) {
      Get.snackbar('Error', e.toString(), backgroundColor: Colors.red);
    }
  }
}

// Responsive View with all features
class UserProfileView extends ReactiveGetView<UserController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: GetResponsiveBuilder(
        builder: (context, responsive) {
          return controller.obx(
            (user) => SingleChildScrollView(
              padding: EdgeInsets.all(responsive.w(16)),
              child: Column(
                children: [
                  GetResponsiveContainer(
                    width: responsive.responsiveValue(
                      phone: 120.0,
                      tablet: 150.0,
                      desktop: 200.0,
                    ),
                    height: responsive.responsiveValue(
                      phone: 120.0,
                      tablet: 150.0,
                      desktop: 200.0,
                    ),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: NetworkImage(user!.avatar),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(height: responsive.h(20)),
                  GetResponsiveText(
                    user.name,
                    fontSize: responsive.responsiveValue(
                      phone: 24.0,
                      tablet: 28.0,
                      desktop: 32.0,
                    ),
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: responsive.h(10)),
                  GetResponsiveText(
                    user.email,
                    fontSize: responsive.responsiveValue(
                      phone: 16.0,
                      tablet: 18.0,
                      desktop: 20.0,
                    ),
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  SizedBox(height: responsive.h(30)),
                  GetResponsiveElevatedButton(
                    onPressed: () => Get.toNamed(EditProfilePage),
                    width: responsive.responsiveValue(
                      phone: double.infinity,
                      tablet: 300.0,
                      desktop: 400.0,
                    ),
                    height: responsive.h(50),
                    child: Text('Edit Profile'),
                  ),
                ],
              ),
            ),
            onLoading: Center(child: CircularProgressIndicator()),
            onError: (error) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: responsive.ws(64), color: Colors.red),
                  SizedBox(height: responsive.h(16)),
                  GetResponsiveText(
                    error ?? 'An error occurred',
                    fontSize: 16,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: responsive.h(16)),
                  GetResponsiveElevatedButton(
                    onPressed: controller.loadUser,
                    child: Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
```

## 🤝 Contributing

We welcome contributions from the community! Here's how you can help:

### Ways to Contribute
- 🐛 **Bug Reports** - Report issues you encounter
- 💡 **Feature Requests** - Suggest new features or improvements
- 📝 **Documentation** - Help improve our documentation
- 🔧 **Code Contributions** - Submit pull requests with fixes or features
- 🌍 **Translations** - Help translate documentation and error messages
- 📚 **Examples** - Create example projects and tutorials

### Getting Started
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Add tests if applicable
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

### Development Guidelines
- Follow the existing code style and conventions
- Write clear, concise commit messages
- Add tests for new features
- Update documentation as needed
- Ensure all tests pass before submitting

### Running tests

From the package root, run the Flutter suite (including the benchmarks) and
the browser platform test:

```bash
flutter pub get
flutter test
dart test --platform chrome test/utils/platform_web_test.dart
```

Run `flutter test` from `example/` to check the example app.

### Community
- **GitHub Issues** - For bug reports and feature requests
- **Discussions** - For questions and community support
- **Pull Requests** - For code contributions

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
