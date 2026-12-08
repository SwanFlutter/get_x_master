import 'dart:async';

import '../../get_core/get_core.dart';
import '../../get_navigation/src/router_report.dart';
import 'lifecycle.dart';

/// Decides the lifetime of an instance registered with
/// [GetInstance.smartLazyPut].
enum SmartScope {
  /// App scope when no route is active at registration time (in `main()` or
  /// in the `initialBinding`), route scope otherwise (inside a `GetPage`
  /// binding).
  auto,

  /// One instance for the whole app: it is never linked to a route and
  /// SmartManagement never removes it. Equivalent to `autoRemove: false`.
  app,

  /// Released with the route that started it. The factory is kept
  /// (`fenix: true`), so a later `find()` builds a new instance.
  route,
}

class InstanceInfo {
  final bool? isPermanent;
  final bool? isSingleton;
  bool get isCreate => isSingleton != true;
  final bool isRegistered;
  final bool isPrepared;
  final bool? isInit;
  const InstanceInfo({
    required this.isPermanent,
    required this.isSingleton,
    required this.isRegistered,
    required this.isPrepared,
    required this.isInit,
  });
}

/// The dependency injector of the framework.
///
/// Every registration lives in one map, keyed by `'$Type$tag'`. Lookups are
/// therefore a single hash access: [find] on an already started instance does
/// one map read and returns, without touching the lifecycle machinery again.
class GetInstance {
  factory GetInstance() => _getInstance ??= const GetInstance._();

  const GetInstance._();

  static GetInstance? _getInstance;

  T call<T>() => find<T>();

  /// Holds references to every registered Instance when using
  /// `Get.put()`
  static final Map<String, _InstanceBuilderFactory> _singl = {};

  /// `Type.toString()` is not free, and the key of every registration starts
  /// with it. Cache the name of each Type once, and build the final key only
  /// when a [tag] is in play.
  static final Map<Type, String> _typeNames = <Type, String>{};

  void injector<S>(
    InjectorBuilderCallback<S> fn, {
    String? tag,
    bool fenix = false,
  }) {
    lazyPut(() => fn(this), tag: tag, fenix: fenix);
  }

  /// async version of `Get.put()`.
  /// Awaits for the resolution of the Future from `builder()` parameter and
  /// stores the Instance returned.
  Future<S> putAsync<S>(
    AsyncInstanceBuilderCallback<S> builder, {
    String? tag,
    bool permanent = false,
  }) async {
    return put<S>(await builder(), tag: tag, permanent: permanent);
  }

  /// Injects an instance `<S>` in memory to be globally accessible.
  ///
  /// No need to define the generic type `<S>` as it's inferred from
  /// the [dependency]
  ///
  /// - [dependency] The Instance to be injected.
  /// - [tag] optionally, use a [tag] as an "id" to create multiple records of
  /// the same Type<[S]>
  /// - [permanent] keeps the Instance in memory, not following
  /// `Get.smartManagement` rules.
  S put<S>(
    S dependency, {
    String? tag,
    bool permanent = false,
    @Deprecated("Do not use builder, it will be removed in the next update")
    InstanceBuilderCallback<S>? builder,
  }) {
    _insert(
      isSingleton: true,
      name: tag,
      permanent: permanent,
      builder: builder ?? (() => dependency),
    );
    return find<S>(tag: tag);
  }

  /// Injects an Instance `<S>` lazily from the `<S>builder()` callback.
  ///
  /// The first time you call `Get.find()`, the `builder()` callback will create
  /// the Instance and persist it as a Singleton (like you would use
  /// `Get.put()`).
  ///
  /// Using `Get.smartManagement` as [SmartManagement.keepFactory] has
  /// the same outcome as using `fenix:true` :
  /// The internal register of `builder()` will remain in memory to recreate
  /// the Instance if the Instance has been removed with `Get.delete()`.
  /// Therefore, future calls to `Get.find()` will return the same Instance.
  ///
  /// If you need to make use of GetxController's life-cycle
  /// (`onInit(), onStart(), onClose()`) [fenix] is a great choice to mix with
  /// `GetBuilder()` and `GetX()` widgets, and/or `GetMaterialApp` Navigation.
  ///
  /// You could use `Get.lazyPut(fenix:true)` in your app's `main()` instead
  /// of `Bindings()` for each `GetPage`.
  /// And the memory management will be similar.
  ///
  /// Subsequent calls to `Get.lazyPut()` with the same parameters
  /// (<[S]> and optionally [tag] will **not** override the original).
  void lazyPut<S>(
    InstanceBuilderCallback<S> builder, {
    String? tag,
    bool? fenix,
    bool permanent = false,
  }) {
    _insert(
      isSingleton: true,
      name: tag,
      permanent: permanent,
      builder: builder,
      fenix: fenix ?? Get.smartManagement == SmartManagement.keepFactory,
    );
  }

  /// Enhanced version of [lazyPut] that handles controller recreation.
  ///
  /// Registers [builder] only when nothing is registered for `<S>`/`tag` yet,
  /// so you can call it from a `Binding`, from `main()`, or from a widget
  /// without ever fighting another registration:
  ///
  /// ```dart
  /// // Global, long lived controller: survives every route.
  /// Get.smartLazyPut(() => ThemeController(), autoRemove: false);
  ///
  /// // Page controller: released with the route, like `lazyPut` does.
  /// Get.smartLazyPut(() => HomeController());
  /// ```
  ///
  /// - [builder]: creates the instance the first time it is requested.
  /// - [tag]: identifies this instance among the ones of the same type.
  /// - [fenix]: keeps the factory alive so a new instance is built after the
  ///   old one was disposed. Defaults to `true`, so a controller registered
  ///   here survives `Get.offAll()` and is recreated on the next request;
  ///   pass `fenix: false` when the factory must be dropped with its route.
  ///   Note that a fenix controller is *recreated*, not preserved: its
  ///   `onInit()` runs again and its state is lost. For a controller holding
  ///   the theme or the initially loaded data, use [autoRemove] instead.
  /// - [autoRemove]: when `false`, the instance is registered as permanent:
  ///   `SmartManagement` and `GetBuilder.dispose()` are not allowed to remove
  ///   it, and the very same instance — with its data — is still there the
  ///   next time it is requested. Defaults to `true`.
  /// - [permanent]: explicit way to request the same behaviour as
  ///   `autoRemove: false`.
  /// - [scope]: decides whether the instance is app wide or released with its
  ///   route. [SmartScope.auto] (the default) picks app scope when it is
  ///   registered before any route exists — in `main()` or in the
  ///   `initialBinding` — and route scope when a route `Binding` registers it.
  ///   [permanent] and `autoRemove: false` always force app scope.
  void smartLazyPut<S>(
    InstanceBuilderCallback<S> builder, {
    String? tag,
    bool? fenix,
    bool permanent = false,
    bool autoRemove = true,
    SmartScope scope = SmartScope.auto,
  }) {
    // One lookup: `isPrepared` would ask the same map a second time and, since
    // nothing is registered yet, would report a bogus "not registered" error.
    if (_singl.containsKey(_getKey(S, tag))) return;

    final resolvedScope = scope == SmartScope.auto
        ? (RouterReportManager.hasActiveRoute
              ? SmartScope.route
              : SmartScope.app)
        : scope;
    final appScoped =
        resolvedScope == SmartScope.app || permanent || !autoRemove;

    lazyPut<S>(
      builder,
      tag: tag,
      // Keep the factory by default: route disposal (e.g. `Get.offAll()`)
      // deletes the instance, and the next `smartFind` must be able to
      // rebuild it instead of throwing "not registered".
      fenix: fenix ?? true,
      permanent: appScoped,
    );
  }

  /// Creates a new Class Instance<S> from the builder callback[S].
  /// Every time [find]<[S]>() is used, it calls the builder method to generate
  /// a new Instance [S].
  /// It also registers each `instance.onClose()` with the current
  /// Route `Get.reference` to keep the lifecycle active.
  /// Is important to know that the instances created are only stored per Route.
  /// So, if you call `Get.delete<T>()` the "instance factory" used in this
  /// method (`Get.create<T>()`) will be removed, but NOT the instances
  /// already created by it.
  ///
  /// Example:
  ///
  /// ```create(() => Repl());
  /// Repl a = find();
  /// Repl b = find();
  /// print(a==b); (false)```
  void create<S>(
    InstanceBuilderCallback<S> builder, {
    String? tag,
    bool permanent = true,
  }) {
    _insert(
      isSingleton: false,
      name: tag,
      builder: builder,
      permanent: permanent,
    );
  }

  /// Injects the Instance [S] builder into the `_singl` HashMap.
  void _insert<S>({
    required bool isSingleton,
    String? name,
    bool permanent = false,
    required InstanceBuilderCallback<S> builder,
    bool fenix = false,
  }) {
    final key = _getKey(S, name);

    if (_singl.containsKey(key)) {
      final dep = _singl[key];
      if (dep != null && dep.isDirty) {
        _singl[key] = _InstanceBuilderFactory<S>(
          isSingleton,
          builder,
          permanent,
          false,
          fenix,
          name,
          lateRemove: dep as _InstanceBuilderFactory<S>,
        );
      }
    } else {
      _singl[key] = _InstanceBuilderFactory<S>(
        isSingleton,
        builder,
        permanent,
        false,
        fenix,
        name,
      );
    }
  }

  /// Initializes the dependencies for a Class Instance [S] (or tag),
  /// If its a Controller, it starts the lifecycle process.
  /// Returns the instance when it was just created, or `null` when the
  /// instance was already started and nothing had to happen.
  S? _startIfNeeded<S>(_InstanceBuilderFactory dep, {String? name}) {
    if (dep.isInit) return null;
    final i = _startController<S>(dep, tag: name);
    if (dep.isSingleton) {
      dep.isInit = true;
      // Permanent instances outlive every route: linking them to one would
      // only make the router ask for a delete that is going to be refused.
      if (!dep.permanent &&
          Get.smartManagement != SmartManagement.onlyBuilder) {
        RouterReportManager.reportDependencyLinkedToRoute(_getKey(S, name));
      }
    }
    // `Get.create()` hands a brand new instance on every call; for a singleton
    // this is the very same object `getDependency()` would return.
    return i;
  }

  InstanceInfo getInstanceInfo<S>({String? tag}) {
    final build = _getDependency<S>(tag: tag);

    return InstanceInfo(
      isPermanent: build?.permanent,
      isSingleton: build?.isSingleton,
      isRegistered: isRegistered<S>(tag: tag),
      isPrepared: !(build?.isInit ?? true),
      isInit: build?.isInit,
    );
  }

  /// Reads the registration of [S]/[tag] without complaining about it, so the
  /// "does it exist?" helpers ([isPrepared], [getInstanceInfo], [smartFind])
  /// stay usable as probes. The public error messages are produced by the
  /// callers that really need them ([reload]).
  _InstanceBuilderFactory? _findDependency<S>({String? tag, String? key}) =>
      _singl[key ?? _getKey(S, tag)];

  _InstanceBuilderFactory? _getDependency<S>({String? tag, String? key}) {
    final newKey = key ?? _getKey(S, tag);
    final dep = _singl[newKey];
    if (dep == null) {
      if (Get.isLogEnable) {
        Get.log('Instance "$newKey" is not registered.', isError: true);
      }
      return null;
    }
    return dep;
  }

  void markAsDirty<S>({String? tag, String? key}) {
    final dep = _findDependency<S>(tag: tag, key: key);
    if (dep != null && !dep.permanent) {
      dep.isDirty = true;
    }
  }

  /// Initializes the controller
  S _startController<S>(_InstanceBuilderFactory dep, {String? tag}) {
    final i = dep.getDependency() as S;
    if (i is GetLifeCycleBase) {
      i.onStart();
      if (Get.isLogEnable) {
        Get.log(
          tag == null
              ? 'Instance "$S" has been initialized'
              : 'Instance "$S" with tag "$tag" has been initialized',
        );
      }
      if (!dep.isSingleton) {
        RouterReportManager.appendRouteByCreate(i);
      }
    }
    return i;
  }

  S putOrFind<S>(InstanceBuilderCallback<S> dep, {String? tag}) {
    final key = _getKey(S, tag);

    final existing = _singl[key];
    if (existing != null) {
      return existing.getDependency() as S;
    }
    return put<S>(dep(), tag: tag);
  }

  /// Enhanced version of [find] that ensures the controller exists.
  ///
  /// Returns the registered instance, creating it first when a lazy factory
  /// (`Get.lazyPut()` / `Get.smartLazyPut()`) is prepared.
  ///
  /// ```dart
  /// final controller = Get.smartFind<MyController>();
  /// ```
  ///
  /// Throws a [StateError] with the registration hints when nothing is
  /// registered for `<S>`/[tag].
  S smartFind<S>({String? tag}) {
    final dep = _findDependency<S>(tag: tag);
    if (dep == null) {
      throw StateError(
        '"$S" is not registered${tag == null ? '' : ' with tag "$tag"'}. '
        'Call "Get.put(() => $S())", "Get.lazyPut(() => $S())" or '
        '"Get.smartLazyPut(() => $S())" first.',
      );
    }
    return find<S>(tag: tag);
  }

  /// Finds the registered type <[S]> (or [tag]).
  /// In case of using Get.[create] to register a type <[S]> or [tag],
  /// it creates a new instance each time you call [find].
  /// If the registered type <[S]> (or [tag]) is a Controller,
  /// its lifecycle ([GetLifeCycleBase.onInit]) is started on the first call.
  S find<S>({String? tag}) {
    final dep = _singl[_getKey(S, tag)];
    if (dep == null) {
      throw '"$S" not found. You need to call "Get.put($S())", '
          '"Get.lazyPut(()=>$S())", "Get.smartLazyPut(()=>$S())" or provide '
          '"init:" to this widget'
          '${tag == null ? '' : ' with tag "$tag"'}.';
    }
    return _startIfNeeded<S>(dep, name: tag) ?? dep.getDependency() as S;
  }

  /// Generates the key based on [type] (and optionally a [name])
  /// to register the Instance Builder in the hashmap.
  String _getKey(Type type, String? name) {
    final typeName = _typeNames[type] ??= type.toString();
    return name == null ? typeName : '$typeName$name';
  }

  /// Clears all registered instances (and/or tags).
  /// Even the persistent ones.
  /// This should be used at the end or tearDown of unit tests.
  ///
  /// `clearRouteBindings` clears Instances associated with routes.
  bool resetInstance({bool clearRouteBindings = true}) {
    if (clearRouteBindings) RouterReportManager.clearRouteKeys();
    _singl.clear();
    return true;
  }

  /// Delete registered Class Instance [S] (or [tag]) and, closes any open
  /// controllers `DisposableInterface`, cleans up the memory.
  ///
  /// - [tag] Optional "tag" used to register the Instance
  /// - [key] For internal usage, is the processed key used to register
  ///   the Instance. **don't use** it unless you know what you are doing.
  /// - [force] Will delete an Instance even if marked as `permanent`.
  bool delete<S>({String? tag, String? key, bool force = false}) {
    final newKey = key ?? _getKey(S, tag);

    final dep = _singl[newKey];
    if (dep == null) {
      if (Get.isLogEnable) {
        Get.log('Instance "$newKey" already removed.', isError: true);
      }
      return false;
    }

    final builder = dep.isDirty ? (dep.lateRemove ?? dep) : dep;

    if (builder.permanent && !force) {
      // Not an error: the protection the user asked for is doing its job.
      Get.log('"$newKey" is permanent, SmartManagement skipped it.');
      return false;
    }
    final i = builder.dependency;

    if (i is GetxServiceMixin && !force) {
      return false;
    }

    if (i is GetLifeCycleBase) {
      i.onDelete();
      Get.log('"$newKey" onDelete() called');
    }

    if (builder.fenix) {
      // Keep the factory: the next find() builds a brand new instance.
      builder.dependency = null;
      builder.isInit = false;
      return true;
    }

    if (dep.lateRemove != null) {
      dep.lateRemove = null;
      Get.log('"$newKey" deleted from memory');
      return false;
    }
    _singl.remove(newKey);
    Get.log('"$newKey" deleted from memory');
    return true;
  }

  /// Delete all registered Class Instances and, closes any open
  /// controllers `DisposableInterface`, cleans up the memory
  ///
  /// - [force] Will delete the Instances even if marked as `permanent`.
  void deleteAll({bool force = false}) {
    for (final entry in _singl.entries.toList()) {
      // Skip the permanent registrations up front: `delete()` would only log
      // that it refused them.
      if (!force && entry.value.permanent) continue;
      delete(key: entry.key, force: force);
    }
  }

  void reloadAll({bool force = false}) {
    _singl.forEach((key, value) {
      if (value.permanent && !force) {
        Get.log('Instance "$key" is permanent. Skipping reload');
      } else {
        value.dependency = null;
        value.isInit = false;
        Get.log('Instance "$key" was reloaded.');
      }
    });
  }

  void reload<S>({String? tag, String? key, bool force = false}) {
    final newKey = key ?? _getKey(S, tag);

    final builder = _getDependency<S>(tag: tag, key: newKey);
    if (builder == null) return;

    if (builder.permanent && !force) {
      Get.log(
        'Instance "$newKey" is permanent. Use [force: true] to force the '
        'restart.',
        isError: true,
      );
      return;
    }

    final i = builder.dependency;

    if (i is GetxServiceMixin && !force) {
      return;
    }

    if (i is GetLifeCycleBase) {
      i.onDelete();
      Get.log('"$newKey" onDelete() called');
    }

    builder.dependency = null;
    builder.isInit = false;
    Get.log('Instance "$newKey" was restarted.');
  }

  /// Check if a Class Instance <[S]> (or [tag]) is registered in memory.
  /// - [tag] is optional, if you used a [tag] to register the Instance.
  bool isRegistered<S>({String? tag}) => _singl.containsKey(_getKey(S, tag));

  /// Checks if a lazy factory callback `Get.lazyPut()` that returns an
  /// Instance <[S]> is registered in memory and still to be initialized.
  /// - [tag] is optional, if you used a [tag] to register the lazy Instance.
  bool isPrepared<S>({String? tag}) {
    final builder = _findDependency<S>(tag: tag);
    if (builder == null) return false;
    return !builder.isInit;
  }

  /// Whether the registration of <[S]> (or [tag]) is protected from
  /// `SmartManagement`: `GetBuilder` and the router must not delete it.
  bool isPermanent<S>({String? tag}) =>
      _findDependency<S>(tag: tag)?.permanent ?? false;
}

typedef InstanceBuilderCallback<S> = S Function();

typedef InjectorBuilderCallback<S> = S Function(GetInstance);

typedef AsyncInstanceBuilderCallback<S> = Future<S> Function();

/// Internal class to register instances with `Get.put<S>()`.
class _InstanceBuilderFactory<S> {
  /// Marks the Builder as a single instance.
  /// When true, [dependency] is reused instead of calling [builderFunc] again.
  final bool isSingleton;

  /// When fenix mode is available, when a new instance is needed
  /// the Instance manager will recreate a new instance of S.
  bool fenix;

  /// Stores the actual object instance when [isSingleton] is true.
  S? dependency;

  /// Generates (and regenerates) the instance when [isSingleton] is false.
  /// Usually used by factory methods.
  InstanceBuilderCallback<S> builderFunc;

  /// Flag to persist the instance in memory,
  /// without considering `Get.smartManagement`.
  bool permanent = false;

  bool isInit = false;

  _InstanceBuilderFactory<S>? lateRemove;

  bool isDirty = false;

  String? tag;

  _InstanceBuilderFactory(
    this.isSingleton,
    this.builderFunc,
    this.permanent,
    this.isInit,
    this.fenix,
    this.tag, {
    this.lateRemove,
  });

  /// Gets the actual instance by its [builderFunc] or the persisted instance.
  S getDependency() {
    if (isSingleton) {
      final current = dependency;
      if (current != null) return current;
      if (Get.isLogEnable) {
        Get.log(
          tag == null
              ? 'Instance "$S" created'
              : 'Instance "$S" with tag "$tag" created',
        );
      }
      return dependency = builderFunc();
    }
    return builderFunc();
  }
}
