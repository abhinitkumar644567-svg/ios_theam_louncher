import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme_engine/theme_controller.dart';
import 'features/home_screen/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // स्टेटस बार और नेविगेशन बार को फुल-स्क्रीन ट्रांसपेरेंट बनाने के लिए
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final themeController = ThemeController();
  await themeController.initialize();

  runApp(IosThemeLauncherApp(themeController: themeController));
}

class IosThemeLauncherApp extends StatelessWidget {
  final ThemeController themeController;

  const IosThemeLauncherApp({super.key, required this.themeController});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iOS 27 Launcher',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: IosHomeScreen(themeController: themeController),
    );
  }
}
