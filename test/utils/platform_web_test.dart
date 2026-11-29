@TestOn('browser')
library;

import 'package:get_x_master/src/get_utils/src/platform/platform.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as web;

void main() {
  test('detects the browser and its host platform', () {
    expect(GetPlatform.isWeb, isTrue);
    expect(GetPlatform.isFuchsia, isFalse);
    expect(
      GetPlatform.isWindows,
      web.window.navigator.userAgent.contains('Windows NT'),
    );
    expect(
      GetPlatform.isDesktop,
      GetPlatform.isWindows || GetPlatform.isMacOS || GetPlatform.isLinux,
    );
  });
}
