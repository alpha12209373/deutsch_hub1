import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> with SingleTickerProviderStateMixin {
  static const photos = [
    'assets/login/migration.jpg',
    'assets/login/mountains.jpg',
    'assets/login/forest.jpg',
  ];

  final phoneController = TextEditingController();
  late final AnimationController _motion;
  String countryCode = '+964';
  static const countryOptions = <({String code, String flag, String name})>[
    (code: '+964', flag: '🇮🇶', name: 'العراق'),
    (code: '+49', flag: '🇩🇪', name: 'ألمانيا'),
    (code: '+90', flag: '🇹🇷', name: 'تركيا'),
    (code: '+962', flag: '🇯🇴', name: 'الأردن'),
    (code: '+971', flag: '🇦🇪', name: 'الإمارات'),
    (code: '+966', flag: '🇸🇦', name: 'السعودية'),
    (code: '+1', flag: '🇺🇸', name: 'أمريكا'),
    (code: '+44', flag: '🇬🇧', name: 'بريطانيا'),
  ];
  final codeController = TextEditingController();
  String? verificationId;
  int? resendToken;
  bool loading = false;
  bool codeSent = false;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    phoneController.dispose();
    codeController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> saveUser(User user) async {
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final snapshot = await ref.get();
    if (!snapshot.exists) {
      await ref.set({
        'name': '',
        'username': '',
        'photo': '',
        'bio': '',
        'country': '',
        'phone': user.phoneNumber ?? '',
      });
    } else {
      await ref.set({'phone': user.phoneNumber ?? ''}, SetOptions(merge: true));
    }
  }

  Future<void> signInGoogle() async {
    if (loading) return;
    setState(() => loading = true);
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        showMessage('تم إلغاء تسجيل الدخول');
        return;
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final result = await FirebaseAuth.instance.signInWithCredential(credential);
      if (result.user != null) {
        await saveUser(result.user!);
      }
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'تعذر تسجيل الدخول بحساب Google');
    } catch (e) {
      showMessage('حدث خطأ أثناء تسجيل الدخول: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget photoCard(String path, double angle, double width) => Transform.rotate(
    angle: angle,
    child: Container(
      width: width,
      height: width * 1.48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.35),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(
            color: Color(0xFF34574A),
            child: Icon(Icons.image_not_supported_outlined,
                color: Colors.white70, size: 30),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FCF9),
      body: Stack(
        children: [
          const Positioned.fill(
            child: ColoredBox(color: Color(0xFFF8FCF9)),
          ),
          // Soft animated mint light in the corners; no photo wallpaper.
          Positioned(
            top: -125,
            right: -115,
            child: AnimatedBuilder(
              animation: _motion,
              builder: (_, child) => Transform.translate(
                offset: Offset(
                  math.sin(_motion.value * 2 * math.pi) * 17,
                  math.cos(_motion.value * 2 * math.pi) * 12,
                ),
                child: child,
              ),
              child: Container(
                width: 330,
                height: 330,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFBFE8CF).withOpacity(.62),
                      const Color(0xFFDDF3E5).withOpacity(.28),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -145,
            left: -120,
            child: AnimatedBuilder(
              animation: _motion,
              builder: (_, child) => Transform.translate(
                offset: Offset(
                  math.cos(_motion.value * 2 * math.pi) * 15,
                  math.sin(_motion.value * 2 * math.pi) * 18,
                ),
                child: child,
              ),
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFCDEDE4).withOpacity(.55),
                      const Color(0xFFE7F6EE).withOpacity(.22),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 165,
            left: 24,
            child: AnimatedBuilder(
              animation: _motion,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, math.sin(_motion.value * 2 * math.pi) * 9),
                child: Transform.rotate(
                  angle: math.sin(_motion.value * 2 * math.pi) * .16,
                  child: child,
                ),
              ),
              child: Icon(Icons.auto_awesome_rounded,
                  size: 22, color: const Color(0xFF6DB58A).withOpacity(.48)),
            ),
          ),
          Positioned(
            top: 285,
            right: 22,
            child: AnimatedBuilder(
              animation: _motion,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, math.cos(_motion.value * 2 * math.pi) * 11),
                child: child,
              ),
              child: Icon(Icons.eco_rounded,
                  size: 25, color: const Color(0xFF79B994).withOpacity(.42)),
            ),
          ),
          Positioned(
            top: -95,
            right: -85,
            child: AnimatedBuilder(
              animation: _motion,
              builder: (_, __) => Transform.translate(
                offset: Offset(math.sin(_motion.value * 2 * math.pi) * 18, math.cos(_motion.value * 2 * math.pi) * 12),
                child: Container(
                  width: 250, height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [const Color(0xFF6EB889).withOpacity(.12), Colors.transparent]),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 90,
            left: -110,
            child: AnimatedBuilder(
              animation: _motion,
              builder: (_, __) => Transform.translate(
                offset: Offset(math.cos(_motion.value * 2 * math.pi) * 14, math.sin(_motion.value * 2 * math.pi) * 16),
                child: Container(
                  width: 280, height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [const Color(0xFF79B99A).withOpacity(.08), Colors.transparent]),
                  ),
                ),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 24),
                child: Builder(
                  builder: (context) {
                    final cardWidth = (constraints.maxWidth - 24) / 3;
                    final cardHeight = cardWidth * 1.48;
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF6EE),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: const Color(0xFFD0E8D8)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.forum_rounded,
                                  color: Color(0xFF26734A), size: 20),
                              SizedBox(width: 8),
                              Text('الهجرة',
                                  style: TextStyle(
                                      color: Color(0xFF173F2A),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        AnimatedBuilder(
                          animation: _motion,
                          builder: (_, child) => Transform.scale(
                            scale: 1 + math.sin(_motion.value * 2 * math.pi) * .012,
                            child: child,
                          ),
                          child: const Text(
                          'الهجرة 2030',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF173F2A),
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                            shadows: [
                              Shadow(
                                  color: Color(0x22246B45),
                                  blurRadius: 16,
                                  offset: Offset(0, 4))
                            ],
                          ),
                        ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'فرصة لن يكررها الزمن 🇩🇪',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: const Color(0xFF668273),
                              fontSize: 16,
                              fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          height: cardHeight + 42,
                          width: double.infinity,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              AnimatedBuilder(
                                animation: _motion,
                                builder: (_, child) => Transform.translate(
                                  offset: Offset(
                                    0,
                                    -18 + math.sin(_motion.value * 2 * math.pi) * 8,
                                  ),
                                  child: child,
                                ),
                                child: photoCard(photos[0], -.07, cardWidth),
                              ),
                              AnimatedBuilder(
                                animation: _motion,
                                builder: (_, child) => Transform.translate(
                                  offset: Offset(
                                    0,
                                    18 + math.sin((_motion.value + .33) * 2 * math.pi) * 8,
                                  ),
                                  child: child,
                                ),
                                child: photoCard(photos[1], .045, cardWidth),
                              ),
                              AnimatedBuilder(
                                animation: _motion,
                                builder: (_, child) => Transform.translate(
                                  offset: Offset(
                                    0,
                                    -18 + math.sin((_motion.value + .66) * 2 * math.pi) * 8,
                                  ),
                                  child: child,
                                ),
                                child: photoCard(photos[2], .07, cardWidth),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF183F2B),
                              shape: const StadiumBorder(),
                              side: const BorderSide(color: Color(0xFFD5E5DA)),
                              elevation: 5,
                            ),
                            onPressed: loading ? null : signInGoogle,
                            icon: loading
                                ? const SizedBox(
                                    width: 21,
                                    height: 21,
                                    child: CircularProgressIndicator(strokeWidth: 2.2),
                                  )
                                : const Icon(Icons.account_circle_rounded, size: 23),
                            label: Text(
                              loading ? 'جارٍ تسجيل الدخول...' : 'المتابعة باستخدام Google',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'سجّل دخولك باستخدام حساب Google',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF668273), fontSize: 13),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
