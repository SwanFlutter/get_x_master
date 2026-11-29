import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../get_core/get_core.dart';
import '../../../get_instance/src/get_instance.dart';
import '../../get_state_manager.dart';
import '../rx_flutter/rx_disposable.dart';
import 'list_notifier.dart';

/// Complies with `GetStateUpdater`
///
/// This mixin's function represents a `GetStateUpdater`, and might be used
/// by `GetBuilder()`, `SimpleBuilder()` (or similar) to comply
/// with [GetStateUpdate] signature. REPLACING the [StateSetter].
/// Avoids the potential (but extremely unlikely) issue of having
/// the Widget in a dispose() state, and abstracts the
/// API from the ugly fn((){}).
mixin GetStateUpdaterMixin<T extends StatefulWidget> on State<T> {
  /// Experimental method to replace setState((){});
  /// Used with GetStateUpdate.
  void getUpdate() {
    if (mounted) setState(() {});
  }
}

/// Builds the subtree of a controller-driven widget (`GetBuilder`, `GetX`).
typedef GetControllerBuilder<T extends DisposableInterface> = Widget Function(
    T controller);

/// Rebuilds [builder] every time its controller calls `update()`.
///
/// The controller comes from one of three places, checked in this order:
///
/// 1. an existing registration (`Get.put()`, `Get.lazyPut()`,
///    `Get.smartLazyPut()` or a [Bindings]) — the widget only listens to it;
/// 2. [init] — the widget creates the controller and registers it;
/// 3. nothing — a descriptive error is thrown, telling you what to register.
///
/// ```dart
/// GetBuilder<ThemeController>(
///   builder: (controller) => Switch(
///     value: controller.isDark,
///     onChanged: (_) => controller.toggle(),
///   ),
/// )
/// ```
class GetBuilder<T extends GetXController> extends StatefulWidget {
  final GetControllerBuilder<T> builder;
  final bool global;
  final Object? id;
  final String? tag;
  final bool autoRemove;
  final bool assignId;
  final Object Function(T value)? filter;
  final void Function(GetBuilderState<T> state)? initState,
      dispose,
      didChangeDependencies;
  final void Function(GetBuilder oldWidget, GetBuilderState<T> state)?
      didUpdateWidget;
  final T? init;

  const GetBuilder({
    super.key,
    this.init,
    this.global = true,
    required this.builder,
    this.autoRemove = true,
    this.assignId = false,
    this.initState,
    this.filter,
    this.tag,
    this.dispose,
    this.id,
    this.didChangeDependencies,
    this.didUpdateWidget,
  });

  @override
  GetBuilderState<T> createState() => GetBuilderState<T>();
}

class GetBuilderState<T extends GetXController> extends State<GetBuilder<T>>
    with GetStateUpdaterMixin {
  T? controller;

  bool _isCreator = false;
  Disposer? _remove;
  Object? _filter;

  /// Whether this widget is the one that instantiated (and therefore owns) the
  /// controller.
  bool get isCreator => _isCreator;

  @override
  void initState() {
    super.initState();
    widget.initState?.call(this);

    final instance = GetInstance();
    final tag = widget.tag;

    if (widget.global) {
      if (instance.isRegistered<T>(tag: tag)) {
        // A factory that is registered but not started yet belongs to the
        // widget that starts it, and is released when that widget goes away.
        _isCreator = instance.isPrepared<T>(tag: tag);
        controller = instance.find<T>(tag: tag);
      } else if (widget.init != null) {
        controller = widget.init;
        _isCreator = true;
        instance.put<T>(controller!, tag: tag);
      } else {
        throw StateError(_missingControllerMessage(tag));
      }
    } else {
      controller = widget.init;
      _isCreator = true;
      controller?.onStart();
    }

    final filter = widget.filter;
    if (filter != null) {
      _filter = filter(controller!);
    }

    _subscribeToController();
  }

  String _missingControllerMessage(String? tag) =>
      'No controller found for "$T"${tag == null ? '' : ' with tag "$tag"'}. '
      'Register it with Get.put(), Get.lazyPut() or Get.smartLazyPut() — from '
      'a Binding for this route, or once in main() with autoRemove: false for a '
      'global controller like a theme — or pass one with "init:" to GetBuilder.';

  /// Subscribes this widget to the `update()` calls of the controller.
  /// It keeps the remove() callback to unlink itself on dispose().
  void _subscribeToController() {
    final remove = _remove;
    if (remove != null) remove();

    final listener = _filter != null ? _filterUpdate : getUpdate;
    _remove = widget.id == null
        ? controller?.addListener(listener)
        : controller?.addListenerId(widget.id, listener);
  }

  void _filterUpdate() {
    final filter = widget.filter;
    final current = controller;
    if (filter == null || current == null) return;

    final newFilter = filter(current);
    if (newFilter != _filter) {
      _filter = newFilter;
      getUpdate();
    }
  }

  @override
  void dispose() {
    widget.dispose?.call(this);

    if (_isCreator || widget.assignId) {
      final instance = GetInstance();
      // A registration the user pinned (`permanent: true` /
      // `autoRemove: false`) is not ours to release; asking for it would only
      // log a "not authorized to delete" error.
      if (widget.autoRemove &&
          instance.isRegistered<T>(tag: widget.tag) &&
          !instance.isPermanent<T>(tag: widget.tag)) {
        instance.delete<T>(tag: widget.tag);
      }
    }

    final remove = _remove;
    if (remove != null) remove();

    controller = null;
    _remove = null;
    _filter = null;
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.didChangeDependencies?.call(this);
  }

  @override
  void didUpdateWidget(GetBuilder oldWidget) {
    super.didUpdateWidget(oldWidget as GetBuilder<T>);

    // Re-subscribe when the grouped id changes, to avoid conflicts with a
    // "grouped" id list.
    if (oldWidget.id != widget.id) {
      _subscribeToController();
    }

    widget.didUpdateWidget?.call(oldWidget, this);
  }

  @override
  Widget build(BuildContext context) => widget.builder(controller!);
}

/// A [GetBuilder] that additionally rebuilds when the [observables] it is given
/// (or any `Rx` read inside [builder]) change: the controller driven updates of
/// `GetBuilder` plus the reactive tracking of `Obx`.
class GetBuilderObs<T extends GetXController> extends StatefulWidget {
  final Widget Function(T controller) builder;
  final List<RxInterface> observables;
  final T? init;
  final String? tag;
  final bool global;
  final bool autoRemove;
  final Object? id;
  final Object Function(T value)? filter;
  final void Function(GetBuilderObsState<T> state)? initState;
  final void Function(GetBuilderObsState<T> state)? dispose;

  const GetBuilderObs({
    super.key,
    required this.builder,
    this.observables = const [],
    this.init,
    this.tag,
    this.global = true,
    this.autoRemove = true,
    this.id,
    this.filter,
    this.initState,
    this.dispose,
  });

  @override
  GetBuilderObsState<T> createState() => GetBuilderObsState<T>();
}

class GetBuilderObsState<T extends GetXController>
    extends State<GetBuilderObs<T>> with GetStateUpdaterMixin {
  T? controller;

  bool _isCreator = false;
  Disposer? _remove;
  Object? _filter;

  final RxNotifier _observer = RxNotifier();
  final List<StreamSubscription> _subscriptions = <StreamSubscription>[];
  StreamSubscription? _obsSubs;

  @override
  void initState() {
    super.initState();
    widget.initState?.call(this);

    final instance = GetInstance();
    final tag = widget.tag;

    if (widget.global) {
      if (instance.isRegistered<T>(tag: tag)) {
        _isCreator = instance.isPrepared<T>(tag: tag);
        controller = instance.find<T>(tag: tag);
      } else if (widget.init != null) {
        controller = widget.init;
        _isCreator = true;
        instance.put<T>(controller!, tag: tag);
      } else {
        throw StateError(
          'No controller found for "$T"${tag == null ? '' : ' with tag "$tag"'}. '
          'Register it, or pass one with "init:" to GetBuilderObs.',
        );
      }
    } else {
      controller = widget.init;
      _isCreator = true;
      controller?.onStart();
    }

    final filter = widget.filter;
    if (filter != null) {
      _filter = filter(controller!);
    }

    _subscribeToController();
    _setupObservables();
  }

  /// Every read of an `Rx` inside [GetBuilderObs.builder] rebuilds the widget.
  void _setupObservables() {
    _obsSubs = _observer.listen(
      (_) {
        if (mounted) setState(() {});
      },
      cancelOnError: false,
    );

    for (final observable in widget.observables) {
      _subscriptions.add(
        observable.listen((_) {
          if (mounted) setState(() {});
        }),
      );
    }
  }

  void _subscribeToController() {
    final remove = _remove;
    if (remove != null) remove();

    final listener = _filter != null ? _filterUpdate : getUpdate;
    _remove = widget.id == null
        ? controller?.addListener(listener)
        : controller?.addListenerId(widget.id, listener);
  }

  void _filterUpdate() {
    final filter = widget.filter;
    final current = controller;
    if (filter == null || current == null) return;

    final newFilter = filter(current);
    if (newFilter != _filter) {
      _filter = newFilter;
      getUpdate();
    }
  }

  @override
  void dispose() {
    widget.dispose?.call(this);

    if (_isCreator) {
      final instance = GetInstance();
      if (widget.autoRemove &&
          instance.isRegistered<T>(tag: widget.tag) &&
          !instance.isPermanent<T>(tag: widget.tag)) {
        instance.delete<T>(tag: widget.tag);
      }
    }

    final remove = _remove;
    if (remove != null) remove();

    _obsSubs?.cancel();
    _observer.close();
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();

    controller = null;
    _remove = null;
    _filter = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = controller;
    if (current == null) return const SizedBox.shrink();
    // Tracks the Rx values read by the builder.
    return RxInterface.notifyChildren(_observer, () => widget.builder(current));
  }
}

/// BuildContext extensions to reach the controllers.
extension GetXControllerExtensions on BuildContext {
  /// Finds a controller, without rebuilding this widget.
  T find<T extends GetXController>({String? tag}) {
    return GetInstance().find<T>(tag: tag);
  }

  /// Finds a controller and returns null when it is not registered, instead of
  /// throwing.
  T? findOrNull<T extends GetXController>({String? tag}) {
    final instance = GetInstance();
    if (!instance.isRegistered<T>(tag: tag)) return null;
    return instance.find<T>(tag: tag);
  }

  /// Whether a controller of this type is registered.
  bool isControllerRegistered<T extends GetXController>({String? tag}) {
    return GetInstance().isRegistered<T>(tag: tag);
  }

  /// Shows a simple Material [SnackBar].
  void showSnackbar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Pushes a plain [Widget] on the nearest [Navigator].
  Future<T?> push<T>(Widget page) {
    return Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => page));
  }

  /// Pops the nearest [Navigator], with an optional [result].
  void pop<T>([T? result]) {
    Navigator.of(this).pop<T>(result);
  }
}

/// Watches an explicit list of reactive values and rebuilds [builder].
///
/// Prefer `Obx` when the values are read inside the builder: it needs no list.
class MultiObx extends StatefulWidget {
  final Widget Function() builder;
  final List<RxInterface> observables;

  const MultiObx({super.key, required this.builder, required this.observables});

  @override
  MultiObxState createState() => MultiObxState();
}

class MultiObxState extends State<MultiObx> {
  final List<StreamSubscription> _subscriptions = <StreamSubscription>[];

  @override
  void initState() {
    super.initState();
    for (final observable in widget.observables) {
      _subscriptions.add(
        observable.listen((_) {
          if (mounted) setState(() {});
        }),
      );
    }
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder();
}
