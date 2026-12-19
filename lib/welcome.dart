import 'package:flutter/material.dart';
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
class _WelcomeState extends State<Welcome> {
  static const photos = ['assets/login/migration.jpg', 'assets/login/mountains.jpg', 'assets/login/forest.jpg'];
  bool loading = false;

  @override
  Widget build(BuildContext c) => Scaffold(
    backgroundColor: const Color(0xFF10251F),
    body: SafeArea(child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white24)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.forum_rounded, color: Colors.white, size: 20), SizedBox(width: 8),
              Text('غربة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ])),
          const SizedBox(height: 28),
          const Text('الهجرة 2030', textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900, height: 1.15)),
          const SizedBox(height: 10),
          const Text('فرصة لن يكررها الزمن 🇩🇪', textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 26),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < photos.length; i++) ...[
              if (i > 0) const SizedBox(width: 9),
              ClipRRect(borderRadius: BorderRadius.circular(13), child: Container(
                width: 82, height: 96,
                decoration: BoxDecoration(border: Border.all(color: Colors.white54, width: 1.2), borderRadius: BorderRadius.circular(13)),
                child: Image.asset(photos[i], fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF34574A), child: Icon(Icons.image_not_supported_outlined, color: Colors.white70))),
              )),
            ],
          ]),
          const SizedBox(height: 32),
          SizedBox(width: double.infinity, height: 56, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black87, shape: const StadiumBorder()),
            onPressed: loading ? null : () async {
              setState(() => loading = true);
              final ok = await signInGoogle(c);
              if (!ok && mounted) setState(() => loading = false);
            },
            child: loading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Image.network('https://developers.google.com/identity/images/g-logo.png', width: 23, height: 23,
                  errorBuilder: (_, __, ___) => const Text('G', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFF4285F4)))),
                const SizedBox(width: 10), const Text('الدخول بحساب Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ]),
          )),
        ]),
      ),
    ))),
  );
}
