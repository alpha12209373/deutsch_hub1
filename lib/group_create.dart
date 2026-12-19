import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'home.dart';

class CreateGroupPage extends StatefulWidget {
  final String type;
  const CreateGroupPage({super.key, required this.type});
  @override
  State<CreateGroupPage> createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final name = TextEditingController();
  final username = TextEditingController();
  final about = TextEditingController();
  XFile? picked;
  bool saving = false;

  bool get channel => widget.type == 'channel';

  @override
  void dispose() {
    name.dispose();
    username.dispose();
    about.dispose();
    super.dispose();
  }

  Future<void> choosePhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 88);
    if (x != null && mounted) setState(() => picked = x);
  }

  Future<void> create() async {
    if (saving) return;
    final n = name.text.trim();
    final u = username.text.trim().toLowerCase().replaceAll('@', '');
    if (n.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب اسم الكروب أولاً')));
      return;
    }
    if (!RegExp(r'^[a-z][a-z0-9_]{3,29}$').hasMatch(u)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اليوزر لازم يبدي بحرف إنكليزي ويكون 4-30 حرف أو رقم أو _')));
      return;
    }
    setState(() => saving = true);
    try {
      final groupRef = db.collection('groups').doc();
      final usernameRef = db.collection('groupUsernames').doc(u);
      await db.runTransaction((t) async {
        final existing = await t.get(usernameRef);
        if (existing.exists) throw Exception('هذا اليوزر مستخدم، اختار يوزر ثاني');
        t.set(groupRef, {
          'name': n,
          'username': u,
          'photo': '',
          'about': about.text.trim(),
          'type': widget.type,
          'owner': me,
          'members': [me],
          'createdAt': FieldValue.serverTimestamp(),
          'last': channel ? 'تم إنشاء القناة' : 'تم إنشاء الكروب',
          'lastAt': FieldValue.serverTimestamp(),
        });
        t.set(usernameRef, {'groupId': groupRef.id, 'owner': me, 'type': widget.type});
      });
      if (picked != null) {
        final storageRef = FirebaseStorage.instance.ref('group-images/${groupRef.id}.jpg');
        await storageRef.putFile(File(picked!.path));
        final photo = await storageRef.getDownloadURL();
        await groupRef.update({'photo': photo});
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(channel ? 'تم إنشاء القناة بنجاح' : 'تم إنشاء الكروب بنجاح')));
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر الإنشاء: ${e.toString().replaceFirst('Exception: ', '')}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFF2E7D32);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(channel ? 'إنشاء قناة جديدة' : 'إنشاء كروب جديد', style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Center(
              child: GestureDetector(
                onTap: saving ? null : choosePhoto,
                child: Stack(children: [
                  Container(
                    width: 116, height: 116,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(.10),
                      shape: BoxShape.circle,
                      border: Border.all(color: accent.withOpacity(.25), width: 2),
                      image: picked == null ? null : DecorationImage(image: FileImage(File(picked!.path)), fit: BoxFit.cover),
                    ),
                    child: picked == null ? Icon(channel ? Icons.campaign_outlined : Icons.groups_2_outlined, size: 52, color: accent) : null,
                  ),
                  const Positioned(bottom: 0, right: 0, child: CircleAvatar(radius: 19, backgroundColor: Color(0xFF2E7D32), child: Icon(Icons.camera_alt, color: Theme.of(context).colorScheme.surface, size: 19))),
                ]),
              ),
            ),
            const SizedBox(height: 10),
            const Center(child: Text('اضغط على الصورة لاختيار صورة', style: TextStyle(color: Colors.black54))),
            const SizedBox(height: 28),
            _field(name, 'اسم ${channel ? "القناة" : "الكروب"}', Icons.edit_outlined),
            const SizedBox(height: 14),
            _field(username, 'اسم المستخدم', Icons.alternate_email, ltr: true, prefix: '@'),
            Padding(padding: const EdgeInsets.only(top: 7, bottom: 18), child: Text('يوزر فريد حتى يگدرون يلكون ${channel ? "القناة" : "الكروب"} بالبحث.', textDirection: TextDirection.rtl, style: const TextStyle(color: Colors.black54, fontSize: 12))),
            _field(about, 'الوصف (اختياري)', Icons.info_outline, max: 3),
            const SizedBox(height: 28),
            SizedBox(height: 54, child: FilledButton.icon(
              onPressed: saving ? null : create,
              icon: saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check),
              label: Text(saving ? 'جاري الإنشاء...' : 'إنشاء ${channel ? "القناة" : "الكروب"}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: FilledButton.styleFrom(backgroundColor: accent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            )),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, IconData icon, {bool ltr = false, String? prefix, int max = 1}) {
    return TextField(
      controller: controller,
      textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
      maxLines: max,
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefix,
        prefixIcon: Icon(icon, color: const Color(0xFF2E7D32)),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: Color(0xFFE1E8E2))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5)),
      ),
    );
  }
}


class CreateSpaceChooserPage extends StatelessWidget {
  const CreateSpaceChooserPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    appBar: AppBar(title: const Text('إنشاء جديد'), centerTitle: true, backgroundColor: const Color(0xFFF5F7F5)),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const SizedBox(height: 12),
      const Text('شنو تحب تنشئ؟', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('اختار كروب تجمع بيه أصدقاءك أو قناة تنشر بيها للمتابعين.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, height: 1.5)),
      const SizedBox(height: 28),
      _choice(context, type: 'group', title: 'كروب جديد', subtitle: 'محادثة جماعية إلك ولأصدقائك', icon: Icons.groups_rounded),
      const SizedBox(height: 16),
      _choice(context, type: 'channel', title: 'قناة جديدة', subtitle: 'انشر الأخبار والتحديثات للمتابعين', icon: Icons.campaign_rounded),
    ]),
  );

  Widget _choice(BuildContext context, {required String type, required String title, required String subtitle, required IconData icon}) =>
    Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: Color(0xFFE3EAE4))),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CreateGroupPage(type: type))),
        child: Padding(padding: const EdgeInsets.all(22), child: Row(children: [
          CircleAvatar(radius: 29, backgroundColor: const Color(0x1A2E7D32), child: Icon(icon, color: const Color(0xFF2E7D32), size: 30)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(color: Colors.black54)),
          ])),
          const Icon(Icons.arrow_forward_ios_rounded, size: 17, color: Color(0xFF2E7D32)),
        ])),
      ),
    );
}
