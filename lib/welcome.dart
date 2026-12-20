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
class _WelcomeState extends State<Welcome> with SingleTickerProviderStateMixin {
  late final AnimationController motion;
  bool loading = false;
  @override
  void initState() {
    super.initState();
    motion = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
  }
  @override
  void dispose() { motion.dispose(); super.dispose(); }

  Future<void> signInGoogle() async {
    if (loading) return;
    setState(() => loading = true);
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;
      final auth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(accessToken: auth.accessToken, idToken: auth.idToken);
      final result = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = result.user;
      if (user != null) {
        final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
        final snap = await ref.get();
        if (!snap.exists) {
          await ref.set({'name': user.displayName ?? '', 'username': '', 'photo': user.photoURL ?? '', 'bio': '', 'country': '', 'phone': user.phoneNumber ?? ''});
        } else {
          await ref.set({'name': user.displayName ?? '', 'photo': user.photoURL ?? ''}, SetOptions(merge: true));
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر تسجيل الدخول: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0B1028),
    body: Stack(children: [
      const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF0B1028), Color(0xFF182451), Color(0xFF123C61)])))),
      AnimatedBuilder(animation: motion, builder: (_, __) => Stack(children: [
        Positioned(top: -90 + motion.value * 35, right: -70, child: _orb(270, const Color(0xFF5BCBFF).withOpacity(.18))),
        Positioned(bottom: -120, left: -80 + motion.value * 30, child: _orb(320, const Color(0xFF777BFF).withOpacity(.16))),
      ])),
      SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(
        mainAxisAlignment: MainAxisAlignment.center, children: [
          ClipRRect(borderRadius: BorderRadius.circular(34), child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(width: 104, height: 104, decoration: BoxDecoration(
              color: Colors.white.withOpacity(.10), borderRadius: BorderRadius.circular(34),
              border: Border.all(color: Colors.white.withOpacity(.28))),
              child: const Icon(Icons.forum_rounded, color: Color(0xFF8ADFFF), size: 54)),
          )),
          const SizedBox(height: 28),
          const Text('دردشة', style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900, letterSpacing: .4)),
          const SizedBox(height: 10),
          const Text('كل محادثاتك وأصدقاؤك بمكان واحد', textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFB9D9F4), fontSize: 15)),
          const SizedBox(height: 42),
          ClipRRect(borderRadius: BorderRadius.circular(24), child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(width: double.infinity, padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: Colors.white.withOpacity(.10), borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(.22))),
              child: Column(children: [
                const Text('أهلاً بك', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('سجّل الدخول وابدأ محادثاتك', style: TextStyle(color: Color(0xFFB9D9F4))),
                const SizedBox(height: 24),
                SizedBox(width: double.infinity, height: 58, child: ElevatedButton.icon(
                  onPressed: loading ? null : signInGoogle,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB8E8FF), foregroundColor: const Color(0xFF111A3B),
                    elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                  icon: loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.login_rounded),
                  label: Text(loading ? 'جارٍ تسجيل الدخول...' : 'المتابعة باستخدام Google', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                )),
              ]),
            ),
          )),
          const SizedBox(height: 24),
          const Text('محادثات خاصة • كروبات • قنوات', style: TextStyle(color: Color(0xFF8DB8D8), fontSize: 12)),
        ],
      )))),
    ]),
  );

  Widget _orb(double size, Color color) => Container(width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color, Colors.transparent])));
}
