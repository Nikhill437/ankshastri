import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:respix/respix.dart';
import 'core/locator.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Poppins is bundled as an asset, so never block startup on a network fetch.
  GoogleFonts.config.allowRuntimeFetching = false;

  // Networking + token storage (SharedPreferences) must be ready before runApp.
  await Locator.init();

  runApp(const AnkshastryApp());
}

class AnkshastryApp extends StatelessWidget {
  const AnkshastryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveConfig(
      // The whole app was designed against a 375x812 (iPhone-class) canvas;
      // every screen's fixed sizes assume this. Tablet/desktop design sizes
      // can be added here once those layouts actually exist.
      designSize: const Size(375, 812),
      child: MaterialApp(
        title: 'Ankshastry',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        scrollBehavior: const AppScrollBehavior(),
        home: const SplashScreen(),
      ),
    );
  }
}
