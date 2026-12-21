import 'package:get_x_master/get_x_master.dart';

/// Compile-safe routing: the route key is the widget class, not a string.
///
/// Run with:
/// ```sh
/// flutter run -t lib/typed_routes_example.dart
/// ```
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TypedRoutesApp());
}

class TypedRoutesApp extends StatelessWidget {
  const TypedRoutesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Typed routes',
      debugShowCheckedModeBanner: false,
      initialRoute: '/home',
      getPages: [
        // The route name is derived from the class name:
        // HomePage -> /home, ForgotPasswordPage -> /forgot-password.
        GetPage.typed(HomePage.new),
        GetPage.typed(ForgotPasswordPage.new),
        // An explicit path is only needed for deep links / URLs.
        GetPage.typed(UserProfilePage.new, path: '/users/:id'),
      ],
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            const Text('A typo in the class name is a compile error.'),
            ElevatedButton(
              // Old: Get.toNamed('/forgot-password', arguments: 'admin');
              onPressed: () => Get.toNamed(
                ForgotPasswordPage,
                arguments: 'admin',
              ),
              child: const Text('Forgot password'),
            ),
            ElevatedButton(
              onPressed: () => Get.toNamed(UserProfilePage, parameters: {
                'id': '42',
              }),
              child: const Text('User profile (deep link style)'),
            ),
          ],
        ),
      ),
    );
  }
}

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    final role = Get.arguments;
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot password')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text('Selected role: ${role ?? '-'}'),
            Text('Current route: ${Get.currentRoute}'),
            ElevatedButton(
              onPressed: () => Get.offNamed(HomePage),
              child: const Text('offNamed(HomePage)'),
            ),
          ],
        ),
      ),
    );
  }
}

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User profile')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text('id = ${Get.parameters['id']}'),
            ElevatedButton(
              onPressed: () => Get.offAllNamed(HomePage),
              child: const Text('offAllNamed(HomePage)'),
            ),
          ],
        ),
      ),
    );
  }
}
