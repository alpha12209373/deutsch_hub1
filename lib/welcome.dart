import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

Future<bool> signInGoogle(BuildContext ctx) async {
  try {
    final g = await GoogleSignIn(serverClientId: '1094083482631-m9mfes06thrn1iloin6njibfu1ject7m.apps.googleusercontent.com').signIn();
    if (g == null) return false;
    final a = await g.authentication;
    final cred = GoogleAuthProvider.credential(accessToken: a.accessToken, idToken: a.idToken);
    final u = (await FirebaseAuth.instance.signInWithCredential(cred)).user!;
    final ref = FirebaseFirestore.instance.collection('users').doc(u.uid);
    if (!(await ref.get()).exists) {
      await ref.set({'name': u.displayName ?? '', 'username': '', 'photo': u.photoURL ?? '', 'bio': '', 'country': ''});
    }
    return true;
  } catch (e) {
    if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('فشل الدخول: $e')));
    return false;
  }
}

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}
class _WelcomeState extends State<Welcome> with WidgetsBindingObserver {
  static const photos = ['assets/login/migration.jpg', 'assets/login/mountains.jpg', 'assets/login/forest.jpg'];
  bool loading = false;

  void _hideSystemBars() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky, overlays: []);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    ));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hideSystemBars();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _hideSystemBars();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget photoCard(String path, double angle, double width) => Transform.rotate(
    angle: angle,
    child: Container(
      width: width, height: width * 1.48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.35), blurRadius: 18, offset: const Offset(0, 9))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.asset(path, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF34574A),
            child: Icon(Icons.image_not_supported_outlined, color: Colors.white70, size: 30)),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext c) {
    _hideSystemBars();
    return Scaffold(
      backgroundColor: const Color(0xFF10251F),
      body: Stack(children: [
        const Positioned.fill(child: ColoredBox(color: Color(0xFF10251F))),
        LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 24),
            child: Builder(builder: (context) {
              final cardWidth = (constraints.maxWidth - 24) / 3;
              final cardHeight = cardWidth * 1.48;
              return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white38)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.forum_rounded, color: Colors.white, size: 20), SizedBox(width: 8),
                  Text('غربة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
                ])),
              const SizedBox(height: 22),
              const Text('الهجرة 2030', textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900, height: 1.1,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 15, offset: Offset(0, 3))])),
              const SizedBox(height: 10),
              const Text('فرصة لن يكررها الزمن 🇩🇪', textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 28),
              SizedBox(height: cardHeight + 42, width: double.infinity, child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly, crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Transform.translate(offset: const Offset(0, -18), child: photoCard(photos[0], -.07, cardWidth)),
                  Transform.translate(offset: const Offset(0, 18), child: photoCard(photos[1], .045, cardWidth)),
                  Transform.translate(offset: const Offset(0, -18), child: photoCard(photos[2], .07, cardWidth)),
                ],
              )),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, height: 58, child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF173B2C),
                  shape: const StadiumBorder(), elevation: 5),
                onPressed: loading ? null : () async {
                  setState(() => loading = true);
                  final ok = await signInGoogle(c);
                  if (!ok && mounted) setState(() => loading = false);
                },
                child: loading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Image.network('https://developers.google.com/identity/images/g-logo.png', width: 23, height: 23,
                      errorBuilder: (_, __, ___) => const Text('G', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFF4285F4)))),
                    const SizedBox(width: 10), const Text('الدخول بحساب Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
              )),
            ]);
            }),
          ),
        )),
      ]),
    );
  }
}
