import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'home.dart';

class GroupChatPage extends StatefulWidget {
  final String groupId;
  const GroupChatPage({super.key, required this.groupId});
  @override
  State<GroupChatPage> createState() => _GroupChatPageState();
}
class _GroupChatPageState extends State<GroupChatPage> {
  final text = TextEditingController();
  bool sending = false;
  @override
  void dispose() { text.dispose(); super.dispose(); }

  Future<void> send(DocumentSnapshot group) async {
    final value = text.text.trim();
    if (value.isEmpty || sending) return;
    final data = group.data() as Map<String,dynamic>;
    if (data['type'] == 'channel' && data['owner'] != me) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('النشر بالقناة للمالك فقط حالياً')));
      return;
    }
    setState(() => sending = true); text.clear();
    try {
      final ref = db.collection('groups').doc(widget.groupId);
      final members = List<String>.from(data['members'] ?? []);
      await ref.collection('messages').add({'text': value, 'from': me, 'at': FieldValue.serverTimestamp(), 'unreadBy': members.where((uid) => uid != me).toList()});
      await ref.update({'last': value, 'lastAt': FieldValue.serverTimestamp()});
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إرسال الرسالة: ' + e.toString())));
    } finally { if (mounted) setState(() => sending = false); }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<DocumentSnapshot>(
    stream: db.collection('groups').doc(widget.groupId).snapshots(),
    builder: (context, snap) {
      if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      if (!snap.data!.exists) return const Scaffold(body: Center(child: Text('هذا الكروب غير متاح')));
      final g = snap.data!; final info = g.data() as Map<String,dynamic>;
      final channel = info['type'] == 'channel'; final canPost = !channel || info['owner'] == me;
      return Scaffold(appBar: AppBar(title: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GroupInfoPage(groupId: widget.groupId))),
        child: Row(children: [
          CircleAvatar(radius: 19, backgroundColor: green.withOpacity(.12),
            backgroundImage: (info['photo'] ?? '').toString().isNotEmpty ? NetworkImage(info['photo']) : null,
            child: (info['photo'] ?? '').toString().isEmpty ? Icon(channel ? Icons.campaign_outlined : Icons.groups_2_outlined, color: green) : null),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(info['name'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
            Text('@${info['username'] ?? ''}  •  ${channel ? "قناة" : "كروب"}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
          ])),
        ]),
      ),
      actions: [
        IconButton(tooltip: 'معلومات وتعديل', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GroupInfoPage(groupId: widget.groupId))), icon: const Icon(Icons.info_outline)),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (v) async {
            if (v == 'mute') {
              final ref = db.collection('users').doc(me);
              final snap = await ref.get();
              final muted = List<String>.from(snap.data()?['mutedGroups'] ?? []);
              if (muted.contains(widget.groupId)) { muted.remove(widget.groupId); } else { muted.add(widget.groupId); }
              await ref.set({'mutedGroups': muted}, SetOptions(merge: true));
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(muted.contains(widget.groupId) ? 'تم كتم المجموعة' : 'تم إلغاء الكتم')));
            } else if (v == 'leave') {
              final yes = await showDialog<bool>(context: context, builder: (x) => AlertDialog(
                title: const Text('مغادرة المجموعة؟'), content: const Text('راح تختفي المجموعة من قائمة محادثاتك.'),
                actions: [TextButton(onPressed: () => Navigator.pop(x, false), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(x, true), child: const Text('مغادرة'))]));
              if (yes == true) {
                await db.collection('groups').doc(widget.groupId).update({'members': FieldValue.arrayRemove([me])});
                if (mounted) Navigator.pop(context);
              }
            } else if (v == 'report') {
              final reason = await showDialog<String>(context: context, builder: (x) {
                String selected = 'محتوى مزعج أو مخالف';
                return StatefulBuilder(builder: (x, set) => AlertDialog(
                  title: const Text('الإبلاغ عن المجموعة'),
                  content: DropdownButtonFormField<String>(value: selected, items: const [
                    DropdownMenuItem(value: 'محتوى مزعج أو مخالف', child: Text('محتوى مزعج أو مخالف')),
                    DropdownMenuItem(value: 'احتيال أو انتحال', child: Text('احتيال أو انتحال')),
                    DropdownMenuItem(value: 'محتوى غير مناسب', child: Text('محتوى غير مناسب')),
                    DropdownMenuItem(value: 'سبب آخر', child: Text('سبب آخر')),
                  ], onChanged: (v) => set(() => selected = v ?? selected)),
                  actions: [TextButton(onPressed: () => Navigator.pop(x), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(x, selected), child: const Text('إرسال'))]));
              });
              if (reason != null) {
                await db.collection('groupReports').add({'groupId': widget.groupId, 'reporter': me, 'reason': reason, 'createdAt': FieldValue.serverTimestamp()});
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال البلاغ، شكراً لمساعدتنا')));
              }
            }
          },
          itemBuilder: (x) => const [
            PopupMenuItem(value: 'mute', child: ListTile(dense: true, leading: Icon(Icons.notifications_off_outlined), title: Text('كتم / إلغاء الكتم'))),
            PopupMenuItem(value: 'leave', child: ListTile(dense: true, leading: Icon(Icons.logout), title: Text('مغادرة الكروب أو القناة'))),
            PopupMenuItem(value: 'report', child: ListTile(dense: true, leading: Icon(Icons.flag_outlined), title: Text('إبلاغ'))),
          ],
        ),
      ],
      ), body: StreamBuilder<DocumentSnapshot>(
        stream: db.collection('users').doc(me).snapshots(),
        builder: (context, prefs) {
          final bg = ((prefs.data?.data() as Map?)?['chatBackground'] ?? '').toString();
          return Container(
            decoration: bg.isEmpty ? null : BoxDecoration(
              image: DecorationImage(image: NetworkImage(bg), fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black.withOpacity(.12), BlendMode.darken)),
            ),
            child: Column(children: [
        Expanded(child: StreamBuilder<QuerySnapshot>(
          stream: db.collection('groups').doc(widget.groupId).collection('messages').orderBy('at', descending: true).snapshots(),
          builder: (context, s) {
            if (s.hasError) return Center(child: Text('تعذر تحميل الرسائل: ' + s.error.toString()));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            if (s.data!.docs.isEmpty) return const Center(child: Text('ابدأ أول رسالة هنا'));
            for (final d in s.data!.docs) {
              final message = d.data() as Map<String,dynamic>;
              final unreadBy = List<String>.from(message['unreadBy'] ?? []);
              if (message['from'] != me && unreadBy.contains(me)) {
                d.reference.update({'unreadBy': FieldValue.arrayRemove([me])}).catchError((_) {});
              }
            }
            return ListView(reverse: true, padding: const EdgeInsets.all(10), children: s.data!.docs.map((d) {
              final m = d.data() as Map<String,dynamic>; final mine = m['from'] == me;
              return Align(alignment: mine ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                child: Container(margin: const EdgeInsets.symmetric(vertical: 4), padding: const EdgeInsets.all(12),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .78),
                  decoration: BoxDecoration(color: mine ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14)), child: Text(m['text'] ?? '')));
            }).toList());
          })),
        if (canPost) SafeArea(child: Padding(padding: const EdgeInsets.all(8), child: Row(children: [
          Expanded(child: TextField(controller: text, decoration: InputDecoration(hintText: 'اكتب رسالة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(24))),
            onSubmitted: (_) => send(g))),
          IconButton.filled(onPressed: sending ? null : () => send(g), icon: const Icon(Icons.send)),
        ]))) else const Padding(padding: EdgeInsets.all(12), child: Text('النشر في هذه القناة متاح للمالك فقط')),
      ]),
          );
        },
      ));
    });
}


class GroupInfoPage extends StatefulWidget {
  final String groupId;
  const GroupInfoPage({super.key, required this.groupId});
  @override
  State<GroupInfoPage> createState() => _GroupInfoPageState();
}

class _GroupInfoPageState extends State<GroupInfoPage> {
  final name = TextEditingController();
  final username = TextEditingController();
  final about = TextEditingController();
  XFile? picked;
  String photo = '';
  String oldUsername = '';
  String owner = '';
  String type = 'group';
  bool loaded = false, saving = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final d = await db.collection('groups').doc(widget.groupId).get();
      if (!mounted || !d.exists) return;
      final m = d.data()!;
      name.text = m['name'] ?? '';
      username.text = m['username'] ?? '';
      oldUsername = username.text;
      about.text = m['about'] ?? '';
      photo = m['photo'] ?? '';
      owner = m['owner'] ?? '';
      type = m['type'] ?? 'group';
      setState(() => loaded = true);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر تحميل معلومات الكروب')));
    }
  }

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

  Future<void> save() async {
    if (saving) return;
    final n = name.text.trim();
    final u = username.text.trim().toLowerCase().replaceAll('@', '');
    if (n.isEmpty || !RegExp(r'^[a-z][a-z0-9_]{3,29}$').hasMatch(u)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تأكد من الاسم واليوزر؛ اليوزر 4-30 حرف ويبدأ بحرف إنكليزي')));
      return;
    }
    setState(() => saving = true);
    try {
      String newPhoto = photo;
      if (picked != null) {
        final ref = FirebaseStorage.instance.ref('group-images/${widget.groupId}.jpg');
        await ref.putFile(File(picked!.path));
        newPhoto = await ref.getDownloadURL();
      }
      final groupRef = db.collection('groups').doc(widget.groupId);
      final newUserRef = db.collection('groupUsernames').doc(u);
      final oldUserRef = db.collection('groupUsernames').doc(oldUsername);
      await db.runTransaction((t) async {
        final groupSnap = await t.get(groupRef);
        final newSnap = u == oldUsername ? null : await t.get(newUserRef);
        final oldSnap = u == oldUsername ? null : await t.get(oldUserRef);
        if (!groupSnap.exists || groupSnap.data()?['owner'] != me) throw Exception('فقط مالك الكروب يگدر يعدّل المعلومات');
        if (newSnap != null && newSnap.exists && newSnap.data()?['groupId'] != widget.groupId) {
          throw Exception('هذا اليوزر مستخدم، اختار غيره');
        }
        t.update(groupRef, {'name': n, 'username': u, 'about': about.text.trim(), 'photo': newPhoto});
        if (u != oldUsername) {
          if (oldSnap != null && oldSnap.exists && oldSnap.data()?['owner'] == me) t.delete(oldUserRef);
          t.set(newUserRef, {'groupId': widget.groupId, 'owner': me, 'type': type});
        }
      });
      if (!mounted) return;
      setState(() { photo = newPhoto; oldUsername = u; picked = null; saving = false; });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث معلومات الكروب')));
    } catch (e) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر الحفظ: ${e.toString().replaceFirst('Exception: ', '')}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final isOwner = owner == me;
    final isChannel = type == 'channel';
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('معلومات المجموعة')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Center(child: GestureDetector(
          onTap: isOwner && !saving ? choosePhoto : null,
          child: Stack(children: [
            CircleAvatar(radius: 58, backgroundColor: green.withOpacity(.12),
              backgroundImage: picked != null ? FileImage(File(picked!.path)) : (photo.isNotEmpty ? NetworkImage(photo) : null) as ImageProvider?,
              child: picked == null && photo.isEmpty ? Icon(isChannel ? Icons.campaign_outlined : Icons.groups_2_outlined, color: green, size: 48) : null),
            if (isOwner) const Positioned(bottom: 0, right: 0, child: CircleAvatar(radius: 18, backgroundColor: green, child: Icon(Icons.camera_alt, color: Colors.white, size: 18))),
          ]),
        )),
        const SizedBox(height: 10),
        Center(child: Text(isOwner ? 'اضغط على الصورة لتغييرها' : 'صورة ${isChannel ? 'القناة' : 'الكروب'}', style: const TextStyle(color: Colors.black54))),
        const SizedBox(height: 28),
        _infoField(name, 'الاسم', Icons.edit_outlined, enabled: isOwner),
        const SizedBox(height: 14),
        _infoField(username, 'اليوزر', Icons.alternate_email, enabled: isOwner, ltr: true, prefix: '@'),
        const SizedBox(height: 14),
        _membersSection(),
        const SizedBox(height: 14),
        _infoField(about, 'الوصف', Icons.info_outline, enabled: isOwner, max: 3),
        if (isOwner) ...[
          const SizedBox(height: 24),
          SizedBox(height: 52, child: FilledButton.icon(
            onPressed: saving ? null : save,
            icon: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save_outlined),
            label: Text(saving ? 'جاري الحفظ...' : 'حفظ التعديلات'),
            style: FilledButton.styleFrom(backgroundColor: green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          )),
        ] else
          const Padding(padding: EdgeInsets.all(12), child: Text('تعديل معلومات الكروب متاح للمالك فقط', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54))),
      ]),
    );
  }

  Widget _membersSection() => StreamBuilder<DocumentSnapshot>(
    stream: db.collection('groups').doc(widget.groupId).snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData || !snapshot.data!.exists) return const SizedBox.shrink();
      final group = snapshot.data!.data() as Map<String, dynamic>;
      final members = List<String>.from(group['members'] ?? []);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.groups_2_outlined, color: green),
          const SizedBox(width: 8),
          Text('الأعضاء (${members.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 8),
        if (members.isEmpty) const Text('ماكو أعضاء حالياً'),
        for (final uid in members)
          FutureBuilder<DocumentSnapshot>(
            future: db.collection('users').doc(uid).get(),
            builder: (context, userSnapshot) {
              final user = userSnapshot.data?.data() as Map?;
              final username = (user?['username'] ?? '').toString();
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: avatar(user, r: 21),
                title: Text((user?['name'] ?? 'مستخدم').toString()),
                subtitle: Text(username.isEmpty ? 'عضو في غربة' : '@$username'),
                trailing: uid == group['owner'] ? const Chip(label: Text('المالك'), visualDensity: VisualDensity.compact) : null,
              );
            },
          ),
      ]);
    },
  );
  Widget _infoField(TextEditingController controller, String label, IconData icon, {bool enabled = true, bool ltr = false, String? prefix, int max = 1}) =>
    TextField(controller: controller, enabled: enabled, textDirection: ltr ? TextDirection.ltr : TextDirection.rtl, maxLines: max,
      decoration: InputDecoration(labelText: label, prefixText: prefix, prefixIcon: Icon(icon, color: green), filled: true,
        fillColor: enabled ? Colors.white : const Color(0xFFEFF1EF), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)));
}
