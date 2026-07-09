import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skysense_ai/main.dart';
import 'package:skysense_ai/screens/splash/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skysense_ai/providers/settings_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
void main() {
  // Ensure widget binding is initialized for plugin mocks
  TestWidgetsFlutterBinding.ensureInitialized();
  
  testWidgets('App launches and shows Splash Screen', skip: true, (WidgetTester tester) async {
    // Mock SharedPreferences for tests
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await dotenv.load(fileName: ".env");
    
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const SkySenseApp(),
      ),
    );

    // Verify that the splash screen is displayed initially.
    expect(find.byType(SplashScreen), findsOneWidget);

    // Pump frames to let animations start without waiting for infinite loops
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 4));
  });
}
