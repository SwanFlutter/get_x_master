// ignore_for_file: prefer_conditional_assignment

import 'dart:async';
import 'dart:collection';
import 'dart:math';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

import '../../../../get_x_master.dart';

/// Controller for managing and displaying GetSnack bars.
///
/// This class handles the queuing, display, and dismissal of snack bars
/// using the GetX library. It ensures that only one snack bar is shown
/// at a time and manages animations and transitions.
class SnackBarController {
  // Static queue to manage the order of snack bars.
  static final _snackBarQueue = _SnackBarQueue();

  /// Returns `true` if a snack bar is currently being shown.
  static bool get isSnackBarBeingShown => _snackBarQueue._isJobInProgress;

  /// Key for accessing the state of the GetSnackBar widget.
  final key = GlobalKey<GetSnackBarState>();

  /// Animation for the backdrop blur effect.
  late Animation<double> _filterBlurAnimation;

  /// Animation for the backdrop color overlay.
  late Animation<Color?> _filterColorAnimation;

  /// The GetSnackBar widget to be displayed.
  final GetSnackBar snackbar;

  /// Completer to signal when the snackbar transition is complete.
  final _transitionCompleter = Completer();

  /// Callback for snackbar status changes (OPENING, OPEN, CLOSING, CLOSED).
  late SnackbarStatusCallback? _snackbarStatus;

  /// Initial alignment of the snackbar during animation.
  late final Alignment? _initialAlignment;

  /// Final alignment of the snackbar during animation.
  late final Alignment? _endAlignment;

  /// Flag to indicate if the snackbar was dismissed by a tap.
  bool _onTappedDismiss = false;

  /// Timer to automatically dismiss the snackbar after a duration.
  Timer? _timer;

  /// The animation that drives the route's transition and the previous route's forward transition.
  late final Animation<Alignment> _animation;

  /// The animation controller that the route uses to drive the transitions.
  ///
  /// The animation itself is exposed by the [animation] property.
  late final AnimationController _controller;

  /// Current status of the snackbar.
  SnackbarStatus? _currentStatus;

  /// List of overlay entries used to display the snackbar.
  final _overlayEntries = <OverlayEntry>[];

  /// The overlay state where the snackbar is inserted.
  OverlayState? _overlayState;

  /// Constructor for the SnackbarController.
  SnackBarController(this.snackbar);

  /// Returns a future that completes when the snackbar transition is complete.
  Future<void> get future => _transitionCompleter.future;

  /// Closes the snackbar with or without animation.
  ///
  /// [withAnimations]: If true, plays the closing animation; otherwise,
  /// removes the snackbar immediately.
  Future<void> close({bool withAnimations = true}) {
    if (!withAnimations) {
      _removeOverlay();
    } else {
      _removeEntry();
    }
    return future;
  }

  /// Adds the GetSnackbar to a view queue. Only one GetSnackbar will be
  /// displayed at a time.
  ///
  /// Returns a future that completes when the snackbar disappears.
  Future<void> show() {
    return _snackBarQueue._addJob(this);
  }

  /// Cancels the timer that automatically dismisses the snackbar.
  void _cancelTimer() {
    if (_timer != null && _timer!.isActive) {
      _timer!.cancel();
    }
  }

  /// Configures the alignment of the snackbar based on its [SnackPosition].
  void _configureAlignment(SnackPosition snackPosition) {
    switch (snackbar.snackPosition) {
      case SnackPosition.top:
        _initialAlignment = const Alignment(-1.0, -2.0);
        _endAlignment = const Alignment(-1.0, -1.0);
        break;
      case SnackPosition.bottom:
        _initialAlignment = const Alignment(-1.0, 2.0);
        _endAlignment = const Alignment(-1.0, 1.0);
        break;
    }
  }

  /// Configures the overlay entries and inserts them into the overlay.
  void _configureOverlay() {
    BuildContext? overlayCtx = Get.overlayContext;

    // Fallback: try to get context from navigator key
    overlayCtx ??= Get.key.currentContext;

    if (overlayCtx == null) {
      throw Exception(
        'GetX overlay context is not available. Make sure you are using GetMaterialApp and the widget tree is fully built.',
      );
    }

    // Try to get overlay using rootNavigator to ensure we get the root overlay
    OverlayState? overlay;
    try {
      final navigator = Navigator.of(overlayCtx, rootNavigator: true);
      overlay = navigator.overlay;
    } catch (e) {
      // If Navigator.of fails, try Overlay.maybeOf
      overlay = Overlay.maybeOf(overlayCtx, rootOverlay: true);
    }

    if (overlay == null) {
      throw Exception(
        'No Overlay widget found. Make sure you are using GetMaterialApp or MaterialApp with a Navigator.',
      );
    }

    _overlayState = overlay;
    _overlayEntries.clear();
    _overlayEntries.addAll(_createOverlayEntries(_getBodyWidget()));
    _overlayState!.insertAll(_overlayEntries);
    _configureSnackBarDisplay();
  }

  /// Sets up the snackbar display, including animations and timer.
  void _configureSnackBarDisplay() {
    assert(
      !_transitionCompleter.isCompleted,
      'Cannot configure a snackbar after disposing it.',
    );
    _controller = _createAnimationController();
    _configureAlignment(snackbar.snackPosition);
    _snackbarStatus = snackbar.snackbarStatus;
    _filterBlurAnimation = _createBlurFilterAnimation();
    _filterColorAnimation = _createColorOverlayColor();
    _animation = _createAnimation();
    _animation.addStatusListener(_handleStatusChanged);
    _configureTimer();
    _controller.forward();
  }

  /// Configures the timer to automatically dismiss the snackbar.
  void _configureTimer() {
    if (snackbar.duration != null) {
      if (_timer != null && _timer!.isActive) {
        _timer!.cancel();
      }
      _timer = Timer(snackbar.duration!, _removeEntry);
    } else {
      if (_timer != null) {
        _timer!.cancel();
      }
    }
  }

  /// Creates the animation for the snackbar's entry and exit transitions.
  Animation<Alignment> _createAnimation() {
    assert(
      !_transitionCompleter.isCompleted,
      'Cannot create a animation from a disposed snackbar',
    );
    return AlignmentTween(begin: _initialAlignment, end: _endAlignment).animate(
      CurvedAnimation(
        parent: _controller,
        curve: snackbar.forwardAnimationCurve,
        reverseCurve: snackbar.reverseAnimationCurve,
      ),
    );
  }

  /// Creates the animation controller for the snackbar transitions.
  AnimationController _createAnimationController() {
    assert(
      !_transitionCompleter.isCompleted,
      'Cannot create a animationController from a disposed snackbar',
    );
    assert(snackbar.animationDuration >= Duration.zero);
    return AnimationController(
      duration: snackbar.animationDuration,
      debugLabel: '$runtimeType',
      vsync: _overlayState!,
    );
  }

  /// Creates the animation for the backdrop blur effect.
  Animation<double> _createBlurFilterAnimation() {
    return Tween(begin: 0.0, end: snackbar.overlayBlur).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeInOutCirc),
      ),
    );
  }

  /// Creates the animation for the backdrop color overlay.
  Animation<Color?> _createColorOverlayColor() {
    return ColorTween(
      begin: const Color(0x00000000),
      end: snackbar.overlayColor,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeInOutCirc),
      ),
    );
  }

  /// Creates the overlay entries for the snackbar.
  ///
  /// [child]: The main content of the snackbar.
  Iterable<OverlayEntry> _createOverlayEntries(Widget child) {
    return <OverlayEntry>[
      // Overlay entry for the backdrop blur and color filter.
      if (snackbar.overlayBlur > 0.0) ...[
        OverlayEntry(
          builder: (context) => GestureDetector(
            onTap: () {
              // If the snackbar is dismissible and hasn't already been tapped,
              // close it on tap.
              if (snackbar.isDismissible && !_onTappedDismiss) {
                _onTappedDismiss = true;
                close();
              }
            },
            child: AnimatedBuilder(
              animation: _filterBlurAnimation,
              builder: (context, child) {
                return BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: max(0.001, _filterBlurAnimation.value),
                    sigmaY: max(0.001, _filterBlurAnimation.value),
                  ),
                  child: Container(
                    constraints: const BoxConstraints.expand(),
                    color: _filterColorAnimation.value,
                  ),
                );
              },
            ),
          ),
          maintainState: false,
          opaque: false,
        ),
      ],
      // Overlay entry for the snackbar content.
      OverlayEntry(
        builder: (context) => Semantics(
          focused: false,
          container: true,
          explicitChildNodes: true,
          child: AlignTransition(
            alignment: _animation,
            child: snackbar.isDismissible
                ? _getDismissibleSnack(child)
                : _getSnackbarContainer(child),
          ),
        ),
        maintainState: false,
        opaque: false,
      ),
    ];
  }

  /// Builds the main content of the snackbar.
  Widget _getBodyWidget() {
    return Builder(
      builder: (_) {
        return GestureDetector(
          onTap: snackbar.onTap != null
              ? () => snackbar.onTap?.call(snackbar)
              : null,
          child: snackbar,
        );
      },
    );
  }

  /// Gets the default dismiss direction based on the snackbar position.
  DismissDirection _getDefaultDismissDirection() {
    if (snackbar.snackPosition == SnackPosition.top) {
      return DismissDirection.up;
    }
    return DismissDirection.down;
  }

  /// Wraps the snackbar content with a [Dismissible] widget.
  Widget _getDismissibleSnack(Widget child) {
    return Dismissible(
      direction: snackbar.dismissDirection ?? _getDefaultDismissDirection(),
      resizeDuration: null,
      confirmDismiss: (_) {
        // Prevent dismissal while the snackbar is opening or closing.
        if (_currentStatus == SnackbarStatus.opening ||
            _currentStatus == SnackbarStatus.closing) {
          return Future.value(false);
        }
        return Future.value(true);
      },
      key: const Key('dismissible'),
      onDismissed: (_) => _removeOverlay(),
      child: _getSnackbarContainer(child),
    );
  }

  /// Returns the container for the snackbar content.
  Widget _getSnackbarContainer(Widget child) {
    return Container(margin: snackbar.margin, child: child);
  }

  /// Handles animation status changes.
  void _handleStatusChanged(AnimationStatus status) {
    switch (status) {
      case AnimationStatus.completed:
        _currentStatus = SnackbarStatus.open;
        _snackbarStatus?.call(_currentStatus);
        if (_overlayEntries.isNotEmpty) _overlayEntries.first.opaque = false;
        break;
      case AnimationStatus.forward:
        _currentStatus = SnackbarStatus.opening;
        _snackbarStatus?.call(_currentStatus);
        break;
      case AnimationStatus.reverse:
        _currentStatus = SnackbarStatus.closing;
        _snackbarStatus?.call(_currentStatus);
        if (_overlayEntries.isNotEmpty) _overlayEntries.first.opaque = false;
        break;
      case AnimationStatus.dismissed:
        _removeOverlay();
        break;
    }
  }

  /// Removes the snackbar entry, triggering the closing animation.
  void _removeEntry() {
    if (_transitionCompleter.isCompleted ||
        _currentStatus == SnackbarStatus.closing) {
      return;
    }
    _cancelTimer();
    if (_overlayEntries.isEmpty ||
        _controller.value == _controller.lowerBound) {
      _removeOverlay();
    } else {
      _controller.reverse();
    }
  }

  /// Removes the snackbar overlay and disposes the animation controller.
  void _removeOverlay() {
    if (_transitionCompleter.isCompleted) return;
    _cancelTimer();
    final wasShown = _overlayEntries.isNotEmpty;
    if (wasShown) {
      for (final element in _overlayEntries) {
        element.remove();
        element.dispose();
      }
      _controller.dispose();
      _overlayEntries.clear();
    }
    _currentStatus = SnackbarStatus.closed;
    _transitionCompleter.complete();
    if (wasShown) _snackbarStatus?.call(_currentStatus);
  }

  /// Shows the snackbar by configuring the overlay and returning the future.
  Future<void> _show() {
    void showOnOverlay() {
      if (_transitionCompleter.isCompleted) return;
      try {
        _configureOverlay();
      } catch (error, stack) {
        if (!_transitionCompleter.isCompleted) {
          _transitionCompleter.completeError(error, stack);
        }
      }
    }

    if (Get.overlayContext != null || Get.key.currentContext != null) {
      showOnOverlay();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) => showOnOverlay());
    }
    return future;
  }

  /// Cancels all pending snackbars.
  static void cancelAllSnackbars() {
    _snackBarQueue._cancelAllJobs();
  }

  /// Closes the currently displayed snackbar.
  static Future<void> closeCurrentSnackbar() async {
    await _snackBarQueue._closeCurrentJob();
  }
}

/// A queue for managing the display of snackbars.
class _SnackBarQueue {
  final _pending = Queue<SnackBarController>();
  SnackBarController? _currentSnackbar;

  /// Returns true if there is a snackbar being displayed or in the queue.
  bool get _isJobInProgress => _currentSnackbar != null || _pending.isNotEmpty;

  /// Adds a snackbar to the queue and displays it.
  Future<void> _addJob(SnackBarController job) {
    if (!job._transitionCompleter.isCompleted &&
        !identical(_currentSnackbar, job) &&
        !_pending.contains(job)) {
      _pending.addLast(job);
      _showNext();
    }
    return job.future;
  }

  void _showNext() {
    if (_currentSnackbar != null) return;
    while (_pending.isNotEmpty) {
      final next = _pending.removeFirst();
      if (next._transitionCompleter.isCompleted) continue;
      _currentSnackbar = next;
      void advance() {
        _currentSnackbar = null;
        _showNext();
      }

      unawaited(
        next._show().then<void>(
          (_) => advance(),
          onError: (Object error, StackTrace stack) => advance(),
        ),
      );
      return;
    }
  }

  /// Cancels pending snackbars before closing the current one.
  void _cancelAllJobs() {
    while (_pending.isNotEmpty) {
      unawaited(_pending.removeFirst().close(withAnimations: false));
    }
    unawaited(_currentSnackbar?.close());
  }

  /// Closes the currently displayed snackbar.
  Future<void> _closeCurrentJob() async {
    if (_currentSnackbar == null) return;
    await _currentSnackbar!.close();
  }
}
