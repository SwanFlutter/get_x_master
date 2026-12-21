# Changelog

## 1.3.0

### ✨ New Features

* **Compile-safe typed routes**: a page can now be registered with its **widget class** as the key, so a misspelled route is a compile error instead of a runtime crash.

  ```dart
  GetMaterialApp(
    getPages: [
      GetPage.typed(HomePage.new),             // route name: /home
      GetPage.typed(ForgotPasswordPage.new),   // route name: /forgot-password
      GetPage.typed(UserProfilePage.new, path: '/users/:id'), // explicit path
    ],
  );

  Get.toNamed(ForgotPasswordPage, arguments: controller.selectedRole.value);
  ```

  * `GetPage.typed` derives the route name from the class name (`ForgotPasswordPage` → `/forgot-password`, `HTTPErrorScreen` → `/http-error`, dropping the `Page` / `Screen` / `View` / `Widget` suffix). Pass `path:` when you need an exact URL, for example for deep links.
  * The page builder is still lazy — the route table (`binding`, `bindings`, `middlewares`, `transition`, `customTransition`, `children`, path parameters, `unknownRoute`) is used exactly as before.
  * `parameters:` now also fills the `:param` placeholders of the route path, so `Get.toNamed(UserProfilePage, parameters: {'id': '42'})` navigates to `/users/42`. Anything left over is still appended as a query string.
  * A class can only own one route: registering the same class twice with two different paths throws `GetRouteConflictException` instead of silently letting the first registration win.

* **The named navigation methods accept a widget class.** The method names did not change — `toNamed`, `offNamed`, `offNamedUntil`, `offAndToNamed` and `offAllNamed` — only the first argument widened from `String` to `Object`, so a class or a route name are both accepted.

* **Readable errors instead of `Null check operator used on a null value`.** When a route (by name or by class) cannot be resolved and no `unknownRoute` is configured, `GetRouteNotFoundException` is thrown. It reports what was requested, lists every registered route and suggests the closest match:

  ```
  [GetX] Route not found: /forgot-passwrod
  Registered routes (2):
    - /forgot-password
    - /home
  Did you mean: /forgot-password
  Add a GetPage for it, or pass unknownRoute: to GetMaterialApp.
  ```

* **Runnable example**: `example/lib/typed_routes_example.dart` (`flutter run -t lib/typed_routes_example.dart`).

### 🔁 Migration

Nothing breaks: the string form keeps working. It only logs a deprecation notice in debug builds, once per route.

| Before (deprecated) | After (recommended) |
| --- | --- |
| `GetPage(name: '/forgot-password', page: () => const ForgotPasswordPage())` | `GetPage.typed(ForgotPasswordPage.new)` |
| `Get.toNamed('/forgot-password', arguments: role)` | `Get.toNamed(ForgotPasswordPage, arguments: role)` |
| `Get.offNamed('/home')` | `Get.offNamed(HomePage)` |
| `Get.offAllNamed('/home')` | `Get.offAllNamed(HomePage)` |
| `Get.offNamedUntil('/login', predicate)` | `Get.offNamedUntil(LoginPage, predicate)` |
| `Get.offAndToNamed('/profile')` | `Get.offAndToNamed(ProfilePage)` |

Keep a string only where it is genuinely dynamic: deep links, `initialRoute`, and routes computed at runtime.

**Why this is better**

* A typo in `'/forgot-passwrod'` compiles fine and only fails at runtime, on a real device, with a useless message. A typo in `ForgotPasswordPage` does not compile.
* Renaming a page class used to leave every `Get.toNamed('/old-name')` call broken and silent. Now the analyzer lists every call site.
* "Find usages", "rename refactor" and autocomplete work on routes, because they are real symbols.
* The route table is still the single source of truth, so middlewares, bindings, transitions and path parameters are untouched.

### 🐛 Bug Fixes

* **Unknown routes no longer crash with a null-check error** (`route_middleware.dart`). `PageRedirect` threw `Null check operator used on a null value` when a route was not found and no `unknownRoute` was set; it now throws `GetRouteNotFoundException` with the full report above.
* **Middleware redirect loops are stopped** (`route_middleware.dart`). `while (needRecheck()) {}` spun forever when a middleware redirected to a route that redirected back. Redirects are now capped at 10 and then throw a `StateError` naming the starting route.
* **Routes pushed without a name no longer crash** (`route_middleware.dart`). `settings!.name!` threw when a route had no name; such a route is now treated as unknown.
* **Path parameter parsing no longer crashes** (`parse_route.dart`). `_parseParams` was called with the full requested path instead of the path that actually matched, so a request longer than the matched branch (`/city/rome/extra` against `/city/:name`) produced a null match and crashed on `paramsMatch![i + 1]!`. Parameters are now parsed from the matched path, and an optional parameter without a value is skipped instead of crashing.
* **`RouteDecoder.replaceParameters` actually replaces the parameters** (`parse_route.dart`). It ignored its argument and re-applied the current values, making it a no-op. Its signature is now `replaceParameters(Map<String, String>? parameters)`.
* **Duplicated route names are no longer silent** (`parse_route.dart`). `firstWhereOrNull` made the second registration unreachable with no warning; a duplicated name now logs a warning naming the rejected page.
* **Page arguments are no longer frozen at registration time** (`get_route.dart`). `GetPage` passed `Get.arguments` to `super`, capturing whatever arguments happened to be current while the page object was built, once, at app start. It now passes its own `arguments`.

### 🧪 Tests

* `test/navigation/typed_routes_test.dart` covers the name derivation, typed navigation, path placeholder filling, the deprecated string form, the conflict and not-found errors, and every bug fix listed above.

## 1.2.0

### ✨ New Features

* **Animated theme switching in `GetMaterialApp`**: the new `themeTransition` property animates every theme change, for both `Get.changeThemeMode(...)` and `Get.changeTheme(...)`. The frame that is still on screen (the previous theme) is captured and animated away above the new theme, so routes, controllers and running animations are untouched and the overlay never blocks touches. Available in both `GetMaterialApp` and `GetMaterialApp.router`.
  * `ThemeTransition` values: `none` (default), `fade`, `circularReveal`, `slideLeft`, `slideRight`, `slideUp`, `slideDown`, `scale`, `blur`, `wipe`.
  * `ThemeTransitionOrigin` values: `center` (default), `topLeft`, `topRight`, `bottomLeft`, `bottomRight`, each exposing its `Alignment` through `.alignment`.
  * Optional tuning: `themeTransitionDuration` (default `600 ms`), `themeTransitionCurve` (default `Curves.easeInOutCubic`) and `themeTransitionOrigin` (default `ThemeTransitionOrigin.center`).
  * The default is `ThemeTransition.none`, so the behaviour of existing apps is unchanged: nothing is wrapped around the app unless a transition is configured.
* **Runnable example**: `example/lib/theme_transition_example.dart` lets you pick the animation, origin, duration and seed color, and toggle the theme (`flutter run -t lib/theme_transition_example.dart`).

## 1.1.0

### 🐛 Bug Fixes

* **`smartLazyPut` keeps its factory by default again**: `smartLazyPut` passed `fenix: null` to `lazyPut`, which resolves to `false` with the default `SmartManagement.full`. A controller registered that way was fully removed when its route was disposed (for example by `Get.offAll()`), so the next `smartFind` / `Get.find` threw `"X" is not registered`. The `fenix` default is back to `true`, matching the `0.0.x` behaviour; pass `fenix: false` explicitly to drop the factory together with its route. Covered by a regression test in `test/instance/smart_lazy_put_test.dart`.

### ✨ New Features

* **New `SmartScope` for `smartLazyPut`**: the default `SmartScope.auto` gives app scope (permanent) when the registration happens before any route exists — in `main()` or in the `initialBinding` — and route scope inside a `GetPage` binding. `SmartScope.app` / `SmartScope.route` override it, and explicit `permanent: true` / `autoRemove: false` always force app scope. This keeps startup controllers such as a theme or session controller alive across navigation, while page controllers are still released with their route and rebuilt on demand.
* **Runnable example**: `example/smart_scope/` is a standalone Windows-ready app that demonstrates every scope and ships an end-to-end test suite.

## 1.0.0

First stable release of the `1.0.0` line. It promotes `1.0.0-beta.3` to stable with no code changes from that prerelease.

- Requires Flutter 3.50 or newer and Dart 3.14 or newer, and builds on the standalone `material_ui` (`^1.12.0`) and `cupertino_ui` (`^1.1.7`) packages.
- `get_x_master` re-exports `material_ui`, so apps need a single import. Mixing the legacy `flutter/material` library is unsupported and causes 'No MaterialLocalizations found'.
- `GetMaterialApp` and `GetMaterialApp.router` load the standalone localization delegates for supported locales, including Persian, and give app-provided delegates priority. `GetCupertinoApp` and `GetCupertinoApp.router` use the default localization delegate from `cupertino_ui`.
- `GetConnect` works on Web and WebAssembly, browser timeouts and canceled requests are handled, and text and binary WebSocket messages are correct in the browser.
- Cupertino edge swipes follow the drag on routes that allow popping, snackbars clean up after swiping or closing, and iOS platform detection works in the browser.

Upgrade with `get_x_master: ^1.0.0`. Projects on an older Flutter SDK, or still using Flutter's built-in Material or Cupertino libraries, should stay on `get_x_master: '>=0.0.36 <1.0.0'`.

## 1.0.0-beta.3

- Aligned with Flutter 3.50: package is now fully material_ui-based; get_x_master re-exports material_ui so apps need a single import. Mixing the legacy flutter/material library is unsupported and causes 'No MaterialLocalizations found'.
- Raised the minimum Flutter version to 3.50. Updated `material_ui` to `^1.12.0` and kept `cupertino_ui` at `^1.1.7`.
- `GetMaterialApp` and `GetMaterialApp.router` load the standalone localization delegates for supported locales, including Persian, and give app-provided delegates priority. The public API is unchanged.
- `GetCupertinoApp` and `GetCupertinoApp.router` use the default localization delegate from `cupertino_ui`.
- Updated the quick start and added troubleshooting instructions for legacy Material imports and missing localization delegates.

## 1.0.0-beta.2

- Restored Web and WebAssembly compatibility in GetConnect by isolating native network exceptions and parsing `Retry-After` without `dart:io`.
- Fixed browser requests that timed out or were canceled, and corrected text and binary WebSocket messages in the browser.
- Fixed Cupertino edge swipes on routes that allow popping. The transition now follows the drag and respects routes that disable back navigation.
- Fixed snackbar cleanup after swiping or closing, and complete pending snackbar futures when the queue is canceled.
- Updated Cupertino and compact formatting tests to check the settled route and the output from `intl`. Fixed a layout overflow in the responsive demo.
- Fixed iOS platform detection in the browser and moved the web platform check to the Dart browser test runner.
- Resolved all 14 static analysis findings reported for `1.0.0-beta.1`. Simplified field initialization in the HTTP wrappers, lifecycle callbacks, and dialog routes while preserving constructor arguments and defaults.
- Simplified how navigation collects optional observers and route bindings, and removed a redundant state manager import.
- Updated the README with the new prerelease version and its Dart SDK requirement.

## 1.0.0-beta.1

### ⚠️ BREAKING: standalone `material_ui` and `cupertino_ui`

Flutter 3.47 ships Material and Cupertino as standalone packages (`material_ui` and `cupertino_ui`, both 1.0+). The in-SDK libraries are scheduled for deprecation. Types from `package:flutter/material.dart` and `package:material_ui` are **different types** and cannot be passed to each other, and `MaterialUiCompatibilityBridge` cannot fix mismatches in a package's public API. Because `get_x_master` exposes Material/Cupertino types (`GetMaterialApp.theme`, `GetCupertinoApp.theme`, `Get.changeTheme`, `Get.theme`, `context.theme`, bottom sheet `theme`, `scaffoldKey` / `messengerKey`, ...), this package now imports them from the standalone packages. No public API names were changed.

**What changed**
- All `package:flutter/material.dart` imports are now `package:material_ui/material_ui.dart`.
- All `package:flutter/cupertino.dart` imports are now `package:cupertino_ui/cupertino_ui.dart`.
- New dependencies: `material_ui: ^1.0.0`, `cupertino_ui: ^1.0.0`.
- Minimum SDKs raised to Dart `>=3.12.0` and Flutter `>=3.47.0` (required by `material_ui` / `cupertino_ui`). Projects on an older Flutter automatically resolve to the legacy `0.0.x` line.
- Example app, tests and documentation updated to the new imports.

**How to migrate your app**
1. `flutter pub add material_ui cupertino_ui`
2. `dart fix --apply --code=migrate_design_widgets` then `dart fix --apply`
3. If you set localization delegates by hand, use `GlobalMaterialLocalizations.delegates` from `material_ui` instead of the `flutter_localizations` delegates.
4. Stay on the previous line if you cannot migrate yet: `get_x_master: '>=0.0.36 <1.0.0'`.

This is a prerelease. Opt in with `get_x_master: ^1.0.0-beta.1`.

---

## 0.0.36

### 🐛 Bug Fixes

* **Fixed lint warning in `GetConnect` HTTP client**:
  - Added `await` to the recursive `_performRequest<T>()` call inside the `try` block in `lib/src/get_connect/http/src/http.dart` (line 256).
  - Resolves: `WARNING: Returning a 'Future' without 'await' inside a try block.`
  - Without `await`, any exception thrown inside the recursive call would escape the surrounding `try/catch`, potentially causing unhandled errors. Adding `await` ensures exceptions are properly caught by the `on Exception catch` handler.

---

## 0.0.35

* Fix pub point


## 0.0.34

### ✨ New Features

* **`ObxValue.named` constructor**:
  - Added a named constructor `ObxValue.named(builder, {required initialValue})` for explicit, readable call sites.
  - The original positional constructor `ObxValue(builder, value)` is fully preserved — no breaking change.
  - Example:
    ```dart
    // classic positional style (unchanged)
    ObxValue(
      (isActive) => Switch(
        value: isActive.value,
        onChanged: (flag) => isActive.value = flag,
      ),
      false.obs,
    )

    // new named style
    ObxValue.named(
      (isVisible) => Visibility(
        visible: isVisible.value,
        child: const Text('Hello!'),
      ),
      initialValue: true.obs,
    )
    ```

* **`ObxValue.initialValue` property**:
  - Renamed internal `data` field to `initialValue` for clarity.
  - IDE tooltips and autocomplete now show a meaningful property name instead of the generic `data`.

* **Declarative Async State Management**:
  - Added `GetAsyncBuilder`: A unified widget for `Future` and `Stream` handling with automatic state management (loading, error, success, empty).
  - Added `GetStateView`: A clean, declarative wrapper for controllers using `StateMixin`.
  - Added `StateMixin.futurize()`: Automates the process of executing a Future and updating the controller's `RxStatus`.
  - Added professional default error views with built-in retry logic for async operations.

### 📚 Documentation

* **`ObxValue`** — Completely rewritten doc comment with four real-world examples:
  - Toggle (`bool`) with `Switch`
  - Counter (`int`) with increment/decrement buttons
  - Visibility flag with `Visibility` widget
  - Selected tab index with `BottomNavigationBar`

* **`DisposableInterface`** — Added rich doc comments with examples to `onInit`, `onReady`, and `onClose` lifecycle methods so IDE autocomplete generates complete override stubs.

* **`GetXController` / `GetxController`** — Added full lifecycle example in the typedef doc comment covering `onInit`, `onReady`, and `onClose`.

---

## 0.0.33

### 🐛 Bug Fixes — ConditionalNavigation Transition Animation

* **Fixed broken transition animations with `ConditionalNavigation`**:
  - Affected methods: `Get.to()`, `Get.off()`, `Get.offAll()`
  - **Root cause**: When `ConditionalNavigation` (or `ConditionalNavigationOff` / `ConditionalNavigationOffAll`) was used, `page` was set to the closure returned by `evaluate()`. Deriving `routeName` from `page.runtimeType` on that closure produced a garbage string like `"Closure: () => LoginPage"` instead of `"LoginPage"`. This caused the `preventDuplicates` guard to silently cancel navigation — and therefore prevented any transition animation from playing.
  - **Fix**: After `evaluate()`, the page builder is called once to obtain the widget instance, `routeName` is derived from the widget's `runtimeType`, and the widget is re-wrapped into a proper `GetPageBuilder`. This ensures the correct route name, correct `preventDuplicates` behaviour, and fully working transition animations for all `Transition.*` values.

* **Files changed**:
  - `lib/src/get_navigation/src/extension_navigation.dart`

### 🧪 Example

* Added `example/lib/test_conditional_navigation.dart` — interactive test screen covering:
  - `Get.to()` with `rightToLeft`, `fade`, `zoom` transitions
  - `Get.off()` with `ConditionalNavigationOff`
  - `Get.offAll()` with `ConditionalNavigationOffAll`
  - `preventDuplicates` sanity check
  - Toggle switches to flip `isLoggedIn` / `hasPremium` at runtime

---

## 0.0.32

 * Fix Bug Get.showLoaderOnWidget()

## 0.0.31

### ✨ New Features

* **Widget-Specific Loader**:
  - Added `Get.showLoaderOnWidget()` method.
  - Allows showing a loading indicator directly over a specific widget (e.g., a button) using its `GlobalKey`.
  - Supports custom `loadingWidget`, `opacityColor`, `opacity`, and `borderRadius`.
  - Useful for localized loading states without blocking the entire UI with an overlay.

### 📚 Documentation

* **Enhanced API Documentation**:
  - Added comprehensive code examples for ALL major navigation and overlay methods in `ExtensionNavigation`.
  - Examples added for: `bottomSheet`, `dialog`, `snackbar`, `toNamed`, `offNamed`, `showOverlay`, `showLoaderOnWidget`, and many more.
  - Improved Javadoc-style comments for better IDE integration and developer experience.

---

## 0.0.30

### ✨ New Features

* **Identity Validation System**:
  - Added `IdentityValidator` class for validating national identity documents.
  - **Iranian National Code**: Complete validation algorithm for Iranian National Codes.
  - **International Passport**: Validation support for international passport numbers.
  - **Country-Specific Validation**: Support for country-specific passport formats (ISO 3166-1 alpha-2).
  - **Multi-language Support**: Error messages available in English and Persian.

* **Responsive Design Enhancements**:
  - Added `.r` extension for responsive radius calculations.
  - Ensures circular elements (like Avatars) remain proportional based on the smallest screen dimension.
  - Prevents deformation on devices with extreme aspect ratios.

### 📚 Documentation

* Updated `README.md` with new validation features.
* Added documentation for `IdentityValidator` usage.
* Added documentation for `.r` extension.

---

## 0.0.29

### ✨ New Features - Enhanced Conditional Navigation

* **Advanced ConditionalNavigation**: Added support for different destination pages in `off()` and `offAll()` methods.
  - New optional parameters: `truePageOff`, `falsePageOff` for `off()` method
  - New optional parameters: `truePageOffAll`, `falsePageOffAll` for `offAll()` method
  - Falls back to default `truePage`/`falsePage` when optional parameters are `null`
  - Allows different navigation flows for different navigation methods

* **New Evaluation Methods**:
  - `evaluateOff()`: Evaluates condition specifically for `off()` navigation
  - `evaluateOffAll()`: Evaluates condition specifically for `offAll()` navigation

### 📚 Documentation

* Updated `README.md` with comprehensive ConditionalNavigation examples
* Added detailed usage examples for `off()` and `offAll()` with different pages
* Included use cases and best practices for conditional navigation


---


## 0.0.28

### 🐛 Bug Fixes - Flutter 3.35.0+ Compatibility

* **Fixed Deprecated TickerMode Usage**: Updated `TickerMode.of(context)` to `TickerMode.valuesOf(context).enabled` for Flutter 3.35.0+ compatibility.
  - Updated `GetSingleTickerProviderStateMixin.didChangeDependencies()`
  - Updated `GetTickerProviderStateMixin.didChangeDependencies()`

* **Fixed Async Result Type Errors**: Added `await` keywords in `flatMapAsync()` and `recoverAsync()` methods to properly handle Future return types.

* **Fixed Duplicate Parameter Names**: Replaced duplicate underscore parameters in `badCertificateCallback` with named parameters `(cert, host, port)`.

* **Fixed Missing Type Annotation**: Added explicit `dynamic` type annotation to `_updateTree` parameter in `ObxState` class.



---



## 0.0.27

### 🐛 Bug Fixes - Responsive System

* Fix bug responsive system.

---

## 0.0.26

### 🐛 Bug Fixes - Responsive System

* **Fixed Oversized UI Elements on Desktop/Laptop**: Resolved issue where all UI elements (text, icons, images) appeared too large on desktop and laptop screens.
* **Responsive Scaling Improvements**:
  - Reduced aggressive device-specific scaling factors from 1.15-2.2x to 1.0x for all device types
  - Fixed `sp()`, `ws()`, `imgSize()` methods in `ResponsiveData` class
  - Updated clamp ranges from 0.8-3.0 to conservative 0.8-1.2 across all methods
  - Fixed `_getDynamicBaseWidth()` and `_getDynamicBaseHeight()` to use proper fixed base dimensions instead of percentage-based calculations
  - Updated `ResponsiveSize` extension methods (`sp`, `hsp`, `ssp`, `ws`, `imgSize`) with proper scaling
  - Fixed `GetResponsiveHelper` class scaling factors and clamp ranges
  - Improved `_getClampRange()` function with consistent conservative ranges

* **Files Modified**:
  - `lib/src/responsive/responsive_builder.dart`
  - `lib/src/responsive/size_percent_extension.dart`

### 📝 Notes

* The responsive system now scales proportionally based on screen size without additional aggressive multipliers
* UI elements will maintain consistent sizing across phone, tablet, laptop, and desktop devices
* Breaking change: If you relied on the previous aggressive scaling behavior, you may need to adjust your design values

---

## 0.0.25

### ✨ New Features - Advanced Error Handling System

* **GetHttpException Enhanced**: Base exception class now includes:
  - `statusCode`, `responseBody`, `headers`, `stackTrace`, `timestamp`
  - `isClientError`, `isServerError`, `isNetworkError` getters
  - `toDetailedString()` for comprehensive error reports
  - `toMap()` for logging and serialization

* **15+ Specific Exception Types**:
  - `BadRequestException` (400)
  - `UnauthorizedException` (401)
  - `ForbiddenException` (403)
  - `NotFoundException` (404)
  - `MethodNotAllowedException` (405)
  - `RequestTimeoutException` (408)
  - `ConflictException` (409)
  - `UnprocessableEntityException` (422)
  - `TooManyRequestsException` (429)
  - `InternalServerException` (500)
  - `BadGatewayException` (502)
  - `ServiceUnavailableException` (503)
  - `GatewayTimeoutException` (504)
  - `NetworkException` with `NetworkErrorType` enum
  - `TimeoutException` with duration info
  - `RequestCancelledException`

* **Result Pattern** (Functional Error Handling):
  - `Result<T>` sealed class with `Success` and `Failure`
  - Pattern matching with `when()` and `whenOrNull()`
  - Value extraction: `getOrElse()`, `getOrThrow()`, `valueOrNull`
  - Transformations: `map()`, `flatMap()`, `mapError()`
  - Recovery: `recover()`, `recoverWith()`
  - Side effects: `onSuccess()`, `onFailure()`
  - Future extensions: `mapAsync()`, `flatMapAsync()`, `recoverAsync()`

* **ExceptionHandler Utility**:
  - `fromResponse()` - Convert Response to appropriate exception
  - `fromException()` - Convert any exception to GetHttpException
  - `guard()` - Wrap async operations in Result
  - `withRetry()` - Retry with exponential backoff

* **Response Extensions**:
  - `response.toResult()` - Convert Response to Result
  - `response.throwIfError()` - Throw if response has error
  - `Future<Response>.toResult()` - Async conversion

* **GraphQL Error Improvements**:
  - `GraphQLErrorLocation` class for error locations
  - `path` and `extensions` support in `GraphQLError`
  - `fromJson()` factory constructor

### 📚 Documentation

* Updated `lib/src/get_connect/README.md` with comprehensive error handling guide
* Added error handling section to main `README.md`
* Created `example/lib/test_error_handling.dart` with complete examples
* Updated `example/lib/main.dart` with demo navigation

---

## 0.0.24

### 🔄 Breaking Changes

* **Enum Naming Convention**: Changed enum values to lowercase for consistency with Dart conventions:
  - `SnackbarStatus`: `OPEN` → `open`, `CLOSED` → `closed`, `OPENING` → `opening`, `CLOSING` → `closing`
  - `SnackStyle`: `FLOATING` → `floating`, `GROUNDED` → `grounded`
  - `SnackPosition`: Already lowercase (`top`, `bottom`)

* **Class Renamed**: `CustomExpandableBottomSheetRoute` → `BottomSheetExpandableRoute`
* **Method Renamed**: `Get.customExpandableBottomSheet()` → `Get.bottomSheetExpandable()`

### ✨ New Features

* **PasswordValidator Improvements**:
  - Renamed `specialChars` → `specialCharacters`
  - Renamed `requireSpecialChar` → `requireSpecialCharacter`
  - Changed `specialCharacters` type from `String` to `List<String>` for easier customization

* **BottomSheetExpandableRoute**: Added `BottomSheetExpandableRoute` export to main package

### 🐛 Bug Fixes

* Fix bug PasswordValidator
* Fix close button in `BottomSheetExpandableRoute` now uses custom `closeIcon` parameter
* Added `canPop()` check before closing bottom sheet to prevent errors

---

## 0.0.23

### 🐛 Bug Fixes

* **Snackbar Overlay Fix**: Fixed "No Overlay widget found" error when using `Get.snackbar()` or `Get.showSnackbar()`.
* **Smart Dependency Injection Fix**: Fixed `smartLazyPut` and `smartFind` not working correctly with `Bindings`.

### 📚 Documentation

* Added comprehensive `SMART_LAZY_PUT_GUIDE.md` with Persian documentation.
* Updated `README.md` with detailed usage examples for `smartLazyPut` and `smartFind`.

---

## 0.0.22

* Add `PasswordValidator` Utils.

---

## 0.0.21

* Add `ConditionalNavigation` support to `off()` and `offAll()` methods.
* Update documentation for Conditional Navigation.
* Add example for Conditional Navigation.

---

## 0.0.20

* Fix initialize dependency injection
* Edit document.
* Edit `GetResponsiveBuilder` add new feature.
* Update Last SDK.
* Fix pub point.

---

## 0.0.19

* Fix initialize dependency injection

---

## 0.0.18

* Fix ConditionalNavigation navigation issue.

---

## 0.0.17

* **BREAKING CHANGE**: Renamed `ResponsiveBuilder` to `GetResponsiveBuilder` for consistency with GetX naming conventions.

---

## 0.0.16

* Updated all responsive components and extensions to use new `GetResponsiveBuilder` class.
* Enhanced responsive system documentation with updated class names.
* Improved integration with GetX framework naming standards.
* Fixed all references in examples, documentation, and implementation files.
* Fix document extension size.
* Fix Animate extension size.
* Fix responsive name `ResponsiveBuilder` detect orientation.

---

## 0.0.15

* Add `ReactiveGetView` - Smart reactive widget for automatic UI updates.
* Enhanced `GetView` with intelligent state management capabilities.
* Automatic reactive updates without manual `Obx()` wrapping.
* Improved performance through intelligent rebuilding.
* Better code readability and maintainability.
* Full compatibility with existing GetX controller patterns.
* Updated comprehensive documentation with examples.

---

## 0.0.14

* Fix document extension size.

---

## 0.0.13

* Fix bug null context.

---

## 0.0.12

* Fix bug.

---

## 0.0.11

* Fix bug.

---

## 0.0.10

* Fix bug.

---

## 0.0.9

* Update README.
* Update responsive.

---

## 0.0.8

* Add New feature for Responsive.
* Add New feature for Utils.
* Add New feature for State management.

---

## 0.0.7

* Add New feature for route.
* Add New feature for Cupertino.
* Add New feature for Animation.
* Add New feature for Dependency injection.
* Add New feature for Utils.
* Add New feature for State management.
* Fix Bug GetBuilder.

---

## 0.0.6

* Add New feature for route.

---

## 0.0.5

* Fix bug.
* Add new extensions.

---

## 0.0.4

* Edit Document.
* Fix error handling smartFind.

---

## 0.0.3

* Edit Document.

---

## 0.0.2

* Fix pub point.

---

## 0.0.1

* Update Last Version SDK.
* Add Documentation Package.
* Add New Feature.
* Add Fix AND New Feature Animation Extensions.
* Add New Feature Dependency injection.
* Extra codes cleaned up.

---
