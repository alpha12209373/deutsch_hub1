import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'home.dart';
import 'theme_store.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool dark = false, busy = false;
  String background = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final d = await db.collection('users').doc(me).get();
      if (!mounted) return;
      dark = d.data()?['darkMode'] == true;
      background = (d.data()?['chatBackground'] ?? '').toString();
      appThemeMode.value = dark ? ThemeMode.dark : ThemeMode.light;
      setState(() {});
    } catch (_) {}
  }

  Future<void> setDark(bool value) async {
    setState(() => dark = value);
    appThemeMode.value = value ? ThemeMode.dark : ThemeMode.light;
    await db.collection('users').doc(me).set({'darkMode': value}, SetOptions(merge: true));
  }

  Future<void> pickBackground() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 88);
    if (x == null || !mounted) return;
    setState(() => busy = true);
    try {
      final ref = FirebaseStorage.instance.ref('chat-backgrounds/$me.jpg');
      await ref.putFile(File(x.path));
      final url = await ref.getDownloadURL();
      await db.collection('users').doc(me).set({'chatBackground': url}, SetOptions(merge: true));
      if (mounted) setState(() { background = url; busy = false; });
    } catch (_) {
      if (mounted) setState(() => busy = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر رفع خلفية المحادثة. تحقق من قواعد Storage.')));
    }
  }

  Future<void> addAccount() async {
    try {
      final google = await GoogleSignIn(serverClientId: '1094083482631-m9mfes06thrn1iloin6njibfu1ject7m.apps.googleusercontent.com').signIn();
      if (google == null) return;
      final auth = await google.authentication;
      final credential = GoogleAuthProvider.credential(accessToken: auth.accessToken, idToken: auth.idToken);
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل الدخول بالحساب المحدد.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إضافة الحساب: $e')));
    }
  }

  Future<void> clearBackground() async {
    await db.collection('users').doc(me).set({'chatBackground': FieldValue.delete()}, SetOptions(merge: true));
    if (mounted) setState(() => background = '');
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
    children: [
      const Text('الإعدادات', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      const Text('خصص تطبيق غربة بالطريقة اللي تناسبك.', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 18),
      Card(child: SwitchListTile(
        secondary: Icon(dark ? Icons.dark_mode : Icons.light_mode),
        title: const Text('الوضع الليلي'),
        subtitle: const Text('تغيير مظهر التطبيق بالكامل'),
        value: dark,
        onChanged: setDark,
      )),
      const SizedBox(height: 10),
      Card(child: ListTile(
        leading: const Icon(Icons.wallpaper_outlined),
        title: const Text('خلفية المحادثات'),
        subtitle: Text(background.isEmpty ? 'اختار صورة تظهر خلف المحادثات' : 'تم تعيين خلفية مخصصة'),
        trailing: const Icon(Icons.chevron_left),
        onTap: busy ? null : pickBackground,
      )),
      if (background.isNotEmpty) ...[
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(background, height: 130, fit: BoxFit.cover)),
        TextButton.icon(onPressed: clearBackground, icon: const Icon(Icons.delete_outline), label: const Text('إزالة الخلفية')),
      ],
      const SizedBox(height: 10),
      Card(child: ListTile(
        leading: const Icon(Icons.person_add_alt_1),
        title: const Text('إضافة حساب / التبديل إلى حساب آخر'),
        subtitle: const Text('اختار حساب Google آخر للدخول به'),
        trailing: const Icon(Icons.chevron_left),
        onTap: addAccount,
      )),
      const SizedBox(height: 14),
      const Padding(padding: EdgeInsets.all(8), child: Text('الحسابات والأمان', style: TextStyle(fontWeight: FontWeight.bold))),
      Card(child: ListTile(
        leading: const Icon(Icons.info_outline),
        title: const Text('عن غربة'),
        subtitle: const Text('تطبيق للتواصل والمجموعات والقنوات'),
      )),
    ],
  );
}
