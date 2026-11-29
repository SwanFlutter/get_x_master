import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart'
    show RouterDelegate, RouteInformationParser;

// The reactive core lives in `package:getxm_rx`. Only the Flutter specific
// members of the entry point are added here, so `Get` keeps the exact API the
// framework exposes (`Get.log`, `Get.smartManagement`, `Get.routerDelegate`,
// and every extension registered by the sibling modules).
import 'package:getxm_rx/getxm_rx.dart' hide Get;

/// The Flutter side of the `Get` entry point.
///
/// Everything reactive (`Rx`, streams, workers) and every shared setting
/// ([SmartManagement], [GetInterface.isLogEnable], [GetInterface.log]) comes
/// from `package:getxm_rx`. This subclass only adds what needs the Flutter SDK
/// and therefore cannot live in the pure-Dart core: the routing hooks.
class _GetImpl extends GetInterface {
  _GetImpl() {
    // Match the Flutter debug/release behaviour instead of the pure-Dart
    // `dart.vm.product` default of the core.
    isLogEnable = kDebugMode;

    // Workers of the core are silent unless a logger is installed: route their
    // diagnostics to the very same `Get.log` the rest of the framework uses.
    RxLogger.logger = (message) => log(message);
  }

  /// Set by [GetMaterialApp] / [GetCupertinoApp] when the app is built with the
  /// Router API (Navigator 2.0).
  RouterDelegate? routerDelegate;

  /// Set by [GetMaterialApp] / [GetCupertinoApp] when the app is built with the
  /// Router API (Navigator 2.0).
  RouteInformationParser? routeInformationParser;
}

/// `kDebugMode` without dragging the whole `foundation.dart` import into the
/// core: the constant is a compile-time boolean in every Flutter build.
const bool kDebugModeForGet = !bool.fromEnvironment('dart.vm.product');

/// Use to instead of Navigator.push, off instead of Navigator.pushReplacement,
/// offAll instead of Navigator.pushAndRemoveUntil. For named routes just
/// add "named" after them. Example: toNamed, offNamed, and AllNamed.
/// To return to the previous screen, use back().
/// No need to pass any context to Get, just put the name of the route inside
/// the parentheses and the magic will occur.
// ignore: non_constant_identifier_names
final Get = _GetImpl();
