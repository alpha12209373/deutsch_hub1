import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'home.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}
class _ProfilePageState extends State<ProfilePage> {
  final name = TextEditingController();
  final user = TextEditingController();
  final bio = TextEditingController();
  final country = TextEditingController();
  Map<String, dynamic> data = {};
  bool busy = false, saving = false, ready = false;
  String? warning;

  @override
  void initState() {
    super.initState();
    final current = FirebaseAuth.instance.currentUser!;
    data = {'name': current.displayName ?? '', 'username': '', 'photo': current.photoURL ?? '', 'bio': '', 'country': ''};
    name.text = data['name']; user.text = ''; bio.text = ''; country.text = '';
    ready = true;
    loadProfile();
  }
  Future<void> loadProfile() async {
    try {
      final d = await db.collection('users').doc(me).get().timeout(const Duration(seconds: 8));
      if (!mounted) return;
      if (d.exists) {
        data.addAll(d.data() ?? {});
        name.text = data['name'] ?? '';
        user.text = data['username'] ?? '';
        bio.text = data['bio'] ?? '';
        country.text = data['country'] ?? '';
        setState(() => warning = null);
      } else {
        await db.collection('users').doc(me).set(data, SetOptions(merge: true));
      }
    } catch (e) {
      if (mounted) setState(() => warning = 'ما كدرنا نحمّل بياناتك من Firebase. تگدر تعدّلها وتحاول تحفظ من جديد.');
    }
  }
  @override
  void dispose() { name.dispose(); user.dispose(); bio.dispose(); country.dispose(); super.dispose(); }
  void msg(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> pickPhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1000, imageQuality: 90);
    if (x == null || !mounted) return;
    setState(() => busy = true);
    try {
      final r = FirebaseStorage.instance.ref('avatars/$me.jpg');
      await r.putFile(File(x.path));
      final url = await r.getDownloadURL();
      await db.collection('users').doc(me).set({'photo': url}, SetOptions(merge: true));
      if (mounted) setState(() { data['photo'] = url; busy = false; });
    } catch (e) { if (mounted) { setState(() => busy = false); msg('تعذر رفع الصورة. تأكد من صلاحيات Firebase Storage.'); } }
  }

  Future<void> save() async {
    if (saving) return;
    setState(() => saving = true);
    final nw = user.text.trim().toLowerCase().replaceAll('@', '');
    final old = (data['username'] ?? '') as String;
    try {
      if (nw != old && nw.isNotEmpty) {
        if (!RegExp(r'^[a-z][a-z0-9_]{4,31}$').hasMatch(nw)) {
          throw Exception('اليوزر لازم يكون 5-32 حرف إنكليزي أو رقم أو _ ويبدي بحرف');
        }
        await db.runTransaction((t) async {
          final r = db.collection('usernames').doc(nw);
          final s = await t.get(r);
          if (s.exists && s['uid'] != me) throw Exception('هذا اليوزر مأخوذ');
          if (old.isNotEmpty) t.delete(db.collection('usernames').doc(old));
          t.set(r, {'uid': me});
        });
        data['username'] = nw;
      }
      await db.collection('users').doc(me).set({
        'name': name.text.trim(), 'username': data['username'] ?? old,
        'bio': bio.text.trim(), 'country': country.text.trim(),
      }, SetOptions(merge: true));
      if (!mounted) return;
      setState(() => saving = false);
      data['name'] = name.text.trim();
      data['username'] = data['username'] ?? old;
      msg('تم حفظ الحساب');
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      final error = e.toString();
      if (error.contains('permission-denied')) {
        msg('Firebase رافض الحفظ بسبب صلاحيات Firestore. لازم تنشر قواعد Firestore الجديدة بالمشروع حتى يشتغل تعديل الحساب.');
      } else {
        msg(error.replaceFirst('Exception: ', ''));
      }
    }
  }

  @override
  Widget build(BuildContext c) {
    if (!ready) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
              colors: [Color(0xFF174B35), Color(0xFF2F8056)]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(children: [
            GestureDetector(onTap: busy ? null : pickPhoto, child: Stack(children: [
              Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white70, width: 2)), child: avatar(data, r: 43)),
              const Positioned(bottom: 0, left: 0, child: CircleAvatar(radius: 15, backgroundColor: Theme.of(context).colorScheme.surface, child: Icon(Icons.camera_alt, size: 16, color: Color(0xFF236B45)))),
            ])),
            const SizedBox(height: 12),
            Text(name.text.isEmpty ? 'حسابي' : name.text, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 4),
            Text(user.text.isEmpty ? 'اختار يوزر حتى يگدرون يلكوك' : '@${user.text}', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            const Text('ملفك الشخصي في غربة', style: TextStyle(color: Colors.white60, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 20),
        const Padding(padding: EdgeInsets.only(bottom: 12), child: Text('معلومات الحساب', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
        if (busy) const LinearProgressIndicator(),
        if (warning != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(warning!, style: const TextStyle(color: Colors.orange))),
        const SizedBox(height: 24),
        _field(name, 'الاسم', Icons.person_outline),
        _field(user, 'اسم المستخدم', Icons.alternate_email, ltr: true),
        _field(bio, 'نبذة عنك', Icons.info_outline, max: 3),
        _field(country, 'بلد الهجرة / المدينة', Icons.public),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: saving ? null : save, icon: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined), label: const Text('حفظ التعديلات')),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: () async { await GoogleSignIn().signOut(); await FirebaseAuth.instance.signOut(); }, icon: const Icon(Icons.logout), label: const Text('تسجيل الخروج')),
      ],
    );
  }

  Widget _field(TextEditingController controller, String label, IconData icon, {bool ltr = false, int max = 1}) =>
    Padding(padding: const EdgeInsets.only(bottom: 13), child: TextField(
      controller: controller, textDirection: ltr ? TextDirection.ltr : TextDirection.rtl, maxLines: max,
      onChanged: (_) { if (mounted) setState(() {}); },
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), filled: true, fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5EAE6))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF236B45), width: 1.5)),
      ),
    ));
}
