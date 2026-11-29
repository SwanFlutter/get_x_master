# get_x_master — examples

One app, every feature. Run it and open a demo from the list.

```
flutter pub get
flutter run
```

`flutter analyze` and `flutter test` are clean here, and
`flutter build web --no-deprecated-js-interop` produces a working web build.

## Layout

One file per section, grouped by domain:

```
lib/
  main.dart                              bootstrapApp() + runApp(const DemoApp())
  app/
    app.dart                             bootstrapApp(), the named GetPages and their Bindings
    app_shell.dart                       DemoApp: GetMaterialApp <-> GetCupertinoApp
    app_state.dart                       HubSettings (shell switch + checklist), permanent
    theme.dart                           ThemeController: theme + data loaded in onInit
  core/demo_repository.dart              fake async backend (no plugin needed)
  hub/hub_page.dart                      DemoCategory, DemoEntry, the registry, the list UI
  widgets/demo_widgets.dart              DemoScaffold, DemoSection, StateRow, DemoActions
  demos/
    reactive/rx_basics_demo.dart         Rx, lazy streams, Obx
    reactive/rx_collections_demo.dart    RxList, RxSet, RxMap
    reactive/workers_demo.dart           ever, once, debounce, Workers
    state/get_builder_demo.dart          update(), ids, filter, widget-owned controller
    state/state_mixin_demo.dart          RxStatus: loading / success / empty / error
    state/lifecycle_demo.dart            onInit, onReady, onClose, GetxService
    injection/di_demo.dart               put, lazyPut, smartLazyPut, permanent, tags, reload
    injection/theme_bootstrap_demo.dart  smartLazyPut(autoRemove: false) for theme + data
    navigation/routes_demo.dart          anonymous + named routes, results, arguments, Binding
    navigation/middleware_demo.dart      GetMiddleware.redirect + a session service
    responsive/responsive_demo.dart      isPhone/isTablet/isDesktop, GetResponsiveBuilder, wp/hp
    overlays/overlay_demo.dart           snackbar, defaultDialog, dialog, bottomSheet
    utils/validation_demo.dart           GetUtils, String extensions, national id
    network/network_demo.dart            GetConnect get/post, timeout, dispose()
    network/api_service_demo.dart        ApiService extends GetConnect, registered with Get.put
    cupertino/cupertino_demo.dart        CupertinoPageScaffold driven by the same GetBuilder
```

## What to notice

* **Flutter 3.50 imports.** Nothing imports `package:flutter/material.dart` or
  `package:flutter/cupertino.dart`: Material comes from `package:material_ui`
  and Cupertino from `package:cupertino_ui`, which is the decoupled layout of
  Flutter 3.50. The hub toolbar swaps the whole shell at runtime, so each demo
  can be checked under both design systems.
* **The reactive core is `getxm_rx`.** Every `Rx`, stream and worker in these
  examples is the one from the standalone core package, not a copy.
* **Theme and initial data.** `bootstrapApp()` registers the theme controller
  with `Get.smartLazyPut(() => ThemeController(...), autoRemove: false)`:
  permanent, so it survives navigation and is never rebuilt. Before this, a
  fenix registration silently rebuilt the controller and the loaded settings
  were lost. Open *Theme and initial data*, navigate away and back, and watch
  `controller built` stay at 1.
* **No third-party dependencies.** The example only uses the package itself,
  the two design packages and `intl`.
