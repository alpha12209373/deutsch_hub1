import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'learning_station.dart';
import 'welcome.dart';
import 'theme_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: appThemeMode,
    builder: (context, mode, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Deutsch Pro',
      themeMode: mode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF5F8FF),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3978F6), brightness: Brightness.light, surface: Colors.white),
        appBarTheme: const AppBarTheme(foregroundColor: Color(0xFF172B4D), elevation: 0),
        cardTheme: const CardThemeData(color: Colors.white, surfaceTintColor: Colors.transparent),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF69A0FF), brightness: Brightness.dark),
        cardTheme: const CardThemeData(surfaceTintColor: Colors.transparent),
      ),
      builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w!),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (c, s) => s.connectionState == ConnectionState.waiting
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : s.data == null ? const Welcome() : const LearningStation(),
      ),
    ),
  );
}
