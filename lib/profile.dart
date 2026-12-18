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
  Map data = {};
  bool loaded = false, busy = false;

  @override
  void initState() {
    super.initState();
    db.collection('users').doc(me).get().then((d) {
      data = d.data() ?? {};
      name.text = data['name'] ?? '';
      user.text = data['username'] ?? '';
      bio.text = data['bio'] ?? '';
      country.text = data['country'] ?? '';
      if (mounted) setState(() => loaded = true);
    });
  }

  void msg(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> pickPhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (x == null || !mounted) return;
    setState(() => busy = true);
    try {
      final r = FirebaseStorage.instance.ref('avatars/$me.jpg');
      await r.putFile(File(x.path));
      final url = await r.getDownloadURL();
      await db.collection('users').doc(me).update({'photo': url});
      if (mounted) setState(() { data['photo'] = url; busy = false; });
    } catch (e) {
      if (mounted) { setState(() => busy = false); msg('تعذر رفع الصورة: $e'); }
    }
  }

  Future<void> save() async {
    setState(() => busy = true);
    final nw = user.text.trim().toLowerCase().replaceAll('@', '');
    final old = (data['username'] ?? '') as String;
    String? err;
    if (nw != old && nw.isNotEmpty) {
      if (!RegExp(r'^[a-z][a-z0-9_]{4,31}$').hasMatch(nw)) {
        err = 'اليوزر 5-32 حرف انكليزي/رقم/_ ويبدي بحرف';
      } else {
        try {
          await db.runTransaction((t) async {
            final r = db.collection('usernames').doc(nw);
            final s = await t.get(r);
            if (s.exists && s['uid'] != me) throw 'taken';
            if (old.isNotEmpty) t.delete(db.collection('usernames').doc(old));
            t.set(r, {'uid': me});
          });
          data['username'] = nw;
        } catch (_) { err = 'هذا اليوزر مأخوذ'; }
      }
    }
    await db.collection('users').doc(me).update({'name': name.text.trim(), 'username': data['username'] ?? '', 'bio': bio.text.trim(), 'country': country.text.trim()});
    if (!mounted) return;
    setState(() => busy = false);
    msg(err ?? 'انحفظ ✅');
  }

  @override
  Widget build(BuildContext c) => !loaded
      ? const Center(child: CircularProgressIndicator())
      : ListView(padding: const EdgeInsets.all(20), children: [
          Center(
            child: GestureDetector(
              onTap: busy ? null : pickPhoto,
              child: Stack(children: [
                avatar(data, r: 56),
                const Positioned(bottom: 0, left: 0, child: CircleAvatar(radius: 16, child: Icon(Icons.camera_alt, size: 16))),
              ]),
            ),
          ),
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
          TextButton(
            onPressed: () async { await GoogleSignIn().signOut(); await FirebaseAuth.instance.signOut(); },
            child: const Text('تسجيل الخروج'),
          ),
        ]);
}
