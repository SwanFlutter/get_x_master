// ignore_for_file: overridden_fields
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../get_instance/get_instance.dart';
import '../../get_navigation.dart';

class GetPage<T> extends Page<T> {
  final GetPageBuilder page;
  final bool? popGesture;
  final Map<String, String>? parameters;
  final String? title;
  final Transition? transition;
  final Curve curve;
  final bool? participatesInRootNavigator;
  final Alignment? alignment;
  final bool maintainState;
  final bool opaque;
  final double Function(BuildContext context)? gestureWidth;
  final Bindings? binding;
  final List<Bindings> bindings;
  final CustomTransition? customTransition;
  final Duration? transitionDuration;
  final bool fullscreenDialog;
  final bool preventDuplicates;
  // @override
  // final LocalKey? key;

  // @override
  // RouteSettings get settings => this;

  @override
  final Object? arguments;

  @override
  final String name;

  final List<GetPage> children;
  final List<GetMiddleware>? middlewares;
  final PathDecoded path;
  final GetPage? unknownRoute;
  final bool showCupertinoParallax;

  /// The widget class this page was registered for with [GetPage.typed].
  ///
  /// `null` for pages created with the classic
  /// `GetPage(name: '/x', page: () => X())` constructor.
  final Type? pageType;

  /// Creates a page whose key is the widget class [W] instead of a string.
  ///
  /// The route name is derived from the class name unless [path] is given:
  /// `ForgotPasswordPage` becomes `/forgot-password`.
  ///
  /// Example:
  /// ```dart
  /// GetMaterialApp(
  ///   getPages: [
  ///     GetPage.typed(() => const ForgotPasswordPage()),
  ///     GetPage.typed(HomePage.new),
  ///     GetPage.typed(() => ProfilePage(user), path: '/user-profile'),
  ///   ],
  /// );
  ///
  /// Get.toNamed(ForgotPasswordPage, arguments: controller.selectedRole.value);
  /// ```
  static GetPage typed<W extends Widget>(
    W Function() page, {
    String? path,
    String? title,
    bool? participatesInRootNavigator,
    double Function(BuildContext context)? gestureWidth,
    bool maintainState = true,
    Curve curve = Curves.linear,
    Alignment? alignment,
    Map<String, String>? parameters,
    bool opaque = true,
    Duration? transitionDuration,
    bool? popGesture,
    Bindings? binding,
    List<Bindings> bindings = const [],
    Transition? transition,
    CustomTransition? customTransition,
    bool fullscreenDialog = false,
    List<GetPage> children = const <GetPage>[],
    List<GetMiddleware>? middlewares,
    GetPage? unknownRoute,
    Object? arguments,
    bool showCupertinoParallax = true,
    bool preventDuplicates = true,
  }) {
    if (W == Widget) {
      throw ArgumentError(
        '[GetX] GetPage.typed() could not infer the page type from the '
        'closure. Pass the type explicitly: '
        'GetPage.typed<YourPage>(() => const YourPage()).',
      );
    }

    return GetPage(
      name: path ?? TypedRouteRegistry.routeNameFor(W),
      page: page,
      pageType: W,
      title: title,
      participatesInRootNavigator: participatesInRootNavigator,
      gestureWidth: gestureWidth,
      maintainState: maintainState,
      curve: curve,
      alignment: alignment,
      parameters: parameters,
      opaque: opaque,
      transitionDuration: transitionDuration,
      popGesture: popGesture,
      binding: binding,
      bindings: bindings,
      transition: transition,
      customTransition: customTransition,
      fullscreenDialog: fullscreenDialog,
      children: children,
      middlewares: middlewares,
      unknownRoute: unknownRoute,
      arguments: arguments,
      showCupertinoParallax: showCupertinoParallax,
      preventDuplicates: preventDuplicates,
    );
  }

  GetPage({
    required this.name,
    required this.page,
    this.pageType,
    this.title,
    this.participatesInRootNavigator,
    this.gestureWidth,
    // RouteSettings settings,
    this.maintainState = true,
    this.curve = Curves.linear,
    this.alignment,
    this.parameters,
    this.opaque = true,
    this.transitionDuration,
    this.popGesture,
    this.binding,
    this.bindings = const [],
    this.transition,
    this.customTransition,
    this.fullscreenDialog = false,
    this.children = const <GetPage>[],
    this.middlewares,
    this.unknownRoute,
    this.arguments,
    this.showCupertinoParallax = true,
    this.preventDuplicates = true,
  }) : path = _nameToRegex(name),
       assert(
         name.startsWith('/'),
         'It is necessary to start route name [$name] with a slash: /$name',
       ),
       // `arguments` used to be `Get.arguments` here, which froze the
       // arguments of whatever route happened to be current while the page
       // object was being built (once, at app start).
       super(key: ValueKey(name), name: name, arguments: arguments);
  // settings = RouteSettings(name: name, arguments: Get.arguments);

  GetPage<T> copy({
    String? name,
    GetPageBuilder? page,
    Type? pageType,
    bool? popGesture,
    Map<String, String>? parameters,
    String? title,
    Transition? transition,
    Curve? curve,
    Alignment? alignment,
    bool? maintainState,
    bool? opaque,
    Bindings? binding,
    List<Bindings>? bindings,
    CustomTransition? customTransition,
    Duration? transitionDuration,
    bool? fullscreenDialog,
    RouteSettings? settings,
    List<GetPage>? children,
    GetPage? unknownRoute,
    List<GetMiddleware>? middlewares,
    bool? preventDuplicates,
    double Function(BuildContext context)? gestureWidth,
    bool? participatesInRootNavigator,
    Object? arguments,
    bool? showCupertinoParallax,
  }) {
    return GetPage(
      participatesInRootNavigator:
          participatesInRootNavigator ?? this.participatesInRootNavigator,
      preventDuplicates: preventDuplicates ?? this.preventDuplicates,
      name: name ?? this.name,
      page: page ?? this.page,
      pageType: pageType ?? this.pageType,
      popGesture: popGesture ?? this.popGesture,
      parameters: parameters ?? this.parameters,
      title: title ?? this.title,
      transition: transition ?? this.transition,
      curve: curve ?? this.curve,
      alignment: alignment ?? this.alignment,
      maintainState: maintainState ?? this.maintainState,
      opaque: opaque ?? this.opaque,
      binding: binding ?? this.binding,
      bindings: bindings ?? this.bindings,
      customTransition: customTransition ?? this.customTransition,
      transitionDuration: transitionDuration ?? this.transitionDuration,
      fullscreenDialog: fullscreenDialog ?? this.fullscreenDialog,
      children: children ?? this.children,
      unknownRoute: unknownRoute ?? this.unknownRoute,
      middlewares: middlewares ?? this.middlewares,
      gestureWidth: gestureWidth ?? this.gestureWidth,
      arguments: arguments ?? this.arguments,
      showCupertinoParallax:
          showCupertinoParallax ?? this.showCupertinoParallax,
    );
  }

  @override
  Route<T> createRoute(BuildContext context) {
    // return GetPageRoute<T>(settings: this, page: page);
    final page = PageRedirect(
      route: this,
      settings: this,
      unknownRoute: unknownRoute,
    ).getPageToRoute<T>(this, unknownRoute);

    return page;
  }

  static PathDecoded _nameToRegex(String path) {
    var keys = <String?>[];

    String replace(Match pattern) {
      var buffer = StringBuffer('(?:');

      if (pattern[1] != null) buffer.write('.');
      buffer.write('([\\w%+-._~!\$&\'()*,;=:@]+))');
      if (pattern[3] != null) buffer.write('?');

      keys.add(pattern[2]);
      return "$buffer";
    }

    var stringPath = '$path/?'
        .replaceAllMapped(RegExp(r'(\.)?:(\w+)(\?)?'), replace)
        .replaceAll('//', '/');

    return PathDecoded(RegExp('^$stringPath\$'), keys);
  }
}

@immutable
class PathDecoded {
  final RegExp regex;
  final List<String?> keys;
  const PathDecoded(this.regex, this.keys);

  @override
  int get hashCode => regex.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is PathDecoded &&
        other.regex == regex; // && listEquals(other.keys, keys);
  }
}
