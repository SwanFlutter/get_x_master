# Browser smoke test

Run these commands from `tool/web_smoke/`. The runner uses an installed Chrome
and serves the build plus HTTP and WebSocket fixtures on localhost.

```sh
python -m pip install aiohttp playwright
flutter pub get
flutter build web --no-web-resources-cdn --output build/web-js
python browser_smoke.py build/web-js
flutter build web --wasm --no-web-resources-cdn --output build/web-wasm
python browser_smoke.py build/web-wasm --wasm
```

Use `--chrome PATH` if Chrome is installed in a custom location. The Wasm run
checks that Chrome loaded `main.dart.wasm`, so a JavaScript fallback does not
count as a pass.

The smoke test covers reactive state, dependency injection across navigation,
dialogs, snackbars, HTTP JSON and raw bytes, empty responses, `Retry-After`,
request timeouts, and text and binary WebSocket messages. Browser hosting still
needs to satisfy CORS for cross-origin requests; TLS and certificates are
managed by the browser. The low-level `responseInterceptor` remains native
only; use GetConnect response modifiers to process the decoded web response.
