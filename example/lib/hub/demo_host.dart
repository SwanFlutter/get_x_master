import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:get_x_master/get_x_master.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_entry.dart';
import 'hub_settings.dart';

/// Wraps a demo so it works no matter which app shell (GetMaterialApp or
/// GetCupertinoApp) is running and which design system the demo uses.
///
/// - Material demos inside the Cupertino shell get a Theme, a
///   ScaffoldMessenger and a transparent Material ancestor.
/// - Cupertino demos get default text styling from the active Cupertino theme.
class DemoHost extends StatelessWidget {
  const DemoHost({super.key, required this.style, required this.child});

  const DemoHost.cupertino({super.key, required this.child})
      : style = DemoStyle.cupertino;

  final DemoStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (style == DemoStyle.cupertino) {
      // CupertinoTheme alone does not replace MaterialApp's fallback text style.
      return DefaultTextStyle(
        style: CupertinoTheme.of(context).textTheme.textStyle,
        child: child,
      );
    }

    final settings = Get.find<HubSettings>();

    if (settings.cupertinoShell.value) {
      return Theme(
        data: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        ),
        child: ScaffoldMessenger(
          child: Material(type: MaterialType.transparency, child: child),
        ),
      );
    }

    return child;
  }
}
