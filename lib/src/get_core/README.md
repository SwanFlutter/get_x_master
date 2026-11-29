# GetX Master Core

The core is deliberately tiny: it is the `Get` entry point plus everything
re-exported from the pure-Dart reactive core, `getxm_rx`.

## What lives here

| File | Responsibility |
|------|----------------|
| `src/get_main.dart` | `Get` itself: a `_GetImpl extends GetInterface` that adds the two Flutter-only members the router needs, `routerDelegate` and `routeInformationParser`. |
| `src/flutter_engine.dart` | `Engine.instance`, a thin wrapper over `WidgetsFlutterBinding.ensureInitialized()`. |
| `get_core.dart` | The barrel: `export 'package:getxm_rx/getxm_rx.dart' hide Get;` plus the two files above. |

Everything else - `GetInterface`, `SmartManagement`, the log plumbing, the shared
typedefs, all `Rx` types, the synchronous `GetStream` / `MiniStream` and the
workers (`ever`, `once`, `debounce`, `interval`, `Workers`) - comes from
`getxm_rx`.

## Why the reactive core is a separate package

`getxm_rx` has no Flutter dependency, so the state layer can be tested,
benchmarked and reused from pure Dart, and it is the single owner of the stream
implementation. Because `get_x_master` re-exports it instead of keeping a copy,
an `Obx` in an app and an `Obx` inside the framework read one and the same
`RxInterface` - there is no second `GetStream` to keep in sync.

`Get` is the one deliberate exception to that split: the Flutter layer declares
its own `Get`, so `hide Get` is applied on the re-export. If you import
`getxm_rx` and `get_x_master` in the same file, hide `Get` from the pure-Dart
import:

```dart
import 'package:getxm_rx/getxm_rx.dart' hide Get;
import 'package:get_x_master/get_x_master.dart';
```

## Wiring done by the Flutter `Get`

`_GetImpl` performs two pieces of Flutter-specific wiring once, when `Get` is
first touched:

- `isLogEnable` follows `kDebugMode` instead of the product-mode flag, so profile
  builds stay quiet.
- `RxLogger.logger` points at `Get.log`, which is how worker diagnostics reach
  `Get.log` and `GetMaterialApp(logWriterCallback: ...)` instead of plain
  `print`.

## Module guides

| Module | Guide |
|--------|-------|
| Injection, Bindings, lifecycle | `../get_instance/README.md` |
| State management, `GetBuilder`, `Obx`, views | `../get_state_manager/README.md` |
| Routing, middlewares, snackbars, dialogs | `../get_navigation/README.md` |
| HTTP and sockets | `../get_connect/README.md` |
| Responsive system | `../responsive/README.md` |
| `GetUtils`, extensions, platform | `../get_utils/README.md` |