import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show OffsetLayer, RenderRepaintBoundary;
import 'package:material_ui/material_ui.dart';

import '../routes/circular_reveal_clipper.dart';

/// The animation played by [GetMaterialApp] when the application theme changes.
///
/// The default value is [ThemeTransition.none], which keeps the plain
/// (instant) theme switching of Flutter.
///
/// Example:
/// ```dart
/// GetMaterialApp(
///   theme: lightTheme,
///   darkTheme: darkTheme,
///   themeMode: ThemeMode.system,
///   themeTransition: ThemeTransition.circularReveal,
///   themeTransitionDuration: const Duration(milliseconds: 700),
///   themeTransitionOrigin: ThemeTransitionOrigin.topRight,
///   home: const HomePage(),
/// );
/// ```
enum ThemeTransition {
  /// No animation: the new theme is applied instantly (default).
  none,

  /// The previous theme fades out.
  fade,

  /// A circle grows from the origin and reveals the new theme.
  circularReveal,

  /// The previous theme slides away to the left.
  slideLeft,

  /// The previous theme slides away to the right.
  slideRight,

  /// The previous theme slides away to the top.
  slideUp,

  /// The previous theme slides away to the bottom.
  slideDown,

  /// The previous theme scales down while fading out.
  scale,

  /// The previous theme blurs and fades out.
  blur,

  /// A curtain wipe reveals the new theme from the left edge.
  wipe,
}

/// The point [ThemeTransition.circularReveal] starts growing from.
///
/// Ready-made origins, so apps never have to list them by hand.
///
/// Example:
/// ```dart
/// GetMaterialApp(
///   themeTransition: ThemeTransition.circularReveal,
///   themeTransitionOrigin: ThemeTransitionOrigin.topRight,
///   home: const HomePage(),
/// );
/// ```
enum ThemeTransitionOrigin {
  center(Alignment.center),
  topLeft(Alignment.topLeft),
  topRight(Alignment.topRight),
  bottomLeft(Alignment.bottomLeft),
  bottomRight(Alignment.bottomRight);

  const ThemeTransitionOrigin(this.alignment);

  /// The alignment this origin points to.
  final Alignment alignment;
}

/// Plays a [ThemeTransition] over the whole application whenever the theme
/// changes.
///
/// The previous frame of the application is captured and painted above the new
/// theme, then animated away, so the transition never affects the live widget
/// tree (routes, controllers and animations keep running underneath).
class GetThemeTransition extends StatefulWidget {
  /// Creates the transition wrapper used by [GetMaterialApp].
  const GetThemeTransition({
    super.key,
    required this.child,
    required this.theme,
    required this.darkTheme,
    required this.themeMode,
    this.transition = ThemeTransition.fade,
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeInOutCubic,
    this.origin = ThemeTransitionOrigin.center,
  });

  /// The application (usually a `MaterialApp`).
  final Widget child;

  /// The light theme of the application.
  final ThemeData? theme;

  /// The dark theme of the application.
  final ThemeData? darkTheme;

  /// The active theme mode of the application.
  final ThemeMode themeMode;

  /// The animation played when the theme changes.
  final ThemeTransition transition;

  /// How long the transition lasts.
  final Duration duration;

  /// The curve of the transition.
  final Curve curve;

  /// Where [ThemeTransition.circularReveal] starts growing from.
  final ThemeTransitionOrigin origin;

  @override
  State<GetThemeTransition> createState() => _GetThemeTransitionState();
}

class _GetThemeTransitionState extends State<GetThemeTransition>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundaryKey = GlobalKey(debugLabel: 'GetThemeTransition');

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addStatusListener(_handleStatus);

  ui.Image? _snapshot;
  Size _size = Size.zero;

  @override
  void didUpdateWidget(covariant GetThemeTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;

    if (widget.transition == ThemeTransition.none) return;

    final themeChanged =
        widget.theme != oldWidget.theme ||
        widget.darkTheme != oldWidget.darkTheme ||
        widget.themeMode != oldWidget.themeMode;
    if (!themeChanged) return;

    _capture();
  }

  @override
  void dispose() {
    _controller.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  /// Grabs the frame that is still on screen (the previous theme) before the
  /// new theme is laid out and painted.
  void _capture() {
    final boundary = _boundaryKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) return;

    // The layer is read directly instead of calling
    // `RenderRepaintBoundary.toImageSync()`, which refuses to capture while the
    // render object is dirty: here the frame that is still on screen is exactly
    // the one that has to be captured.
    // ignore: invalid_use_of_protected_member
    final layer = boundary.layer;
    if (layer is! OffsetLayer || boundary.size.isEmpty) return;

    final ui.Image image;
    try {
      image = layer.toImageSync(
        Offset.zero & boundary.size,
        pixelRatio: View.of(context).devicePixelRatio,
      );
    } catch (_) {
      // Capturing is not available on this platform: keep the plain switch.
      return;
    }

    _snapshot?.dispose();
    _snapshot = image;
    _size = boundary.size;
    _controller.forward(from: 0);
  }

  void _handleStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;

    final image = _snapshot;
    if (image == null) return;

    setState(() => _snapshot = null);
    image.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;

    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.topLeft,
      children: <Widget>[
        RepaintBoundary(key: _boundaryKey, child: widget.child),
        if (snapshot != null)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => _buildOverlay(snapshot),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOverlay(ui.Image image) {
    final t = widget.curve.transform(_controller.value.clamp(0.0, 1.0));
    final picture = RawImage(image: image, fit: BoxFit.fill);
    final fade = (1 - t).clamp(0.0, 1.0);

    switch (widget.transition) {
      case ThemeTransition.none:
        return const SizedBox.shrink();

      case ThemeTransition.fade:
        return Opacity(opacity: fade, child: picture);

      case ThemeTransition.circularReveal:
        return ClipPath(
          clipper: _RevealHoleClipper(fraction: t, origin: widget.origin),
          child: picture,
        );

      case ThemeTransition.slideLeft:
        return Transform.translate(
          offset: Offset(-_size.width * t, 0),
          child: picture,
        );

      case ThemeTransition.slideRight:
        return Transform.translate(
          offset: Offset(_size.width * t, 0),
          child: picture,
        );

      case ThemeTransition.slideUp:
        return Transform.translate(
          offset: Offset(0, -_size.height * t),
          child: picture,
        );

      case ThemeTransition.slideDown:
        return Transform.translate(
          offset: Offset(0, _size.height * t),
          child: picture,
        );

      case ThemeTransition.scale:
        return Opacity(
          opacity: fade,
          child: Transform.scale(scale: 1 - (0.2 * t), child: picture),
        );

      case ThemeTransition.blur:
        return Opacity(
          opacity: fade,
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 24 * t, sigmaY: 24 * t),
            child: picture,
          ),
        );

      case ThemeTransition.wipe:
        return ClipRect(
          clipper: _WipeClipper(fraction: t),
          child: picture,
        );
    }
  }
}

/// Clips the old theme to everything outside of a growing circle, so the new
/// theme becomes visible inside it.
class _RevealHoleClipper extends CustomClipper<Path> {
  const _RevealHoleClipper({required this.fraction, required this.origin});

  final double fraction;
  final ThemeTransitionOrigin origin;

  @override
  Path getClip(Size size) {
    final center = origin.alignment.alongSize(size);
    final radius = CircularRevealClipper.calcMaxRadius(size, center) * fraction;

    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(covariant _RevealHoleClipper oldClipper) =>
      oldClipper.fraction != fraction || oldClipper.origin != origin;
}

/// Keeps the old theme only on the right side of a growing vertical edge.
class _WipeClipper extends CustomClipper<Rect> {
  const _WipeClipper({required this.fraction});

  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(size.width * fraction, 0, size.width, size.height);

  @override
  bool shouldReclip(covariant _WipeClipper oldClipper) =>
      oldClipper.fraction != fraction;
}
