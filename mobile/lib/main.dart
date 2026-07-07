import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'themes/theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/room_viewer_screen.dart';
import 'screens/paint_library_screen.dart';
import 'screens/wallpaper_library_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/ai_designer_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: const ColorVistaApp(),
    ),
  );
}

class ColorVistaApp extends StatelessWidget {
  const ColorVistaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ColorVista AI',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark, // Defaulting to premium Dark mode
      darkTheme: AppTheme.darkTheme,
      theme: AppTheme.lightTheme,
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/camera': (context) => const CameraScreen(),
        '/room_viewer': (context) => const RoomViewerScreen(),
        '/paint_library': (context) => const PaintLibraryScreen(),
        '/wallpaper_library': (context) => const WallpaperLibraryScreen(),
        '/calculator': (context) => const CalculatorScreen(),
        '/ai_designer': (context) => const AiDesignerScreen(),
      },
    );
  }
}
