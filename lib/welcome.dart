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
    ('assets/login/mountains.jpg', 'الهجرة بداية جديدة', 'فرصة لن يكررها الزمن. لا تمشيها لحالك، كلنا ويا بعض.'),
    ('assets/login/forest.jpg', 'غابات أوروبا', 'طبيعة وهدوء وبداية جديدة ببلد جديد.'),
    ('assets/login/migration.jpg', 'مجتمعك وين ما تروح', 'تواصل ويا مهاجرين مثلك، وشارك التجربة والمعلومات.'),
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
      PageView.builder(controller: pc, itemCount: slides.length,
        onPageChanged: (v) => setState(() => i = v),
        itemBuilder: (_, k) => _Slide(slides[k].$1, slides[k].$2, slides[k].$3)),
      SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white24)),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.forum_rounded, color: Colors.white, size: 20), SizedBox(width: 8),
          Text('غربة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
      ))),
      Positioned(left: 24, right: 24, bottom: 38, child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var k = 0; k < slides.length; k++)
            AnimatedContainer(duration: const Duration(milliseconds: 300), margin: const EdgeInsets.all(4),
              width: i == k ? 26 : 8, height: 8,
              decoration: BoxDecoration(color: i == k ? Colors.white : Colors.white54, borderRadius: BorderRadius.circular(4))),
        ]),
        const SizedBox(height: 18),
        ScaleTransition(scale: Tween(begin: 1.0, end: 1.035).animate(CurvedAnimation(parent: pulse, curve: Curves.easeInOut)),
          child: SizedBox(width: double.infinity, height: 56,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black87, shape: const StadiumBorder()),
              onPressed: loading ? null : () async {
                setState(() => loading = true);
                final ok = await signInGoogle(c);
                if (!ok && mounted) setState(() => loading = false);
              },
              child: loading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
                : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.account_circle, color: Color(0xFF2E7D32)), SizedBox(width: 10),
                    Text('الدخول بحساب Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ]),
            ))),
      ])),
    ]),
  );
}

class _Slide extends StatefulWidget {
  final String asset, title, sub;
  const _Slide(this.asset, this.title, this.sub);
  @override
  State<_Slide> createState() => _SlideState();
}
class _SlideState extends State<_Slide> with SingleTickerProviderStateMixin {
  late final ctl = AnimationController(vsync: this, duration: const Duration(seconds: 8))..forward();
  @override
  void dispose() { ctl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext c) {
    final t = CurvedAnimation(parent: ctl, curve: const Interval(0.0, .2, curve: Curves.easeOutCubic));
    return Stack(fit: StackFit.expand, children: [
      AnimatedBuilder(animation: ctl, builder: (_, __) => Transform.scale(
        scale: 1 + .07 * ctl.value,
        child: Image.asset(widget.asset, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF173B35))))),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0x66000000), Colors.transparent, Color(0xEE000000)], stops: [0, .35, 1]))),
      Positioned(left: 24, right: 24, bottom: 150, child: FadeTransition(opacity: t, child: SlideTransition(
        position: Tween(begin: const Offset(0, .35), end: Offset.zero).animate(t),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 31, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(widget.sub, style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5)),
        ]),
      ))),
    ]);
  }
}