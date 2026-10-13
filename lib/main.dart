import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/locator.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Poppins is bundled as an asset, so never block startup on a network fetch.
  GoogleFonts.config.allowRuntimeFetching = false;

  // Networking + token storage (SharedPreferences) must be ready before runApp.
  await Locator.init();

  // Powers the "Download" report action — hands files to the OS's native
  // Download Manager instead of us managing files/permissions by hand.
  await FlutterDownloader.initialize(debug: kDebugMode);

  runApp(const AnkshastryApp());
}

class AnkshastryApp extends StatelessWidget {
  const AnkshastryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ankshastry',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      scrollBehavior: const AppScrollBehavior(),
      home: const SplashScreen(),
    );
  }
}
