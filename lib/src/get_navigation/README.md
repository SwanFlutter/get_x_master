

# GetX Master Navigation

Module guide for routing, middlewares and the UI overlays of `get_x_master`.

## Module contents

1. [Typed routes (compile-safe)](#typed-routes-compile-safe) ⭐ **NEW in `1.3.0`**
2. [BottomSheetExpandableRoute and bottomSheetExpandable](#documentation-for-bottomsheetexpandableroute-and-bottomsheetexpandable)
3. [GetSnackBar](#getsnackbar)
4. [Conditional Navigation](#conditional-navigation-support---complete-guide)

---

## Typed routes (compile-safe)

⭐ **NEW in `1.3.0`**

A route used to be a `String`, so `Get.toNamed('/forgot-passwrod')` compiled fine and
only failed at runtime — with `Null check operator used on a null value` and no hint
about which route was missing. A page can now be registered with its **widget class**
as the key, and navigation uses that class.

### Register a page

```dart
GetMaterialApp(
  getPages: [
    GetPage.typed(HomePage.new),            // route name: /home
    GetPage.typed(ForgotPasswordPage.new),  // route name: /forgot-password
    GetPage.typed(UserProfilePage.new, path: '/users/:id'), // explicit path
  ],
);
```

- The route name is derived from the class name: the `Page` / `Screen` / `View` /
  `Widget` suffix is dropped and PascalCase becomes kebab-case
  (`ForgotPasswordPage` → `/forgot-password`, `HTTPErrorScreen` → `/http-error`).
- Pass `path:` when the URL must be exact, for example for deep links.
- The builder stays lazy and every other `GetPage` option keeps working: `binding`,
  `bindings`, `middlewares`, `transition`, `customTransition`, `children`,
  `parameters`, `unknownRoute`, `preventDuplicates`.
- A class can own only one route. Registering it twice with two different paths throws
  `GetRouteConflictException` instead of silently letting the first one win.

### Navigate

The method names did not change; only the first argument widened from `String` to
`Object`, so a class or a route name are both accepted.

```dart
Get.toNamed(ForgotPasswordPage, arguments: controller.selectedRole.value);
Get.offNamed(HomePage);
Get.offAllNamed(HomePage);
Get.offNamedUntil(LoginPage, ModalRoute.withName('/home'));
Get.offAndToNamed(ProfilePage);

// Path placeholders are filled from `parameters`:
Get.toNamed(UserProfilePage, parameters: {'id': '42'}); // -> /users/42
```

| Method | Effect |
|---|---|
| `Get.toNamed(Page)` | push |
| `Get.offNamed(Page)` | replace the current route |
| `Get.offAllNamed(Page)` | replace the whole stack |
| `Get.offNamedUntil(Page, predicate)` | replace until the predicate matches |
| `Get.offAndToNamed(Page)` | pop, then push |

### Errors

An unregistered class throws `GetRouteNotFoundException` that lists every registered
page and suggests the closest match:

```
[GetX] Route not found: ForgotPasswrodPage
Registered routes (2):
  - ForgotPasswordPage
  - HomePage
Did you mean: ForgotPasswordPage
Register it with GetPage.typed(ForgotPasswrodPage.new) inside GetMaterialApp(getPages: [...]).
```

A misspelled class name and a renamed class are **compile errors**, not runtime
surprises.

### Migration

Nothing breaks: the string form keeps working and only logs a debug-only deprecation
notice, once per route.

| Before (deprecated) | After (recommended) |
| --- | --- |
| `GetPage(name: '/forgot-password', page: () => const ForgotPasswordPage())` | `GetPage.typed(ForgotPasswordPage.new)` |
| `Get.toNamed('/forgot-password', arguments: role)` | `Get.toNamed(ForgotPasswordPage, arguments: role)` |
| `Get.offNamed('/home')` | `Get.offNamed(HomePage)` |
| `Get.offAllNamed('/home')` | `Get.offAllNamed(HomePage)` |
| `Get.offNamedUntil('/login', predicate)` | `Get.offNamedUntil(LoginPage, predicate)` |
| `Get.offAndToNamed('/profile')` | `Get.offAndToNamed(ProfilePage)` |

Keep a string only where it is genuinely dynamic: deep links, `initialRoute`, and routes
computed at runtime.

Runnable demo: `flutter run -t lib/typed_routes_example.dart` inside `example/`.

---

### Documentation for `BottomSheetExpandableRoute` and `bottomSheetExpandable`

This document provides an overview of the `BottomSheetExpandableRoute` class and the `bottomSheetExpandable` function, which are used to create and display a highly customizable expandable bottom sheet in a Flutter application.

---

## Table of Contents
1. [Introduction](#introduction)
2. [BottomSheetExpandableRoute](#bottomsheetexpandableroute)
   - [Constructor](#constructor)
   - [Properties](#properties)
   - [Methods](#methods)
3. [bottomSheetExpandable](#bottomsheetexpandable)
   - [Parameters](#parameters)
   - [Usage](#usage)
4. [Example](#example)

---

## Introduction


<img src="https://github.com/user-attachments/assets/f8232e77-47f5-4b66-a582-a411c408f1dc" width="300"/> <img src="https://github.com/user-attachments/assets/22849080-4090-439e-aca0-e9a34d8c520d" width="300"/>


---

## BottomSheetExpandableRoute

### Constructor

```dart
BottomSheetExpandableRoute({
  required this.builder,
  this.theme,
  this.barrierLabel,
  this.backgroundColor,
  this.isPersistent = false,
  this.elevation,
  this.shape,
  this.clipBehavior,
  this.modalBarrierColor,
  this.isDismissible = true,
  this.enableDrag = true,
  this.isScrollControlled = true,
  this.scaffoldKey,
  this.messengerKey,
  super.settings,
  this.enterBottomSheetDuration = const Duration(milliseconds: 250),
  this.exitBottomSheetDuration = const Duration(milliseconds: 200),
  this.curve,
  this.initialChildSize = 0.5,
  this.minChildSize = 0.03,
  this.maxChildSize = 1.0,
  this.borderRadius = 15.0,
  this.startFromTop = false,
  this.snap = false,
  this.isShowCloseBottom = true,
  this.closeIcon = Icons.close,
  this.indicatorColor = const Color.fromRGBO(224, 224, 224, 1),
});
```

### Properties

- **`builder`**: A builder function that returns the widget tree representing the content of the bottom sheet.
- **`scaffoldKey`**: A key to access the `ScaffoldState` of the internal `Scaffold` used to display the bottom sheet.
- **`messengerKey`**: A key to access the `ScaffoldMessengerState`.
- **`initialChildSize`**: The initial size of the bottom sheet, expressed as a fraction of the screen height.
- **`minChildSize`**: The minimum size of the bottom sheet, expressed as a fraction of the screen height.
- **`maxChildSize`**: The maximum size of the bottom sheet, expressed as a fraction of the screen height.
- **`borderRadius`**: The radius of the top corners of the bottom sheet.
- **`startFromTop`**: Whether the bottom sheet should open from the top of the screen instead of the bottom.
- **`snap`**: Whether the bottom sheet should snap to `initialChildSize`, `minChildSize`, or `maxChildSize`.
- **`theme`**: The theme to apply to the bottom sheet.
- **`backgroundColor`**: The background color of the bottom sheet.
- **`elevation`**: The elevation of the bottom sheet.
- **`shape`**: The shape of the bottom sheet.
- **`clipBehavior`**: The clipping behavior of the bottom sheet.
- **`modalBarrierColor`**: The color of the modal barrier that darkens the background behind the bottom sheet.
- **`isPersistent`**: Whether the bottom sheet should be persistent.
- **`isScrollControlled`**: Whether the bottom sheet's height is determined by its content.
- **`isDismissible`**: Whether the bottom sheet can be dismissed by tapping on the modal barrier.
- **`enableDrag`**: Whether the bottom sheet can be dragged by the user.
- **`enterBottomSheetDuration`**: The duration of the animation that slides the bottom sheet into view.
- **`exitBottomSheetDuration`**: The duration of the animation that slides the bottom sheet out of view.
- **`curve`**: The curve to use for the animation that slides the bottom sheet into and out of view.
- **`isShowCloseBottom`**: Whether to show the close button at the bottom.
- **`closeIcon`**: The icon to use for the close button.
- **`indicatorColor`**: The color of the indicator.

### Methods

- **`createAnimation()`**: Creates the animation for the bottom sheet's entrance and exit transitions.
- **`createAnimationController()`**: Creates the animation controller for managing the bottom sheet's animations.
- **`buildPage()`**: Builds the bottom sheet's UI.
- **`dispose()`**: Disposes of the animation controller and reports the route disposal.

---

## bottomSheetExpandable

### Parameters

- **`builder`**: Required. A builder function that returns the widget tree for the bottom sheet content.
- **`initialChildSize`**: The initial size of the bottom sheet (fraction of screen height). Defaults to `0.0` for top-down.
- **`minChildSize`**: The minimum size of the bottom sheet (fraction of screen height). Defaults to `0.0` for top-down.
- **`maxChildSize`**: The maximum size of the bottom sheet (fraction of screen height). Defaults to `1.0`.
- **`borderRadius`**: The radius of the rounded corners. Defaults to `15.0`.
- **`isDismissible`**: Whether the bottom sheet can be dismissed by tapping the barrier. Defaults to `true`.
- **`enableDrag`**: Whether the bottom sheet can be dragged. Defaults to `true`.
- **`snap`**: Whether the bottom sheet should snap to specific sizes. Defaults to `false`.
- **`backgroundColor`**: The background color of the bottom sheet.
- **`elevation`**: The elevation of the bottom sheet.
- **`enterBottomSheetDuration`**: The duration of the entrance animation.
- **`exitBottomSheetDuration`**: The duration of the exit animation.
- **`theme`**: A theme to apply to the bottom sheet.
- **`curve`**: The animation curve.
- **`shape`**: The shape of the bottom sheet.
- **`barrierLabel`**: The label for the barrier.
- **`clipBehavior`**: The clip behavior.
- **`isPersistent`**: Whether the bottom sheet is persistent (cannot be dismissed by tapping outside). Defaults to `false`.
- **`isScrollControlled`**: Whether the bottom sheet is scroll-controlled. Defaults to `true`.
- **`messengerKey`**: A key for accessing the `ScaffoldMessengerState`.
- **`modalBarrierColor`**: The color of the modal barrier.
- **`scaffoldKey`**: A key for accessing the `ScaffoldState`.
- **`settings`**: Route settings.
- **`startFromTop`**: Whether the bottom sheet should open from the top. Defaults to `true`.
- **`isShowCloseBottom`**: Whether to show the close button. Defaults to `false`.
- **`closeIcon`**: The icon to use for the close button. Defaults to `Icons.close`.
- **`indicatorColor`**: The color of the indicator. Defaults to `Color.fromRGBO(224, 224, 224, 1)`.

### Usage

```dart
Get.bottomSheetExpandable(
  builder: (context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('This is a custom expandable bottom sheet'),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Close'),
          ),
        ],
      ),
    );
  },
  initialChildSize: 0.5,
  minChildSize: 0.25,
  maxChildSize: 0.75,
  borderRadius: 20.0,
  isDismissible: true,
  enableDrag: true,
  startFromTop: false,
);
```

---

## Example

Here is a complete example demonstrating how to use the `bottomSheetExpandable` function:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:get_x_master/get_x_master.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Custom Expandable Bottom Sheet Example'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Get.bottomSheetExpandable(
              builder: (context) {
                return Container(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('This is a custom expandable bottom sheet'),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text('Close'),
                      ),
                    ],
                  ),
                );
              },
              initialChildSize: 0.5,
              minChildSize: 0.25,
              maxChildSize: 0.75,
              borderRadius: 20.0,
              isDismissible: true,
              enableDrag: true,
              startFromTop: false,
            );
          },
          child: Text('Show Bottom Sheet'),
        ),
      ),
    );
  }
}
```

---


# GetSnackBar



`GetSnackBar` is a widget in the GetX Flutter library used to display short, temporary messages to the user (like notifications or confirmation messages). It's a replacement for Flutter's default `SnackBar` and offers more features, including:

-   Appearance customization (color, border, shadow, gradient, ...)
-   Icon display and animation for the icon
-   Adding an action button
-   Displaying a progress indicator
-   Support for input forms
-   Position control (top or bottom of the screen) and style (floating or grounded)
-   Control of entry and exit animations
-   Ability to close by swiping or touching the background
-   Snackbar queue management (display one after another)

## Usage

To display a `GetSnackBar`, you first need to create a `GetSnackBar` and then pass it to `Get` using the `show()` method:

```dart
Get.showSnackbar(
  GetSnackBar(
    title: 'Title',
    message: 'Snackbar message',
    duration: Duration(seconds: 3),
  ),
);
```

This code shows the simplest way to use GetSnackbar.

### GetSnackBar Parameters

`GetSnackBar` has many parameters for customization. Here we review the most important ones:

| Parameter                     | Type                      | Description                                                                                                                                                                                            | Default                  |
| :---------------------------- | :------------------------ | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :----------------------- |
| `title`                       | `String?`                 | Snackbar title                                                                                                                                                                                         | `null`                   |
| `message`                     | `String?`                 | Main snackbar message                                                                                                                                                                                       | `null`                   |
| `titleText`                   | `Widget?`                 | Widget to display the title (replaces `title`)                                                                                                                                                                 | `null`                   |
| `messageText`                 | `Widget?`                 | Widget to display the message (replaces `message`)                                                                                                                                                               | `null`                   |
| `icon`                        | `Widget?`                 | Widget to display an icon next to the message                                                                                                                                                                       | `null`                   |
| `shouldIconPulse`            | `bool`                    | If `true`, the icon will have a pulse animation                                                                                                                                                         | `true`                   |
| `mainButton`                  | `Widget?`                 | Action button                                                                                                                                                                            | `null`                   |
| `onTap`                       | `OnTap?`                  | Function called when the snackbar is tapped (except for the action button)                                                                                                                                                 | `null`                   |
| `duration`                    | `Duration?`               | Duration of the snackbar display. If `null`, the snackbar will be displayed until manually closed.                                                                                               | `null`                   |
| `isDismissible`               | `bool`                    | If `true`, the user can close the snackbar by swiping or touching the background.                                                                                                                          | `true`                   |
| `dismissDirection`            | `DismissDirection?`       | Swipe direction to close the snackbar                                                                                                                                                                              | `DismissDirection.down`  |
| `showProgressIndicator`       | `bool`                    | If `true`, a progress bar will be displayed at the top of the snackbar.                                                                                                                                           | `false`                  |
| `progressIndicatorController` | `AnimationController?`     | Animation controller for the progress bar.                                                                                                                                                                    | `null`                   |
| `snackPosition`               | `SnackPosition`           | Snackbar position (`SnackPosition.TOP` or `SnackPosition.BOTTOM`)                                                                                                                                          | `SnackPosition.BOTTOM`  |
| `snackStyle`                  | `SnackStyle`              | Snackbar style (`SnackStyle.FLOATING` or `SnackStyle.GROUNDED`)                                                                                                                                            | `SnackStyle.FLOATING` |
| `backgroundColor`             | `Color`                   | Background color                                                                                                                                                                                         | `Color(0xFF303030)`     |
| `userInputForm`                | `Form?`                  | A `Form` widget to get user input. If this parameter is set, other widgets will be ignored.  |   `null`                   |
| `snackbarStatus`               | `SnackbarStatusCallback?` | A function called when snackbar status changes                                                                                                                                     | `null`                   |

### Examples

#### Example 1: Simple Snackbar

```dart
Get.showSnackbar(
  GetSnackBar(
    title: 'Notification',
    message: 'You received a new message!',
    duration: Duration(seconds: 3),
  ),
);
```

#### Example 2: Snackbar with Icon and Action Button

```dart
Get.showSnackbar(
  GetSnackBar(
    title: 'Error',
    message: 'Internet connection failed.',
    icon: Icon(Icons.error, color: Colors.red),
    mainButton: TextButton(
      child: Text('Retry', style: TextStyle(color: Colors.white)),
      onPressed: () {
        // Perform operation to reconnect
        Get.back(); // Close the snackbar
      },
    ),
    duration: Duration(seconds: 5),
    backgroundColor: Colors.grey[800]!,
  ),
);
```

#### Example 3: Snackbar with Form

```dart
 Get.showSnackbar(GetSnackBar(
  title: "User input form",
      userInputForm: Form(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Type your message',
                ),
              ),
            ),
            TextButton(onPressed: (){
              //do something
            }, child: Text("Send"))
          ],
        ),
      ),
 ));
```

#### Example 4: Using `snackbarStatus`

```dart
Get.showSnackbar(
  GetSnackBar(
    title: 'Status',
    message: 'Loading...',
    duration: Duration(seconds: 5),
    snackbarStatus: (status) {
      print('Snackbar status: $status');
      // Snackbar status: SnackbarStatus.OPENING
      // Snackbar status: SnackbarStatus.OPEN
      // Snackbar status: SnackbarStatus.CLOSING
      // Snackbar status: SnackbarStatus.CLOSED
    },
  ),
);

---

# Conditional Navigation Support - Complete Guide

## Overview
GetX provides powerful conditional navigation capabilities through three specialized classes:
- `ConditionalNavigation` - For `to()` method (standard navigation)
- `ConditionalNavigationOff` - For `off()` method (replacement navigation)
- `ConditionalNavigationOffAll` - For `offAll()` method (clear-all navigation)

Each class is designed specifically for its navigation method, providing a clean and type-safe API.

## Navigation Classes

### 1. ConditionalNavigation (for `to()`)
Used for standard push navigation where you can go back.

```dart
class ConditionalNavigation {
  final dynamic Function() condition;
  final dynamic Function() truePage;
  final dynamic Function() falsePage;
  
  // Optional: Different pages for off() and offAll()
  final dynamic Function()? truePageOff;
  final dynamic Function()? falsePageOff;
  final dynamic Function()? truePageOffAll;
  final dynamic Function()? falsePageOffAll;
}
```

**Example:**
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

### 2. ConditionalNavigationOff (for `off()`)
Specifically designed for replacement navigation. Cleaner than using `ConditionalNavigation` with `truePageOff`/`falsePageOff`.

```dart
class ConditionalNavigationOff {
  final dynamic Function() condition;
  final dynamic Function() truePage;
  final dynamic Function() falsePage;
}
```

**Example:**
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

### 3. ConditionalNavigationOffAll (for `offAll()`)
Specifically designed for clear-all navigation. Cleaner than using `ConditionalNavigation` with `truePageOffAll`/`falsePageOffAll`.

```dart
class ConditionalNavigationOffAll {
  final dynamic Function() condition;
  final dynamic Function() truePage;
  final dynamic Function() falsePage;
}
```

**Example:**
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

## Usage Examples

### Example 1: Standard Navigation with `to()`
```dart
// Navigate based on authentication status
Get.to(
  () => HomePage(),
  condition: ConditionalNavigation(
    condition: () => AuthService.isLoggedIn,
    truePage: () => HomePage(),
    falsePage: () => LoginPage(),
  ),
  transition: Transition.fadeIn,
);
```

### Example 2: Replacement Navigation with `off()`
```dart
// Replace current page based on profile completion
Get.off(
  () => HomePage(),
  conditionOff: ConditionalNavigationOff(
    condition: () => UserService.hasCompletedProfile,
    truePage: () => DashboardPage(),
    falsePage: () => ProfileSetupPage(),
  ),
  transition: Transition.rightToLeft,
);
```

### Example 3: Clear-All Navigation with `offAll()`
```dart
// Clear all routes and navigate based on onboarding status
Get.offAll(
  () => HomePage(),
  conditionOffAll: ConditionalNavigationOffAll(
    condition: () => UserService.hasSeenOnboarding,
    truePage: () => HomePage(),
    falsePage: () => OnboardingPage(),
  ),
  transition: Transition.zoom,
);
```

### Example 4: Complex Conditions
```dart
// Multiple condition checks
Get.to(
  () => HomePage(),
  condition: ConditionalNavigation(
    condition: () => 
      AuthService.isLoggedIn && 
      UserService.hasActiveSubscription &&
      !UserService.needsPasswordReset,
    truePage: () => PremiumDashboardPage(),
    falsePage: () => LoginPage(),
  ),
);
```

## Benefits

### 1. **Type-Safe Navigation**
Each class is specifically designed for its navigation method, preventing confusion and errors.

### 2. **Cleaner Code**
Instead of:
```dart
if (AuthService.isLoggedIn) {
  Get.off(() => HomePage());
} else {
  Get.off(() => LoginPage());
}
```

Write:
```dart
Get.off(
  () => HomePage(),
  conditionOff: ConditionalNavigationOff(
    condition: () => AuthService.isLoggedIn,
    truePage: () => HomePage(),
    falsePage: () => LoginPage(),
  ),
);
```

### 3. **Declarative Navigation**
Express navigation intent declaratively, making code easier to read and maintain.

### 4. **Consistent API**
All navigation methods follow the same pattern with their dedicated conditional classes.

## Common Use Cases

### Authentication Flow
```dart
Get.offAll(
  () => HomePage(),
  conditionOffAll: ConditionalNavigationOffAll(
    condition: () => AuthService.isAuthenticated,
    truePage: () => HomePage(),
    falsePage: () => LoginPage(),
  ),
);
```

### Onboarding Flow
```dart
Get.offAll(
  () => HomePage(),
  conditionOffAll: ConditionalNavigationOffAll(
    condition: () => PreferencesService.hasCompletedOnboarding,
    truePage: () => HomePage(),
    falsePage: () => OnboardingPage(),
  ),
);
```

### Profile Completion
```dart
Get.off(
  () => HomePage(),
  conditionOff: ConditionalNavigationOff(
    condition: () => UserService.isProfileComplete,
    truePage: () => DashboardPage(),
    falsePage: () => CompleteProfilePage(),
  ),
);
```

### Permission-Based Navigation
```dart
Get.to(
  () => SettingsPage(),
  condition: ConditionalNavigation(
    condition: () => PermissionService.hasAdminAccess,
    truePage: () => AdminSettingsPage(),
    falsePage: () => UserSettingsPage(),
  ),
);
```

## Summary

✅ **Three Specialized Classes:**
- `ConditionalNavigation` for `to()` - Standard navigation
- `ConditionalNavigationOff` for `off()` - Replacement navigation  
- `ConditionalNavigationOffAll` for `offAll()` - Clear-all navigation

✅ **Benefits:**
- Type-safe and method-specific
- Clean, declarative API
- Backward compatible
- Easy to understand and maintain

The implementation provides a powerful yet simple way to handle conditional navigation throughout your GetX application.
