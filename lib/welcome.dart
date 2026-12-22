import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  bool loading = false;

  Future<void> signInGoogle() async {
    if (loading) return;
    setState(() => loading = true);
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إلغاء تسجيل الدخول')));
        return;
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final result = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = result.user;
      if (user != null) {
        final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
        final snapshot = await ref.get();
        if (!snapshot.exists) {
          await ref.set({
            'name': user.displayName ?? '',
            'username': '',
            'photo': user.photoURL ?? '',
            'email': user.email ?? '',
            'createdAt': FieldValue.serverTimestamp(),
          });
        } else {
          await ref.set({
            'name': user.displayName ?? '',
            'photo': user.photoURL ?? '',
            'email': user.email ?? '',
          }, SetOptions(merge: true));
        }
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'تعذر تسجيل الدخول بحساب Google')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('صار خطأ أثناء تسجيل الدخول: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(fit: StackFit.expand, children: [
      Image.asset('assets/login/forest.jpg', fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF172B4D))),
      Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [const Color(0xFF10233F).withOpacity(.32), const Color(0xFF10233F).withOpacity(.82)]))),
      Positioned(top: -90, right: -80, child: _glow(const Color(0xFF5CCBE0))),
      Positioned(bottom: -100, left: -70, child: _glow(const Color(0xFF9A7BF2))),
      SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 82, height: 82, decoration: BoxDecoration(color: Colors.white.withOpacity(.18), borderRadius: BorderRadius.circular(27), border: Border.all(color: Colors.white.withOpacity(.65))),
          child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 42)),
        const SizedBox(height: 18),
        const Text('Deutsch Pro', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: .2)),
        const SizedBox(height: 8),
        const Text('تعلم الألمانية وافتح لنفسك أبواب المعرفة', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 28),
        ClipRRect(borderRadius: BorderRadius.circular(27), child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(width: double.infinity, padding: const EdgeInsets.fromLTRB(22, 25, 22, 22),
            decoration: BoxDecoration(color: Colors.white.withOpacity(.91), borderRadius: BorderRadius.circular(27), border: Border.all(color: Colors.white.withOpacity(.85))),
            child: Column(children: [
              const Text('يلا نبدأ رحلتك التعليمية', style: TextStyle(color: Color(0xFF172B4D), fontSize: 19, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('سجّل دخولك بحساب Google حتى تحفظ حسابك وتدخل للتطبيق.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF63738A), height: 1.5, fontSize: 12)),
              const SizedBox(height: 22),
              SizedBox(width: double.infinity, height: 54, child: ElevatedButton(
                onPressed: loading ? null : signInGoogle,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF172B4D), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: loading
                  ? const SizedBox(width: 23, height: 23, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                  : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.g_mobiledata_rounded, size: 30), SizedBox(width: 7),
                      Text('المتابعة باستخدام Google', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    ]),
              )),
              const SizedBox(height: 14),
              const Text('حسابك محمي عبر Firebase Authentication', style: TextStyle(color: Color(0xFF8290A4), fontSize: 10)),
            ]),
          ),
        )),
        const SizedBox(height: 22),
        const Text('Deutsch lernen. Schritt für Schritt.', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
      ])))),
    ]),
  );

  Widget _glow(Color color) => Container(width: 260, height: 260, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color.withOpacity(.32), color.withOpacity(.04), Colors.transparent])));
}
