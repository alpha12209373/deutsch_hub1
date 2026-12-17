import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

const ink = Color(0xFF17233D);
const muted = Color(0xFF77839B);
const paper = Color(0xFFF4F6FC);
const white = Color(0xFFFFFFFF);
const red = Color(0xFFE84B5A);
const gold = Color(0xFFFFC857);
const green = Color(0xFF287CBA);
const navy = Color(0xFF172D52);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyDun8E3GQrhVNFVXISvZ3vJxHqdNoQgrgY',
        appId: '1:1094083482631:android:ea815d8b0497aadb9106a2',
        messagingSenderId: '1094083482631',
        projectId: 'learnigerman',
        storageBucket: 'learnigerman.firebasestorage.app',
      ),
    );
    runApp(const DeutschWegApp());
  } catch (error) {
    runApp(StartupFailure(error: error.toString()));
  }
}

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: '1094083482631-m9mfes06thrn1iloin6njibfu1ject7m.apps.googleusercontent.com',
  );

  static Future<void> signIn() async {
    final account = await _googleSignIn.signIn();
    if (account == null) {
      throw FirebaseAuthException(code: 'sign-in-canceled', message: 'Sign in canceled.');
    }
    final authentication = await account.authentication;
    final idToken = authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-google-id-token',
        message: 'Google did not return an ID token.',
      );
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    await FirebaseAuth.instance.signInWithCredential(credential);
  }

  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    await _googleSignIn.signOut();
  }
}

class DeutschWegApp extends StatelessWidget {
  const DeutschWegApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DeutschWeg',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.light,
          surface: paper,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: paper,
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: white,
          indicatorColor: const Color(0xFFE5F2EE),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w800
                  : FontWeight.w500,
              color: states.contains(WidgetState.selected) ? green : muted,
            ),
          ),
        ),
      ),
      home: const IntroGate(),
    );
  }
}

class StartupFailure extends StatelessWidget {
  final String error;
  const StartupFailure({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: paper,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GermanFlag(size: 68),
                  const SizedBox(height: 20),
                  const Text(
                    'تعذّر تشغيل خدمات التطبيق',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink),
                  ),
                  const SizedBox(height: 10),
                  Text(error, textAlign: TextAlign.center, style: const TextStyle(color: muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class IntroGate extends StatefulWidget {
  const IntroGate({super.key});
  @override
  State<IntroGate> createState() => _IntroGateState();
}

class _IntroGateState extends State<IntroGate> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1700),
  )..forward();
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_controller.value);
        return Stack(
          children: [
            const AuthGate(),
            if (_controller.value < 1)
              Positioned.fill(
                child: Opacity(
                  opacity: 1 - Curves.easeIn.transform(_controller.value),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                        colors: [Color(0xFF101C3B), Color(0xFF263D70), Color(0xFF176C91)],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(right: -65, top: -75, child: _CircleDecoration(size: 250, color: const Color(0x20FFFFFF))),
                        Positioned(left: -70, bottom: -80, child: _CircleDecoration(size: 280, color: const Color(0x22FFC857))),
                        Center(
                          child: Transform.scale(
                            scale: .72 + .28 * t,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const GermanFlag(size: 82),
                                const SizedBox(height: 24),
                                const Text('DeutschWeg', style: TextStyle(color: white, fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: .3)),
                                const SizedBox(height: 10),
                                const Text('LERNEN · WACHSEN · ERREICHEN', style: TextStyle(color: Color(0xFFD7E5F7), fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 30),
                                SizedBox(width: 34, height: 3, child: ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: const LinearProgressIndicator(backgroundColor: Color(0x44FFFFFF), color: gold),
                                )),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen();
        }
        final user = snapshot.data;
        if (user == null) return const LoginScreen();
        return MainShell(user: user);
      },
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: paper,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GermanFlag(size: 62),
              SizedBox(height: 18),
              CircularProgressIndicator(color: green),
              SizedBox(height: 14),
              Text('DeutschWeg', style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 20)),
            ],
          ),
        ),
      ),
    );
  }
}

class GermanFlag extends StatelessWidget {
  final double size;
  const GermanFlag({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 1.38,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(size * .18),
        boxShadow: const [BoxShadow(color: Color(0x18000000), blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * .12),
        child: Column(
          children: [
            Expanded(child: Container(color: const Color(0xFF171717))),
            Expanded(child: Container(color: const Color(0xFFDD3434))),
            Expanded(child: Container(color: const Color(0xFFF2C94C))),
          ],
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;

  Future<void> _continueWithGoogle() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await GoogleAuthService.signIn();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل تسجيل الدخول: ${error.code}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('صار خطأ أثناء تسجيل الدخول. حاول مرة ثانية.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: paper,
        body: Stack(
          children: [
            Positioned(top: -95, right: -85, child: _CircleDecoration(size: 240, color: const Color(0x1D287CBA))),
            Positioned(top: 230, left: -105, child: _CircleDecoration(size: 220, color: const Color(0x18FFC857))),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 15, 22, 28),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight - 35),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          const GermanFlag(size: 34),
                          const SizedBox(width: 11),
                          const Text('DeutschWeg', style: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w900)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                            decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0xFFE4E9F4))),
                            child: const Text('DE  ·  AR', style: TextStyle(color: green, fontWeight: FontWeight.w900, fontSize: 11)),
                          ),
                        ]),
                        const SizedBox(height: 27),
                        Container(
                          height: 248,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topRight, end: Alignment.bottomLeft,
                              colors: [Color(0xFF18264D), Color(0xFF245C87), Color(0xFF16859A)],
                            ),
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: const [BoxShadow(color: Color(0x30213C72), blurRadius: 28, offset: Offset(0, 15))],
                          ),
                          child: Stack(children: [
                            Positioned(right: -42, top: -60, child: _CircleDecoration(size: 190, color: const Color(0x20FFFFFF))),
                            Positioned(left: -35, bottom: -95, child: _CircleDecoration(size: 210, color: const Color(0x26FFC857))),
                            Positioned(left: 24, top: 26, child: Transform.rotate(angle: -.13, child: const GermanFlag(size: 48))),
                            Positioned(right: 22, top: 22, child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(color: const Color(0x26FFFFFF), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0x33FFFFFF))),
                              child: const Text('DEUTSCH LERNEN', style: TextStyle(color: white, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
                            )),
                            const Positioned(right: 23, bottom: 27, left: 23, child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('افتح باب\nلغة جديدة.', style: TextStyle(color: white, fontSize: 32, height: 1.2, fontWeight: FontWeight.w900)),
                                SizedBox(height: 9),
                                Text('خطوة صغيرة اليوم… وثقة أكبر غداً.', style: TextStyle(color: Color(0xFFE0EDF7), fontSize: 13)),
                              ],
                            )),
                          ]),
                        ),
                        const SizedBox(height: 28),
                        const Text('مرحباً بك 👋', style: TextStyle(color: ink, fontSize: 29, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        const Text('ابدأ رحلتك بالألمانية من مكان واحد يجمع الدروس والكتب والكلمات.', style: TextStyle(color: muted, fontSize: 14, height: 1.75)),
                        const SizedBox(height: 20),
                        const Row(children: [
                          Expanded(child: _MiniFeature(icon: Icons.school_rounded, title: 'دروس منظمة')),
                          SizedBox(width: 9),
                          Expanded(child: _MiniFeature(icon: Icons.auto_stories_rounded, title: 'مكتبة مميزة')),
                          SizedBox(width: 9),
                          Expanded(child: _MiniFeature(icon: Icons.rocket_launch_rounded, title: 'تقدّم مستمر')),
                        ]),
                        const SizedBox(height: 25),
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF287CBA), Color(0xFF16A0A0), Color(0xFFFFC857)]),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [BoxShadow(color: Color(0x25287CBA), blurRadius: 18, offset: Offset(0, 8))],
                          ),
                          child: SizedBox(
                            height: 58,
                            child: FilledButton(
                              onPressed: _busy ? null : _continueWithGoogle,
                              style: FilledButton.styleFrom(
                                backgroundColor: white, foregroundColor: ink,
                                disabledBackgroundColor: const Color(0xFFE8ECF4),
                                elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                              ),
                              child: _busy
                                ? const SizedBox(width: 23, height: 23, child: CircularProgressIndicator(strokeWidth: 2.4, color: green))
                                : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                    _GoogleMark(), SizedBox(width: 12),
                                    Text('المتابعة باستخدام Google', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                                  ]),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                          decoration: BoxDecoration(color: const Color(0xFFEAF0FA), borderRadius: BorderRadius.circular(15)),
                          child: const Row(children: [
                            Icon(Icons.lock_outline_rounded, color: green, size: 18), SizedBox(width: 9),
                            Expanded(child: Text('دخول آمن بحساب Google، وتبقى مسجّلاً عند عودتك.', style: TextStyle(color: muted, fontSize: 11, height: 1.5))),
                          ]),
                        ),
                        const SizedBox(height: 24),
                        const Center(child: Text('LERNEN · WACHSEN · ERREICHEN', style: TextStyle(color: Color(0xFF9AA8BF), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF4285F4),
          Color(0xFF34A853),
          Color(0xFFFBBC05),
          Color(0xFFEA4335),
          Color(0xFF4285F4),
        ],
      ).createShader(bounds),
      child: const SizedBox(
        width: 24,
        height: 24,
        child: Center(
          child: Text('G', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Colors.white)),
        ),
      ),
    );
  }
}

class _MiniFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  const _MiniFeature({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
      decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEDEAE4))),
      child: Column(
        children: [
          Icon(icon, color: green, size: 21),
          const SizedBox(height: 7),
          Text(title, style: const TextStyle(color: ink, fontSize: 10, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final User user;
  const MainShell({super.key, required this.user});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(user: widget.user, onLearn: () => setState(() => _index = 1)),
      const LearningScreen(),
      const LibraryScreen(),
      AccountScreen(user: widget.user),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(child: IndexedStack(index: _index, children: pages)),
        bottomNavigationBar: NavigationBar(
          height: 70,
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school_rounded), label: 'التعلّم'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'المكتبة'),
            NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'حسابي'),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final User user;
  final VoidCallback onLearn;
  const HomeScreen({super.key, required this.user, required this.onLearn});

  @override
  Widget build(BuildContext context) {
    final name = (user.displayName ?? '').trim().split(' ').first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(19, 18, 19, 26),
      children: [
        Row(
          children: [
            const GermanFlag(size: 31),
            const SizedBox(width: 10),
            const Text('DeutschWeg', style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 19)),
            const Spacer(),
            UserAvatar(user: user, size: 42),
          ],
        ),
        const SizedBox(height: 26),
        Text(name.isEmpty ? 'أهلاً بك 👋' : 'أهلاً، $name 👋', style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 25)),
        const SizedBox(height: 5),
        const Text('جاهز تتعلّم شي جديد اليوم؟', style: TextStyle(color: muted, fontSize: 13)),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF225D50), Color(0xFF153D39)]),
            boxShadow: const [BoxShadow(color: Color(0x22225D50), blurRadius: 20, offset: Offset(0, 10))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6), decoration: BoxDecoration(color: const Color(0x28FFFFFF), borderRadius: BorderRadius.circular(18)), child: const Text('رحلتك تبدأ اليوم', style: TextStyle(color: white, fontSize: 10, fontWeight: FontWeight.w700))),
                  const Spacer(),
                  const Icon(Icons.auto_awesome_rounded, color: gold, size: 23),
                ],
              ),
              const SizedBox(height: 17),
              const Text('كل يوم كلمة،\nوكل يوم خطوة.', style: TextStyle(color: white, fontSize: 27, height: 1.25, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('ابدأ من المستوى A1 وابنِ أساساً قوياً باللغة الألمانية.', style: TextStyle(color: Color(0xFFD5E5DF), height: 1.6, fontSize: 12)),
              const SizedBox(height: 18),
              SizedBox(
                height: 43,
                child: FilledButton(
                  onPressed: onLearn,
                  style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [Text('ابدأ التعلّم', style: TextStyle(fontWeight: FontWeight.w900)), SizedBox(width: 8), Icon(Icons.arrow_back_rounded, size: 17)]),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle(title: 'لوحة تقدّمك', subtitle: 'مسارك التعليمي'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(21), border: Border.all(color: const Color(0xFFECE9E2))),
          child: Row(
            children: [
              SizedBox(
                width: 62,
                height: 62,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(width: 62, height: 62, child: CircularProgressIndicator(value: 0.08, strokeWidth: 6, backgroundColor: const Color(0xFFE9EFEC), color: green)),
                    const Text('8%', style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(width: 15),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('بدايتك ممتازة', style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 15)),
                    SizedBox(height: 4),
                    Text('خلّيك مستمر، التقدّم يصير خطوة بخطوة.', style: TextStyle(color: muted, fontSize: 11, height: 1.5)),
                  ],
                ),
              ),
              const Icon(Icons.trending_up_rounded, color: green, size: 23),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle(title: 'كلمة اليوم', subtitle: 'Wort des Tages'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(21), border: Border.all(color: const Color(0xFFECE9E2))),
          child: Row(
            children: [
              Container(width: 51, height: 51, decoration: BoxDecoration(color: const Color(0xFFFFF4D8), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.wb_sunny_rounded, color: Color(0xFFB88615), size: 26)),
              const SizedBox(width: 13),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Guten Morgen', style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 18)), SizedBox(height: 4), Text('صباح الخير', style: TextStyle(color: muted, fontSize: 12))])),
              const Text('A1', style: TextStyle(color: green, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle(title: 'استكشف DeutschWeg', subtitle: 'كل ما تحتاجه في مكان واحد'),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(child: FeatureCard(icon: Icons.play_lesson_rounded, title: 'الدروس', detail: 'تعلّم منظّم', tint: Color(0xFFE8F3EF))),
            SizedBox(width: 10),
            Expanded(child: FeatureCard(icon: Icons.auto_stories_rounded, title: 'المكتبة', detail: 'كتب ألمانية', tint: Color(0xFFFFF1DF))),
          ],
        ),
      ],
    );
  }
}

class LearningScreen extends StatelessWidget {
  const LearningScreen({super.key});

  static const _lessonNames = [
    'الحروف الأبجدية والنطق الصحيح','التحيات والتعارف','تقديم النفس والمعلومات الشخصية',
    'الأرقام والعمر ورقم الهاتف','البلدان واللغات والجنسيات','أفراد العائلة','الأشياء في الصف والمنزل',
    'أدوات التعريف والتنكير','الضمائر الشخصية وفعل sein','فعل haben وتصريف الأفعال',
    'ترتيب الجملة البسيطة','الأسئلة وأدوات الاستفهام','الأيام والأشهر والوقت','المواعيد والروتين اليومي',
    'الأطعمة والمشروبات','الطلب في المقهى والمطعم','التسوق والأسعار','الألوان والملابس',
    'المنزل والغرف والأثاث','الأماكن في المدينة','الاتجاهات ووسائل النقل','الهوايات ووقت الفراغ',
    'الطقس والفصول','العمل والمهن','الأفعال المنفصلة','النفي nicht و kein','حالات الاسم Nominativ',
    'حالات الاسم Akkusativ','أدوات الملكية','حروف الجر الأساسية','الأفعال الناقصة Modalverben',
    'صياغة الماضي Perfekt','كتابة رسالة قصيرة','فهم نصوص ومحادثات قصيرة','مواقف الحياة اليومية',
    'مراجعة القواعد والمفردات','اختبار المستوى الشامل','تطبيق عملي ومحادثة نهائية'
  ];

  static const _levels = [
    ('A1','المبتدئ','ابدأ من الصفر وتعلّم أساسيات التواصل.',Color(0xFFE6F4EF),Color(0xFF247B62),Icons.eco_rounded),
    ('A2','الأساسي','وسّع مفرداتك وتحدث عن حياتك اليومية.',Color(0xFFFFF2DF),Color(0xFFB87920),Icons.trending_up_rounded),
    ('B1','المتوسط','عبّر عن تجاربك وآرائك بثقة أكبر.',Color(0xFFEDEBFA),Color(0xFF6C61B1),Icons.auto_awesome_rounded),
    ('B2','فوق المتوسط','ناقش الأفكار وافهم النصوص المتقدمة.',Color(0xFFFBE9E8),Color(0xFFD34F55),Icons.workspace_premium_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(19, 22, 19, 28),
      children: [
        const SectionTitle(title: 'تعلّم اللغة الألمانية', subtitle: 'اختر مستواك، وافتح محاضراتك خطوة بخطوة'),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topRight,end: Alignment.bottomLeft,colors:[Color(0xFF142D4F),Color(0xFF176B78)]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Row(children:[
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('رحلتك إلى الطلاقة',style:TextStyle(color:white,fontSize:21,fontWeight:FontWeight.w900)),
              SizedBox(height:7),
              Text('4 مستويات • من A1 إلى B2',style:TextStyle(color:Color(0xFFD8EAF0),fontSize:12)),
              SizedBox(height:13),
              Text('38 محاضرة في كل مستوى',style:TextStyle(color:gold,fontSize:12,fontWeight:FontWeight.w800)),
            ])),
            GermanFlag(size:43),
          ]),
        ),
        const SizedBox(height:21),
        for (final level in _levels)
          Padding(
            padding: const EdgeInsets.only(bottom:12),
            child: InkWell(
              borderRadius: BorderRadius.circular(21),
              onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>LectureListScreen(level:level.$1,title:level.$2,color:level.$5,lessons:_lessonNames))),
              child:Container(
                padding:const EdgeInsets.all(16),
                decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(21),border:Border.all(color:const Color(0xFFE8ECF2))),
                child:Row(children:[
                  Container(width:58,height:58,decoration:BoxDecoration(color:level.$4,borderRadius:BorderRadius.circular(17)),child:Center(child:Text(level.$1,style:TextStyle(color:level.$5,fontSize:19,fontWeight:FontWeight.w900)))),
                  const SizedBox(width:14),
                  Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                    Text('مستوى ${level.$1} · ${level.$2}',style:const TextStyle(color:ink,fontWeight:FontWeight.w900,fontSize:15)),
                    const SizedBox(height:5),
                    Text(level.$3,style:const TextStyle(color:muted,fontSize:11)),
                    const SizedBox(height:7),
                    Text('38 محاضرة تعليمية',style:TextStyle(color:level.$5,fontWeight:FontWeight.w800,fontSize:11)),
                  ])),
                  Icon(level.$6,color:level.$5,size:23),
                  const SizedBox(width:7),
                  const Icon(Icons.arrow_back_ios_new_rounded,color:muted,size:14),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

class LectureListScreen extends StatelessWidget {
  final String level;
  final String title;
  final Color color;
  final List<String> lessons;
  const LectureListScreen({super.key,required this.level,required this.title,required this.color,required this.lessons});

  @override
  Widget build(BuildContext context){
    return Directionality(
      textDirection:TextDirection.rtl,
      child:Scaffold(
        backgroundColor:paper,
        appBar:AppBar(title:Text('محاضرات $level',style:const TextStyle(fontWeight:FontWeight.w900)),backgroundColor:paper),
        body:ListView(
          padding:const EdgeInsets.fromLTRB(18,8,18,26),
          children:[
            Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(20)),child:Row(children:[
              Container(width:52,height:52,decoration:BoxDecoration(color:color.withValues(alpha:.18),borderRadius:BorderRadius.circular(15)),child:Center(child:Text(level,style:TextStyle(color:color,fontSize:19,fontWeight:FontWeight.w900)))),
              const SizedBox(width:12),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('مستوى $level · $title',style:const TextStyle(color:white,fontWeight:FontWeight.w900,fontSize:16)),
                const SizedBox(height:5),
                const Text('رتّب دراستك وأكمل المحاضرات بالتسلسل',style:TextStyle(color:Color(0xFFD6E0EC),fontSize:11)),
              ])),
              const Icon(Icons.menu_book_rounded,color:gold,size:26),
            ])),
            const SizedBox(height:17),
            Row(children:[
              const Text('قائمة المحاضرات',style:TextStyle(color:ink,fontSize:18,fontWeight:FontWeight.w900)),
              const Spacer(),
              Text('${lessons.length} محاضرة',style:TextStyle(color:color,fontSize:12,fontWeight:FontWeight.w900)),
            ]),
            const SizedBox(height:12),
            for(var i=0;i<lessons.length;i++)
              Container(
                margin:const EdgeInsets.only(bottom:9),
                decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFE8ECF2))),
                child:ListTile(
                  contentPadding:const EdgeInsets.symmetric(horizontal:13,vertical:3),
                  leading:Container(width:40,height:40,decoration:BoxDecoration(color:color.withValues(alpha:.12),borderRadius:BorderRadius.circular(12)),child:Center(child:Text('${i+1}',style:TextStyle(color:color,fontWeight:FontWeight.w900)))),
                  title:Text('المحاضرة ${i+1}',style:const TextStyle(color:muted,fontSize:10,fontWeight:FontWeight.w700)),
                  subtitle:Text(lessons[i],style:const TextStyle(color:ink,fontWeight:FontWeight.w800,fontSize:13)),
                  trailing:Icon(Icons.play_circle_outline_rounded,color:color,size:25),
                  onTap:()=>showDialog<void>(context:context,builder:(ctx)=>AlertDialog(
                    title:Text('المحاضرة ${i+1}'),
                    content:Text('${lessons[i]}\n\nهذه المحاضرة ضمن مستوى $level. سيتم فتح محتوى الدرس هنا عند إضافة مادته التعليمية.'),
                    actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إغلاق'))],
                  )),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const books = [
      ('أساسيات الألمانية A1', 'كتاب للمبتدئين · مستوى A1', Icons.menu_book_rounded, Color(0xFFE8F3EF), green),
      ('القواعد الألمانية', 'مرجع مبسّط للقواعد', Icons.auto_stories_rounded, Color(0xFFFFF1DF), Color(0xFFB67A24)),
      ('مفردات الحياة اليومية', 'كلمات وعبارات مع الترجمة', Icons.translate_rounded, Color(0xFFECEBFA), Color(0xFF6C61B1)),
      ('قصص ألمانية قصيرة', 'قراءة وتطوير المفردات', Icons.book_rounded, Color(0xFFFBE9E8), red),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(19, 22, 19, 28),
      children: [
        const SectionTitle(title: 'المكتبة الألمانية', subtitle: 'مصادر تساعدك على القراءة والتعلّم'),
        const SizedBox(height: 17),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFFFFF1DF), borderRadius: BorderRadius.circular(20)),
          child: const Row(children: [Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFB67A24), size: 25), SizedBox(width: 11), Expanded(child: Text('اقرأ قليلاً كل يوم، فالمفردات الجديدة تثبّت لغتك.', style: TextStyle(color: ink, fontWeight: FontWeight.w700, height: 1.5, fontSize: 12)))]),
        ),
        const SizedBox(height: 17),
        for (final book in books)
          Container(
            margin: const EdgeInsets.only(bottom: 11),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFFECE9E2))),
            child: Row(
              children: [
                Container(width: 51, height: 58, decoration: BoxDecoration(color: book.$4, borderRadius: BorderRadius.circular(13)), child: Icon(book.$3, color: book.$5, size: 25)),
                const SizedBox(width: 13),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(book.$1, style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 14)), const SizedBox(height: 5), Text(book.$2, style: const TextStyle(color: muted, fontSize: 11))])),
                const Icon(Icons.lock_outline_rounded, color: Color(0xFFADB4B2), size: 18),
              ],
            ),
          ),
      ],
    );
  }
}

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(19, 22, 19, 28),
      children: [
        const SectionTitle(title: 'مجتمع المتعلّمين', subtitle: 'تدرّب وشارك رحلتك مع الآخرين'),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 27, 20, 25),
          decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(23), border: Border.all(color: const Color(0xFFECE9E2))),
          child: const Column(
            children: [
              CircleAvatar(radius: 36, backgroundColor: Color(0xFFE8F3EF), child: Icon(Icons.forum_rounded, color: green, size: 34)),
              SizedBox(height: 15),
              Text('مساحتك للتحدّث بالألمانية', style: TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w900)),
              SizedBox(height: 8),
              Text('قسم المجتمع قيد التجهيز. ستظهر هنا مجموعات التعلّم والمحادثات عند تفعيلها.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12, height: 1.7)),
              SizedBox(height: 15),
              Chip(avatar: Icon(Icons.construction_rounded, size: 16, color: Color(0xFF9C762B)), label: Text('قيد التطوير'), backgroundColor: Color(0xFFFFF4D8), side: BorderSide.none),
            ],
          ),
        ),
      ],
    );
  }
}

class AccountScreen extends StatefulWidget {
  final User user;
  const AccountScreen({super.key,required this.user});
  @override
  State<AccountScreen> createState()=>_AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen>{
  late User _user=widget.user;
  bool _uploading=false;
  final ImagePicker _picker=ImagePicker();

  Future<void> _changePhoto() async {
    if(_uploading)return;
    try{
      final picked=await _picker.pickImage(source:ImageSource.gallery,imageQuality:82,maxWidth:1200);
      if(picked==null)return;
      setState(()=>_uploading=true);
      final file=File(picked.path);
      final ref=FirebaseStorage.instance.ref().child('profile_photos/${_user.uid}/avatar.jpg');
      await ref.putFile(file,SettableMetadata(contentType:'image/jpeg'));
      final url=await ref.getDownloadURL();
      await _user.updatePhotoURL(url);
      await _user.reload();
      final refreshed=FirebaseAuth.instance.currentUser;
      if(refreshed!=null&&mounted)setState(()=>_user=refreshed);
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم تحديث صورة الحساب بنجاح')));
    }on FirebaseException catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.code=='unauthorized'?'ماكو صلاحية لرفع الصورة. لازم تفعيل قواعد Firebase Storage.':'تعذّر رفع الصورة: ${e.message??e.code}')));
    }catch(_){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر تغيير الصورة. حاول مرة ثانية.')));
    }finally{if(mounted)setState(()=>_uploading=false);}
  }

  @override
  Widget build(BuildContext context){
    final name=(_user.displayName??'').trim().isNotEmpty?_user.displayName!:'متعلّم DeutschWeg';
    return ListView(
      padding:const EdgeInsets.fromLTRB(19,22,19,30),
      children:[
        const SectionTitle(title:'حسابي',subtitle:'معلومات حسابك وتفضيلاتك'),
        const SizedBox(height:20),
        Container(
          padding:const EdgeInsets.all(20),
          decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(23),border:Border.all(color:const Color(0xFFECE9E2))),
          child:Column(children:[
            Stack(alignment:Alignment.bottomRight,children:[
              UserAvatar(user:_user,size:94),
              Material(color:green,shape:const CircleBorder(),child:InkWell(customBorder:const CircleBorder(),onTap:_uploading?null:_changePhoto,child:Padding(padding:const EdgeInsets.all(9),child:_uploading?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2,color:white)):const Icon(Icons.camera_alt_rounded,color:white,size:18)))),
            ]),
            const SizedBox(height:12),
            Text(name,style:const TextStyle(color:ink,fontSize:19,fontWeight:FontWeight.w900)),
            const SizedBox(height:5),
            Text(_user.email??'',style:const TextStyle(color:muted,fontSize:12)),
            const SizedBox(height:12),
            OutlinedButton.icon(onPressed:_uploading?null:_changePhoto,icon:const Icon(Icons.photo_library_outlined,size:18),label:const Text('تغيير الصورة الشخصية'),style:OutlinedButton.styleFrom(foregroundColor:green,side:const BorderSide(color:Color(0xFFD5E8E1)),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)))),
            const SizedBox(height:6),
            const Text('اختر صورة من معرض هاتفك',style:TextStyle(color:muted,fontSize:11)),
          ]),
        ),
        const SizedBox(height:15),
        _AccountRow(icon:Icons.verified_user_outlined,title:'حالة الحساب',subtitle:'تم تسجيل الدخول بنجاح'),
        _AccountRow(icon:Icons.flag_outlined,title:'هدفك اليومي',subtitle:'10 دقائق من التعلّم'),
        _AccountRow(icon:Icons.language_rounded,title:'لغة الواجهة',subtitle:'العربية'),
        const SizedBox(height:12),
        SizedBox(height:53,child:OutlinedButton.icon(
          onPressed:()async{try{await GoogleAuthService.signOut();}catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر تسجيل الخروج. حاول مرة ثانية.')));}},
          icon:const Icon(Icons.logout_rounded,color:red),
          label:const Text('تسجيل الخروج',style:TextStyle(color:red,fontWeight:FontWeight.w900)),
          style:OutlinedButton.styleFrom(side:const BorderSide(color:Color(0xFFF0D5D2)),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15))),
        )),
      ],
    );
  }
}

class UserAvatar extends StatelessWidget {
  final User user;
  final double size;
  const UserAvatar({super.key, required this.user, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final photo = user.photoURL;
    if (photo != null && photo.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          photo,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => _fallback(),
        ),
      );
    }
    return _fallback();
  }

  Widget _fallback() => CircleAvatar(
    radius: size / 2,
    backgroundColor: const Color(0xFFE8F3EF),
    child: Icon(Icons.person_rounded, color: green, size: size * .58),
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const SectionTitle({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    );
  }
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final Color tint;
  const FeatureCard({super.key, required this.icon, required this.title, required this.detail, required this.tint});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFFECE9E2))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: green)),
        const SizedBox(height: 11),
        Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 4),
        Text(detail, style: const TextStyle(color: muted, fontSize: 11)),
      ]),
    );
  }
}

class _AccountRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _AccountRow({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFECE9E2))),
      child: Row(children: [
        Icon(icon, color: green, size: 21),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 13)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: muted, fontSize: 11))])),
      ]),
    );
  }
}


class _CircleDecoration extends StatelessWidget {
  final double size;
  final Color color;
  const _CircleDecoration({required this.size, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: Border.all(color: color.withValues(alpha: .55), width: 1.2),
    ),
  );
}
