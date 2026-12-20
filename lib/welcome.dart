import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const _blue = Color(0xFF2878F0);
const _ink = Color(0xFF17243B);

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 2400),
  )..repeat(reverse: true);
  bool loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> signInGoogle() async {
    if (loading) return;
    setState(() => loading = true);
    try {
      final google = await GoogleSignIn().signIn();
      if (google == null) return;
      final auth = await google.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: auth.accessToken,
        idToken: auth.idToken,
      );
      final result = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = result.user;
      if (user != null) {
        final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
        final snap = await ref.get();
        final profile = <String, dynamic>{
          'name': user.displayName ?? 'مستخدم',
          'photo': user.photoURL ?? '',
          'email': user.email ?? '',
          'lastSeen': FieldValue.serverTimestamp(),
        };
        if (!snap.exists) {
          profile.addAll({'username': '', 'bio': '', 'country': '', 'createdAt': FieldValue.serverTimestamp()});
        }
        await ref.set(profile, SetOptions(merge: true));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تسجيل الدخول بواسطة Google: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F8FC),
    body: Stack(children: [
      const Positioned.fill(child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFFEAF3FF), Color(0xFFF8FAFD), Colors.white],
          ),
        ),
      )),
      Positioned(top: -110, right: -85, child: _blurOrb(260, const Color(0x332F80ED))),
      Positioned(bottom: -100, left: -95, child: _blurOrb(290, const Color(0x2229B6F6))),
      SafeArea(child: LayoutBuilder(builder: (context, constraints) =>
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 24, 25, 30),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 54),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: _blue, borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: _blue.withOpacity(.22), blurRadius: 18, offset: const Offset(0, 7))],
                  ),
                  child: const Icon(Icons.forum_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 11),
                const Text('دردشة', style: TextStyle(color: _ink, fontSize: 25, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 52),
              AnimatedBuilder(animation: _controller, builder: (_, __) {
                final scale = 1 + (_controller.value * .035);
                return Transform.scale(scale: scale, child: Container(
                  width: 154, height: 154,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [Color(0xFF58A4FF), Color(0xFF2469D8)],
                    ),
                    boxShadow: [BoxShadow(color: _blue.withOpacity(.20 + _controller.value * .12), blurRadius: 42, spreadRadius: 3)],
                  ),
                  child: const Icon(Icons.chat_rounded, color: Colors.white, size: 72),
                ));
              }),
              const SizedBox(height: 34),
              const Text('كل تواصلك بمكان واحد', textAlign: TextAlign.center,
                style: TextStyle(color: _ink, fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 11),
              const Text('راسل أصدقاءك، أنشئ مجموعات، وابقَ على اتصال أينما كنت.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF718096), fontSize: 14, height: 1.7)),
              const SizedBox(height: 38),
              Container(
                width: double.infinity, padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.88), borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFE5EDF7)),
                  boxShadow: [BoxShadow(color: const Color(0xFF244B78).withOpacity(.08), blurRadius: 30, offset: const Offset(0, 12))],
                ),
                child: Column(children: [
                  const Text('مرحباً بك', style: TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 7),
                  const Text('سجّل الدخول للبدء باستخدام دردشة', style: TextStyle(color: Color(0xFF8190A5), fontSize: 13)),
                  const SizedBox(height: 23),
                  SizedBox(height: 56, width: double.infinity, child: ElevatedButton(
                    onPressed: loading ? null : signInGoogle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _blue, foregroundColor: Colors.white, elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                    ),
                    child: loading
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.g_mobiledata_rounded, size: 30),
                          SizedBox(width: 8),
                          Text('المتابعة باستخدام Google', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                        ]),
                  )),
                ]),
              ),
              const SizedBox(height: 25),
              const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.lock_outline_rounded, size: 14, color: Color(0xFF91A0B4)),
                SizedBox(width: 6),
                Text('تسجيل دخول آمن عبر Google', style: TextStyle(color: Color(0xFF91A0B4), fontSize: 11)),
              ]),
            ]),
          ),
        ),
      )),
    ]),
  );

  Widget _blurOrb(double size, Color color) => ImageFiltered(
    imageFilter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
    child: Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
  );
}
