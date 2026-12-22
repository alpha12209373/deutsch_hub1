import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  bool loading = false;
  bool success = false;
  int wordIndex = 0;
  Timer? wordTimer;
  static const words = ['Hallo', 'Danke', 'Guten Tag', 'Willkommen', 'Tschüss'];

  @override
  void initState() {
    super.initState();
    wordTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted && !loading) setState(() => wordIndex = (wordIndex + 1) % words.length);
    });
  }

  @override
  void dispose() {
    wordTimer?.cancel();
    super.dispose();
  }

  Future<void> signInGoogle() async {
    if (loading) return;
    setState(() { loading = true; success = false; });
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إلغاء تسجيل الدخول')));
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
      if (mounted) setState(() => success = true);
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'تعذر تسجيل الدخول بحساب Google')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('صار خطأ أثناء تسجيل الدخول: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF8),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 78, height: 78,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFCE00).withOpacity(.20),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Icon(Icons.auto_stories_rounded, color: Color(0xFF171717), size: 40),
                  ),
                  const SizedBox(height: 22),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: Text(words[wordIndex], key: ValueKey(wordIndex),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 43, height: 1.05,
                        fontWeight: FontWeight.w900, color: Color(0xFF171717))),
                  ),
                  const SizedBox(height: 12),
                  const Text('Deutsch Pro', style: TextStyle(fontSize: 22,
                    fontWeight: FontWeight.w900, color: Color(0xFF171717))),
                  const SizedBox(height: 9),
                  const Text(
                    'تعلّم الألمانية بخطوات قصيرة وممتعة، كل يوم كلمات جديدة.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, height: 1.7, color: Color(0xFF777B82)),
                  ),
                  const SizedBox(height: 34),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: loading ? null : signInGoogle,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFCE00),
                        disabledBackgroundColor: const Color(0xFFFFCE00).withOpacity(.7),
                        foregroundColor: const Color(0xFF171717),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                      ),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        if (loading)
                          const SizedBox(width: 23, height: 23,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF171717)))
                        else if (success)
                          const Icon(Icons.check_rounded, size: 25)
                        else
                          const Text('G', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF4285F4))),
                        const SizedBox(width: 12),
                        Text(loading ? 'جارٍ تسجيل الدخول…' :
                          success ? 'تم تسجيل الدخول' : 'تسجيل الدخول بحساب Google',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Deutsch lernen. Schritt für Schritt.',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(color: Color(0xFF9A9DA3), fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
