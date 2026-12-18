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
  final name = TextEditingController(), user = TextEditingController(), bio = TextEditingController(), country = TextEditingController();
  Map<String, dynamic> data = <String, dynamic>{};
  bool loaded = false, busy = false;
  String? loadError;

  @override
  void initState() { super.initState(); loadProfile(); }
  Future<void> loadProfile() async {
    if (mounted) setState(() { loaded = false; loadError = null; });
    try {
      final current = FirebaseAuth.instance.currentUser!;
      final ref = db.collection('users').doc(me);
      final d = await ref.get().timeout(const Duration(seconds: 15));
      data = d.data() ?? <String, dynamic>{};
      if (!d.exists) {
        data = <String, dynamic>{'name': current.displayName ?? '', 'username': '', 'photo': current.photoURL ?? '', 'bio': '', 'country': ''};
        await ref.set(data, SetOptions(merge: true));
      }
      name.text = data['name'] ?? ''; user.text = data['username'] ?? '';
      bio.text = data['bio'] ?? ''; country.text = data['country'] ?? '';
      if (mounted) setState(() => loaded = true);
    } catch (e) {
      if (mounted) setState(() { loaded = true; loadError = 'تعذر تحميل الحساب. تحقق من الاتصال وحاول مرة ثانية.'; });
    }
  }
  @override
  void dispose() { name.dispose(); user.dispose(); bio.dispose(); country.dispose(); super.dispose(); }
  void msg(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> pickPhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (x == null || !mounted) return;
    setState(() => busy = true);
    try {
      final r = FirebaseStorage.instance.ref('avatars/$me.jpg');
      await r.putFile(File(x.path));
      final url = await r.getDownloadURL();
      await db.collection('users').doc(me).set({'photo': url}, SetOptions(merge: true));
      if (mounted) setState(() { data['photo'] = url; busy = false; });
    } catch (e) { if (mounted) { setState(() => busy = false); msg('تعذر رفع الصورة: ' + e.toString()); } }
  }

  Future<void> save() async {
    setState(() => busy = true);
    final nw = user.text.trim().toLowerCase().replaceAll('@', '');
    final old = (data['username'] ?? '') as String;
    String? err;
    try {
      if (nw != old && nw.isNotEmpty) {
        if (!RegExp(r'^[a-z][a-z0-9_]{4,31}$').hasMatch(nw)) {
          err = 'اليوزر 5-32 حرف إنكليزي أو رقم أو _ ويبدي بحرف';
        } else {
          await db.runTransaction((t) async {
            final r = db.collection('usernames').doc(nw);
            final s = await t.get(r);
            if (s.exists && s['uid'] != me) throw Exception('taken');
            if (old.isNotEmpty) t.delete(db.collection('usernames').doc(old));
            t.set(r, {'uid': me});
          });
          data['username'] = nw;
        }
      }
      await db.collection('users').doc(me).set({'name': name.text.trim(), 'username': data['username'] ?? old,
        'bio': bio.text.trim(), 'country': country.text.trim()}, SetOptions(merge: true));
      if (!mounted) return;
      setState(() => busy = false);
      msg(err ?? 'انحفظ');
    } catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      msg(e.toString().contains('taken') ? 'هذا اليوزر مأخوذ' : 'تعذر حفظ الحساب: ' + e.toString());
    }
  }

  @override
  Widget build(BuildContext c) {
    if (!loaded) return const Center(child: CircularProgressIndicator());
    if (loadError != null) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.cloud_off, size: 48), const SizedBox(height: 12), Text(loadError!, textAlign: TextAlign.center),
      const SizedBox(height: 12), FilledButton.icon(onPressed: loadProfile, icon: const Icon(Icons.refresh), label: const Text('إعادة المحاولة'))
    ])));
    return ListView(padding: const EdgeInsets.all(20), children: [
      Center(child: GestureDetector(onTap: busy ? null : pickPhoto, child: Stack(children: [
        avatar(data, r: 56), const Positioned(bottom: 0, left: 0, child: CircleAvatar(radius: 16, child: Icon(Icons.camera_alt, size: 16))),
      ]))),
      if (busy) const Padding(padding: EdgeInsets.all(8), child: LinearProgressIndicator()),
      const SizedBox(height: 20),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: user, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'اسم المستخدم', prefixText: '@', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: bio, decoration: const InputDecoration(labelText: 'نبذة', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: country, decoration: const InputDecoration(labelText: 'بلد الهجرة / المدينة', border: OutlineInputBorder())),
      const SizedBox(height: 20),
      FilledButton(onPressed: busy ? null : save, child: const Text('حفظ')),
      TextButton(onPressed: () async { await GoogleSignIn().signOut(); await FirebaseAuth.instance.signOut(); }, child: const Text('تسجيل الخروج')),
    ]);
  }
}