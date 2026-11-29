/// The core of the framework: the `Get` entry point plus everything re-exported
/// from the pure-Dart reactive core, `package:getxm_rx`.
///
/// Importing this library gives you [Get], [GetInterface], [SmartManagement],
/// the log plumbing, the shared typedefs, all the `Rx` types, the synchronous
/// streams and the workers — the very same classes the rest of `get_x_master`
/// is built on, so an `Obx` in your app and an `Obx` inside the framework read
/// one single stream implementation.
library;

export 'package:getxm_rx/getxm_rx.dart'
    hide
        // `get_x_master` provides its own `Get`, a superset of the core one: it
        // adds the Flutter-only routing hooks.
        Get;

export 'src/flutter_engine.dart';
export 'src/get_main.dart';
