import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'home.dart';
import 'welcome.dart';
import 'theme_store.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.initialize();
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    try {
      final prefs = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      appThemeMode.value = prefs.data()?['darkMode'] == true ? ThemeMode.dark : ThemeMode.light;
    } catch (_) {}
  }
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext c) => ValueListenableBuilder<ThemeMode>(
        valueListenable: appThemeMode,
        builder: (context, mode, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'دردشة',
          themeMode: mode,
          theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2878F0), brightness: Brightness.light), scaffoldBackgroundColor: const Color(0xFFF5F8FC), useMaterial3: true),
          darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4B91F2), brightness: Brightness.dark), scaffoldBackgroundColor: const Color(0xFF101827), useMaterial3: true),
          builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w!),
          home: AnimatedSwitcher(duration: const Duration(milliseconds: 700), child: StreamBuilder<User?>(
            key: const ValueKey('gate'),
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (c, s) => s.connectionState == ConnectionState.waiting
                ? const Scaffold(body: Center(child: CircularProgressIndicator()))
                : s.data == null ? const Welcome() : const Home(),
          )),
        ),
      );
}
