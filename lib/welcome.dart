import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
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

class _WelcomeState extends State<Welcome> with SingleTickerProviderStateMixin {
  static const slides = [
    (0xFF174A35, 'الهجرة بداية جديدة', 'فرصة لن يكررها الزمن. لا تمشيها لحالك، كلنا ويا بعض.'),
    (0xFF173B5C, 'أهلاً بيك بغربة', 'تطبيق دردشة مخصص للمهاجرين. ابقَ قريب من أهلك وناسك.'),
    (0xFF59402B, 'مجتمعك وين ما تروح', 'تواصل ويا مهاجرين مثلك، وشارك التجربة والمعلومات.'),
  ];
  final pc = PageController();
  late final pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  Timer? timer;
  int i = 0;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (pc.hasClients && !loading) pc.animateToPage((i + 1) % slides.length, duration: const Duration(milliseconds: 800), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() { timer?.cancel(); pulse.dispose(); pc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext c) => Scaffold(
        backgroundColor: Colors.black,
        body: Stack(children: [
          PageView.builder(
            controller: pc,
            itemCount: slides.length,
            onPageChanged: (v) => setState(() => i = v),
            itemBuilder: (_, k) => _Slide(slides[k].$1, slides[k].$2, slides[k].$3),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(30)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.forum_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text('غربة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ]),
              ),
            ),
          ),
          Positioned(
            left: 24, right: 24, bottom: 44,
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var k = 0; k < slides.length; k++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.all(4), width: i == k ? 26 : 8, height: 8,
                    decoration: BoxDecoration(color: i == k ? Colors.white : Colors.white38, borderRadius: BorderRadius.circular(4)),
                  ),
              ]),
              const SizedBox(height: 18),
              ScaleTransition(
                scale: Tween(begin: 1.0, end: 1.04).animate(CurvedAnimation(parent: pulse, curve: Curves.easeInOut)),
                child: SizedBox(
                  width: double.infinity, height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black87, shape: const StadiumBorder()),
                    onPressed: loading ? null : () async {
                      setState(() => loading = true);
                      final ok = await signInGoogle(c);
                      if (!ok && mounted) setState(() => loading = false);
                    },
                    child: loading
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
                        : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(Icons.account_circle, color: Color(0xFF2E7D32)),
                            SizedBox(width: 10),
                            Text('الدخول بحساب Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          ]),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      );
}

class _Slide extends StatefulWidget {
  final int bg;
  final String title, sub;
  const _Slide(this.bg, this.title, this.sub);
  @override
  State<_Slide> createState() => _SlideState();
}

class _SlideState extends State<_Slide> with SingleTickerProviderStateMixin {
  late final ctl = AnimationController(vsync: this, duration: const Duration(seconds: 8))..forward();
  @override
  void dispose() { ctl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext c) {
    Animation<double> iv(double a, double b) => CurvedAnimation(parent: ctl, curve: Interval(a, b, curve: Curves.easeOutCubic));
    final t = iv(0.0, 0.08), s = iv(0.05, 0.14);
    final base = Color(widget.bg);
    return Stack(fit: StackFit.expand, children: [
      AnimatedBuilder(animation: ctl, builder: (_, __) => Transform.scale(scale: 1 + .12 * ctl.value, child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [base, Color.fromARGB(255, (base.red * .7).round(), (base.green * .7).round(), (base.blue * .7).round())]))))),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [.4, 1], colors: [Colors.transparent, Colors.black]))),
      Positioned(
        left: 24, right: 24, bottom: 180,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FadeTransition(opacity: t, child: SlideTransition(position: Tween(begin: const Offset(0, .6), end: Offset.zero).animate(t),
              child: Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)))),
          const SizedBox(height: 10),
          FadeTransition(opacity: s, child: SlideTransition(position: Tween(begin: const Offset(0, .6), end: Offset.zero).animate(s),
              child: Text(widget.sub, style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5)))),
        ]),
      ),
    ]);
  }
}
