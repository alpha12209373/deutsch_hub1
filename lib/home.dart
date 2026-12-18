import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'chat.dart';
import 'group.dart';
import 'profile.dart';

final db = FirebaseFirestore.instance;
String get me => FirebaseAuth.instance.currentUser!.uid;
const green = Color(0xFF2E7D32);

Widget avatar(Map? u, {double r = 24}) {
  final p = (u?['photo'] ?? '') as String;
  final n = (u?['name'] ?? '?') as String;
  return CircleAvatar(radius: r, backgroundColor: green.withOpacity(.15), backgroundImage: p.isNotEmpty ? NetworkImage(p) : null,
    child: p.isEmpty ? Text(n.isEmpty ? '?' : n[0], style: TextStyle(color: green, fontWeight: FontWeight.bold, fontSize: r * .8)) : null);
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home> {
  int tab = 0;

  Future<void> search() async {
    final t = TextEditingController();
    final q = await showDialog<String>(context: context, builder: (c) => AlertDialog(
      title: const Text('ابحث عن شخص باليوزر'),
      content: TextField(controller: t, autofocus: true, textDirection: TextDirection.ltr,
        decoration: const InputDecoration(prefixText: '@', hintText: 'username', border: OutlineInputBorder())),
      actions: [FilledButton(onPressed: () => Navigator.pop(c, t.text.trim().toLowerCase().replaceAll('@', '')), child: const Text('بحث'))],
    ));
    if (q == null || q.isEmpty) return;
    final d = await db.collection('usernames').doc(q).get();
    if (!mounted) return;
    if (!d.exists) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ما لكيت هالمستخدم'))); return; }
    final uid = d['uid'] as String;
    if (uid != me) Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(other: uid)));
  }

  Future<void> createSpace(String type) async {
    final name = TextEditingController(), about = TextEditingController(), membersText = TextEditingController();
    final values = await showDialog<List<String>>(context: context, builder: (c) => AlertDialog(
      title: Text(type == 'channel' ? 'إنشاء قناة' : 'إنشاء كروب'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: about, maxLines: 2, decoration: const InputDecoration(labelText: 'الوصف (اختياري)', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: membersText, textDirection: TextDirection.ltr,
          decoration: const InputDecoration(labelText: 'يوزرات الأعضاء (اختياري)', hintText: 'user1, user2', border: OutlineInputBorder())),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
        FilledButton(onPressed: () { if (name.text.trim().isNotEmpty) Navigator.pop(c, [name.text.trim(), about.text.trim(), membersText.text.trim()]); }, child: const Text('إنشاء')),
      ],
    ));
    if (values == null || !mounted) return;
    try {
      final members = <String>{me};
      for (final raw in values[2].split(',')) {
        final u = raw.trim().toLowerCase().replaceAll('@', '');
        if (u.isEmpty) continue;
        final found = await db.collection('usernames').doc(u).get();
        if (found.exists) members.add(found['uid'] as String);
      }
      await db.collection('groups').add({
        'name': values[0], 'about': values[1], 'type': type, 'owner': me, 'members': members.toList(),
        'createdAt': FieldValue.serverTimestamp(), 'last': type == 'channel' ? 'تم إنشاء القناة' : 'تم إنشاء الكروب',
        'lastAt': FieldValue.serverTimestamp(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(type == 'channel' ? 'تم إنشاء القناة' : 'تم إنشاء الكروب')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر الإنشاء: ' + e.toString())));
    }
  }

  void showCreateMenu() => showModalBottomSheet(context: context, showDragHandle: true, builder: (c) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
    ListTile(leading: const Icon(Icons.group_add), title: const Text('إنشاء كروب'), onTap: () { Navigator.pop(c); createSpace('group'); }),
    ListTile(leading: const Icon(Icons.campaign_outlined), title: const Text('إنشاء قناة'), onTap: () { Navigator.pop(c); createSpace('channel'); }),
  ])));

  Widget header() {
    final n = (FirebaseAuth.instance.currentUser?.displayName ?? '').split(' ').first;
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 22),
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
        colors: [Color(0xFF1B5E20), Color(0xFF43A047)]), borderRadius: BorderRadius.vertical(bottom: Radius.circular(32))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('هلا $n 👋', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4), const Text('وين ما تروح، أهلك وياك', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 16),
        InkWell(onTap: search, borderRadius: BorderRadius.circular(30), child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
          child: const Row(children: [Icon(Icons.search, color: Colors.black45), SizedBox(width: 10),
            Text('ابحث عن شخص بـ @اليوزر', style: TextStyle(color: Colors.black45))]))),
      ]),
    );
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    extendBody: true,
    body: AnimatedSwitcher(duration: const Duration(milliseconds: 300),
      child: tab == 0 ? Column(key: const ValueKey(0), children: [header(), Expanded(child: conversations())])
        : SafeArea(key: const ValueKey(1), child: const ProfilePage())),
    floatingActionButton: tab == 0 ? FloatingActionButton(onPressed: showCreateMenu, backgroundColor: green,
      foregroundColor: Colors.white, tooltip: 'إنشاء كروب أو قناة', child: const Icon(Icons.edit)) : null,
    bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'الدردشات'),
        NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
      ]),
  );

  Widget conversations() => ListView(padding: const EdgeInsets.fromLTRB(12, 14, 12, 100), children: [
    const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: Text('المحادثات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17))),
    StreamBuilder<QuerySnapshot>(stream: db.collection('chats').where('members', arrayContains: me).snapshots(),
      builder: (c, s) {
        if (s.hasError) return Padding(padding: const EdgeInsets.all(12), child: Text('تعذر تحميل المحادثات: ' + s.error.toString()));
        if (!s.hasData) return const Padding(padding: EdgeInsets.all(14), child: Center(child: CircularProgressIndicator()));
        final docs = s.data!.docs;
        if (docs.isEmpty) return const Padding(padding: EdgeInsets.all(12), child: Text('ابحث عن صديقك بيوزره حتى تبدي محادثة'));
        return Column(children: docs.map((d) {
          final m = d.data() as Map<String,dynamic>;
          final other = (m['members'] as List).firstWhere((e) => e != me) as String;
          return FutureBuilder<DocumentSnapshot>(future: db.collection('users').doc(other).get(), builder: (c,u) {
            final data = u.data?.data() as Map?;
            return Card(elevation: 0, child: ListTile(leading: avatar(data), title: Text(data?['name'] ?? '...'),
              subtitle: Text(m['last'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => ChatPage(other: other)))));
          });
        }).toList());
      }),
    const Padding(padding: EdgeInsets.fromLTRB(8, 18, 8, 4), child: Text('الكروبات والقنوات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17))),
    StreamBuilder<QuerySnapshot>(stream: db.collection('groups').where('members', arrayContains: me).snapshots(),
      builder: (c,s) {
        if (s.hasError) return Padding(padding: const EdgeInsets.all(12), child: Text('تعذر تحميل الكروبات: ' + s.error.toString()));
        if (!s.hasData) return const Padding(padding: EdgeInsets.all(14), child: Center(child: CircularProgressIndicator()));
        final docs = s.data!.docs;
        if (docs.isEmpty) return const Padding(padding: EdgeInsets.all(12), child: Text('ما عندك كروبات أو قنوات بعد'));
        return Column(children: docs.map((d) {
          final m = d.data() as Map<String,dynamic>;
          final channel = m['type'] == 'channel';
          return Card(elevation: 0, child: ListTile(
            leading: CircleAvatar(backgroundColor: green.withOpacity(.12), child: Icon(channel ? Icons.campaign_outlined : Icons.groups_2_outlined, color: green)),
            title: Text(m['name'] ?? ''), subtitle: Text(m['last'] ?? (channel ? 'قناة' : 'كروب'), maxLines: 1),
            onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => GroupChatPage(groupId: d.id)))));
        }).toList());
      }),
  ]);
}
