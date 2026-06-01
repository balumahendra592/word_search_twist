import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/ad_manager.dart';
import 'services/game_storage.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await GameStorage.init();
  await AdManager.initialize();
  runApp(const WordSearchTwistApp());
}

class WordSearchTwistApp extends StatelessWidget {
  const WordSearchTwistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Word Search Twist',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const SplashScreen(),
    );
  }
}
