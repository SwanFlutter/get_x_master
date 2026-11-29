# Smart Lazy Put and Smart Find Guide

`Get.smartLazyPut()` is the registration call you want most of the time, and the
one that used to be the hardest to get right for a theme or for data loaded at
startup. This guide describes the current behaviour; the implementation lives in
`lib/src/get_instance/src/get_instance.dart` and is covered by
`test/instance/smart_lazy_put_test.dart`.

## Get.smartLazyPut()

```dart
Get.smartLazyPut(
  () => MyController(),
  tag: null,
  fenix: null,          // defaults to Get.smartManagement == keepFactory
  permanent: false,
  autoRemove: true,
);
```

- Registers the builder **only** when nothing is registered for that type/tag
  yet, so calling it twice - or mixing it with `Get.put()` from somewhere else -
  is safe.
- It performs a single lookup. It no longer calls `isRegistered()` and then
  `isPrepared()`, which used to print
  `Instance "X" is not registered.` on the completely normal first call.
- `autoRemove: false` is shorthand for `permanent: true`.

### What each flag does

| Flag | Default | Behaviour |
|------|---------|-----------|
| `fenix` | `Get.smartManagement == SmartManagement.keepFactory` | Keeps the *factory* when the instance is deleted, so the next `find()` builds a **new** object. Handy for controllers that are cheap to recreate; useless for state you must keep. |
| `autoRemove` | `true` | `false` marks the instance permanent: SmartManagement, route disposal, `deleteAll()` and `GetBuilder.dispose()` all leave it alone. |
| `permanent` | `false` | The explicit spelling of `autoRemove: false`. |
| `tag` | `null` | Registers under a name so several instances of one type coexist. |

## The theme and bootstrap-data case

A theme controller owns state that must outlive every route:

```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.smartLazyPut(() => SettingsRepository(), autoRemove: false);
  Get.smartLazyPut(() => ThemeController(Get.find<SettingsRepository>()),
      autoRemove: false);
  runApp(const MyApp());
}
```

Because the registration is permanent:

- the instance is never linked to a route, so navigating does not ask for it,
- `deleteAll()` skips it without logging a refusal,
- a `GetBuilder<ThemeController>` that created it does **not** delete it on
  dispose, so no `has been marked as permanent` error appears on every back
  gesture.

Before this, `smartLazyPut()` had no way to express "never remove this". The
workaround - `Get.put(..., permanent: true)` - produced a `GetBuilder` that
fought the injector on every dispose, and using plain `smartLazyPut()` left the
controller registered with `fenix`, so it was silently rebuilt with fresh state
after navigation: the theme snapped back and loaded data was gone.

## Get.smartFind()

```dart
final controller = Get.smartFind<MyController>(tag: null);
```

`find()` plus the guarantee that the instance ends up initialized: if a factory
was prepared it starts it, if nothing is registered the call throws a `StateError`
that names the type, the tag and the registration methods that would fix it.
Use `isPrepared<T>()` when you want to know whether a lazy factory exists but
has not been started yet - it never logs.

## Common issues

**`"ThemeController" not found ...`** - nothing is registered at that point.
Register in `main()` with `autoRemove: false`, or in a `Bindings` for the route
that needs it.

**Theme changes but the widget does not rebuild** - `GetBuilder` only rebuilds on
`controller.update()`. For `Rx` values wrap the widget in `Obx`, or use
`GetBuilderObs` / `MultiObx`.

**State is lost after going back** - the instance was deleted by SmartManagement.
Register it with `autoRemove: false`, or set `Get.smartManagement =
SmartManagement.keepFactory` for the whole app.

**`Get.delete()` returns `false`** - the instance is permanent. Pass `force: true`
if that is really intended.

## Rules of thumb

1. `smartLazyPut(..., autoRemove: false)` for app-wide state: theme, locale,
   session, bootstrap data.
2. `smartLazyPut()` in a route `Binding` for that route's controller.
3. `Get.lazyPut(builder, fenix: true)` when the object is a disposable wrapper
   with no state worth keeping.
4. `Get.create(builder)` for a new object per `find()` (used with `GetWidget`).
5. Never mix `put` and `smartLazyPut` for the same type hoping one wins - the
   first registration wins, which is the point.

**Built with care for the GetX Master community.**