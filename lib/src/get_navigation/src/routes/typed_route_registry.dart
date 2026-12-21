import 'get_route.dart';

/// Thrown when a route (by name) or a page (by widget [Type]) cannot be
/// resolved from the registered `getPages`.
///
/// This replaces the old, useless `Null check operator used on a null value`
/// that was raised whenever a route name was misspelled.
class GetRouteNotFoundException implements Exception {
  /// Creates the exception for a route/page that could not be resolved.
  GetRouteNotFoundException({
    required this.requested,
    required this.registered,
    this.suggestion,
    this.hint,
  });

  /// The route name or the widget class name that was requested.
  final String requested;

  /// Everything that is currently registered, used to build the report.
  final List<String> registered;

  /// The closest registered entry, when one is similar enough.
  final String? suggestion;

  /// An actionable instruction for the developer.
  final String? hint;

  /// The full, human readable report.
  String get message {
    final buffer = StringBuffer('[GetX] Route not found: $requested\n');
    if (registered.isEmpty) {
      buffer.writeln('No routes are registered at all.');
    } else {
      buffer.writeln('Registered routes (${registered.length}):');
      for (final route in registered) {
        buffer.writeln('  - $route');
      }
    }
    if (suggestion != null) {
      buffer.writeln('Did you mean: $suggestion');
    }
    if (hint != null) {
      buffer.writeln(hint);
    }
    return buffer.toString();
  }

  @override
  String toString() => message;
}

/// Thrown when two different routes claim the same key.
///
/// Before this check existed the second registration was silently discarded
/// and the first one silently won.
class GetRouteConflictException implements Exception {
  /// Creates the exception for a duplicated registration.
  GetRouteConflictException({
    required this.key,
    required this.existing,
    required this.incoming,
    this.hint,
  });

  /// The conflicting key (route name or widget class name).
  final String key;

  /// The value that is already registered.
  final String existing;

  /// The value that tried to register itself.
  final String incoming;

  /// An actionable instruction for the developer.
  final String? hint;

  /// The full, human readable report.
  String get message {
    final buffer = StringBuffer()
      ..writeln('[GetX] Duplicated route registration for "$key".')
      ..writeln('Already registered: $existing')
      ..writeln('Rejected:          $incoming');
    if (hint != null) {
      buffer.writeln(hint);
    }
    return buffer.toString();
  }

  @override
  String toString() => message;
}

/// Maps a widget [Type] to the [GetPage] that renders it.
///
/// `GetPage.typed(() => const ForgotPasswordPage())` stores the page under the
/// `ForgotPasswordPage` type, so navigation can be written as
/// `Get.toNamed(ForgotPasswordPage)` and a typo becomes a compile error
/// instead of a runtime crash.
class TypedRouteRegistry {
  TypedRouteRegistry._();

  static final Map<Type, GetPage> _pages = <Type, GetPage>{};

  /// Class name suffixes that are dropped when the route name is derived.
  static const List<String> _strippedSuffixes = <String>[
    'Page',
    'Screen',
    'View',
    'Widget',
  ];

  /// Every widget type that has a typed page registered.
  static List<Type> get registeredTypes =>
      List<Type>.unmodifiable(_pages.keys);

  /// Every typed page that is currently registered.
  static List<GetPage> get registeredPages =>
      List<GetPage>.unmodifiable(_pages.values);

  /// Whether no typed page is registered.
  static bool get isEmpty => _pages.isEmpty;

  /// Whether [type] has a typed page registered.
  static bool contains(Type type) => _pages.containsKey(type);

  /// The page registered for [type], or `null` when there is none.
  static GetPage? find(Type type) => _pages[type];

  /// Registers [page] under its [GetPage.pageType].
  ///
  /// Pages created with the classic `GetPage(name: '/x', page: ...)`
  /// constructor have no type and are ignored. Registering the very same type
  /// again with the same name is a no-op, so a hot restart does not break.
  static void register(GetPage page) {
    final type = page.pageType;
    if (type == null) return;

    final existing = _pages[type];
    if (existing != null && existing.name != page.name) {
      throw GetRouteConflictException(
        key: type.toString(),
        existing: existing.name,
        incoming: page.name,
        hint:
            'A widget class can only own a single route. Give one of them an '
            'explicit path, or rename the class.',
      );
    }
    _pages[type] = page;
  }

  /// Removes every registered typed page.
  static void clear() => _pages.clear();

  /// The page registered for [type].
  ///
  /// Throws a [GetRouteNotFoundException] that lists every registered page
  /// and suggests the closest match when [type] is unknown.
  static GetPage resolve(Type type) {
    final page = _pages[type];
    if (page != null) return page;

    throw GetRouteNotFoundException(
      requested: type.toString(),
      registered: registeredTypes.map((e) => e.toString()).toList()..sort(),
      suggestion: _closest(type.toString()),
      hint:
          'Register it with GetPage.typed($type.new) inside '
          'GetMaterialApp(getPages: [...]).',
    );
  }

  /// The route name derived from [type], e.g. `ForgotPasswordPage` becomes
  /// `/forgot-password`.
  static String routeNameFor(Type type) =>
      routeNameFromClassName(type.toString());

  /// Converts a PascalCase class name into a kebab-case route name.
  ///
  /// ```dart
  /// TypedRouteRegistry.routeNameFromClassName('ForgotPasswordPage');
  /// // /forgot-password
  /// TypedRouteRegistry.routeNameFromClassName('HTTPErrorScreen');
  /// // /http-error
  /// ```
  static String routeNameFromClassName(String className) {
    var name = className.trim();

    final genericIndex = name.indexOf('<');
    if (genericIndex > 0) {
      name = name.substring(0, genericIndex);
    }

    for (final suffix in _strippedSuffixes) {
      if (name.length > suffix.length && name.endsWith(suffix)) {
        name = name.substring(0, name.length - suffix.length);
        break;
      }
    }

    final buffer = StringBuffer('/');
    for (var i = 0; i < name.length; i++) {
      final char = name[i];
      if (_isUpper(char)) {
        final previousIsLower = i > 0 && _isLower(name[i - 1]);
        final previousIsUpper = i > 0 && _isUpper(name[i - 1]);
        final nextIsLower = i + 1 < name.length && _isLower(name[i + 1]);
        if (previousIsLower || (previousIsUpper && nextIsLower)) {
          buffer.write('-');
        }
        buffer.write(char.toLowerCase());
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  static bool _isUpper(String char) =>
      char.toUpperCase() == char && char.toLowerCase() != char;

  static bool _isLower(String char) =>
      char.toLowerCase() == char && char.toUpperCase() != char;

  static String? _closest(String requested) =>
      closest(requested, _pages.keys.map((e) => e.toString()));

  /// The candidate closest to [requested], or `null` when nothing is similar.
  static String? closest(String requested, Iterable<String> candidates) {
    String? best;
    var bestDistance = 1 << 30;

    for (final name in candidates) {
      final distance = _distance(requested, name);
      if (distance < bestDistance) {
        bestDistance = distance;
        best = name;
      }
    }

    if (best == null) return null;
    return bestDistance <= (requested.length / 2).ceil() ? best : null;
  }

  static int _distance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var previous = List<int>.generate(b.length + 1, (i) => i);
    var current = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      current[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        current[j] = [
          current[j - 1] + 1,
          previous[j] + 1,
          previous[j - 1] + cost,
        ].reduce((x, y) => x < y ? x : y);
      }
      final swap = previous;
      previous = current;
      current = swap;
    }
    return previous[b.length];
  }
}
