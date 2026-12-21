import 'package:flutter_test/flutter_test.dart';
import 'package:get_x_master/get_x_master.dart';
import 'package:get_x_master/src/get_navigation/src/root/parse_route.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Text('home', textDirection: TextDirection.ltr));
}

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Text('forgot', textDirection: TextDirection.ltr));
}

class UnknownPage extends StatelessWidget {
  const UnknownPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Text('unknown', textDirection: TextDirection.ltr));
}

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Text(
      'profile ${Get.parameters['id']}',
      textDirection: TextDirection.ltr,
    ),
  );
}

class DuplicatedPage extends StatelessWidget {
  const DuplicatedPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Text('dup', textDirection: TextDirection.ltr));
}

class LoopingMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) => const RouteSettings(name: '/loop');
}

void main() {
  tearDown(Get.reset);

  group('route name derivation', () {
    test('drops the class suffix and kebab-cases the rest', () {
      expect(
        TypedRouteRegistry.routeNameFromClassName('ForgotPasswordPage'),
        '/forgot-password',
      );
      expect(TypedRouteRegistry.routeNameFromClassName('HomePage'), '/home');
      expect(
        TypedRouteRegistry.routeNameFromClassName('LoginScreen'),
        '/login',
      );
      expect(
        TypedRouteRegistry.routeNameFromClassName('ProfileView'),
        '/profile',
      );
      expect(
        TypedRouteRegistry.routeNameFromClassName('HTTPErrorScreen'),
        '/http-error',
      );
    });

    test('is used by GetPage.typed when no path is given', () {
      final page = GetPage.typed(ForgotPasswordPage.new);
      expect(page.name, '/forgot-password');
      expect(page.pageType, ForgotPasswordPage);
    });

    test('an explicit type argument works too', () {
      final page = GetPage.typed<ForgotPasswordPage>(
        () => const ForgotPasswordPage(),
      );
      expect(page.name, '/forgot-password');
      expect(page.pageType, ForgotPasswordPage);
    });

    test('an explicit path wins', () {
      final page = GetPage.typed(ForgotPasswordPage.new, path: '/reset');
      expect(page.name, '/reset');
    });
  });

  group('typed navigation', () {
    Future<void> pumpApp(WidgetTester tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/home',
          getPages: [
            GetPage.typed(HomePage.new),
            GetPage.typed(ForgotPasswordPage.new),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('navigates with the widget class', (tester) async {
      await pumpApp(tester);

      Get.toNamed(ForgotPasswordPage, arguments: 'admin');
      await tester.pumpAndSettle();

      expect(find.text('forgot'), findsOneWidget);
      expect(Get.arguments, 'admin');
      expect(Get.currentRoute, '/forgot-password');
    });

    testWidgets('offNamed and offAllNamed accept the widget class', (
      tester,
    ) async {
      await pumpApp(tester);

      Get.offNamed(ForgotPasswordPage);
      await tester.pumpAndSettle();
      expect(find.text('forgot'), findsOneWidget);

      Get.offAllNamed(HomePage);
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('the deprecated string form still works', (tester) async {
      await pumpApp(tester);

      Get.toNamed('/forgot-password');
      await tester.pumpAndSettle();

      expect(find.text('forgot'), findsOneWidget);
    });

    testWidgets('path placeholders are filled from parameters', (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/home',
          getPages: [
            GetPage.typed(HomePage.new),
            GetPage.typed(UserProfilePage.new, path: '/users/:id'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      Get.toNamed(UserProfilePage, parameters: {'id': '42'});
      await tester.pumpAndSettle();

      expect(find.text('profile 42'), findsOneWidget);
      expect(Get.parameters['id'], '42');
    });

    testWidgets('an unregistered class throws a readable error', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(
        () => Get.toNamed(UnknownPage),
        throwsA(
          isA<GetRouteNotFoundException>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('UnknownPage'),
              contains('ForgotPasswordPage'),
              contains('GetPage.typed'),
            ),
          ),
        ),
      );
    });

    test('a class can only own one route', () {
      final tree = ParseRouteTree(routes: <GetPage>[]);
      tree.addRoute(GetPage.typed(DuplicatedPage.new, path: '/a'));

      expect(
        () => tree.addRoute(GetPage.typed(DuplicatedPage.new, path: '/b')),
        throwsA(isA<GetRouteConflictException>()),
      );
    });
  });

  group('bug fixes', () {
    test('an unknown string route reports the registered routes', () {
      Get.addPages([
        GetPage(name: '/home', page: () => const HomePage()),
        GetPage(
          name: '/forgot-password',
          page: () => const ForgotPasswordPage(),
        ),
      ]);

      expect(
        () => PageRedirect(
          settings: const RouteSettings(name: '/forgot-passwrod'),
        ).page(),
        throwsA(
          isA<GetRouteNotFoundException>().having(
            (e) => e.suggestion,
            'suggestion',
            '/forgot-password',
          ),
        ),
      );
    });

    test('a path longer than the matched route does not crash', () {
      final tree = ParseRouteTree(routes: <GetPage>[]);
      tree.addRoute(GetPage(name: '/city/:name', page: Container.new));

      final match = tree.matchRoute('/city/rome/extra');

      expect(match.route, isNotNull);
      expect(match.parameters['name'], 'rome');
    });

    test('replaceParameters actually replaces the parameters', () {
      final tree = ParseRouteTree(routes: <GetPage>[]);
      tree.addRoute(GetPage(name: '/user/:id', page: Container.new));

      final decoder = tree.matchRoute('/user/1');
      expect(decoder.route!.parameters!['id'], '1');

      decoder.replaceParameters({'id': '456'});

      expect(decoder.route!.parameters!['id'], '456');
    });

    test('a middleware redirect loop is stopped', () {
      Get.addPages([
        GetPage(
          name: '/loop',
          page: () => const HomePage(),
          middlewares: [LoopingMiddleware()],
        ),
      ]);

      expect(
        () => PageRedirect(settings: const RouteSettings(name: '/loop')).page(),
        throwsA(isA<StateError>()),
      );
    });

    test('a route pushed without a name does not crash', () {
      Get.addPages([GetPage(name: '/home', page: () => const HomePage())]);

      final redirect = PageRedirect(settings: const RouteSettings());

      expect(redirect.needRecheck(), isFalse);
      expect(redirect.isUnknown, isTrue);
    });
  });
}
