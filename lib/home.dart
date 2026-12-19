import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'chat.dart';
import 'group.dart';
import 'group_create.dart';
import 'profile.dart';
import 'settings.dart';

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
  final searchController = TextEditingController();
  bool searching = false;

  @override
  void dispose() { searchController.dispose(); super.dispose(); }

  Future<void> search() async {
    final q = searchController.text.trim();
    if (q.isEmpty || searching) return;
    FocusScope.of(context).unfocus();
    setState(() => searching = true);
    try {
      final users = await db.collection('users').orderBy('name').startAt([q]).endAt(['$q\uf8ff']).limit(20).get();
      final groups = await db.collection('groups').orderBy('name').startAt([q]).endAt(['$q\uf8ff']).limit(20).get();
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context, isScrollControlled: true, showDragHandle: true,
        builder: (sheet) => SafeArea(
          child: SizedBox(height: MediaQuery.of(sheet).size.height * .72,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              const Text('نتائج البحث', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              if (users.docs.isEmpty && groups.docs.isEmpty)
                const Padding(padding: EdgeInsets.all(28), child: Center(child: Text('ماكو نتائج مطابقة'))),
              if (users.docs.isNotEmpty) ...[
                const Padding(padding: EdgeInsets.only(top: 16, bottom: 8), child: Text('الأشخاص', style: TextStyle(fontWeight: FontWeight.bold))),
                for (final d in users.docs.where((x) => x.id != me))
                  ListTile(
                    leading: avatar(d.data()),
                    title: Text(d.data()['name'] ?? 'مستخدم'),
                    subtitle: Text((d.data()['username'] ?? '').toString().isEmpty ? 'حساب غربة' : '@${d.data()['username']}'),
                    onTap: () async {
                      final uid = d.id;
                      final chatId = ([me, uid]..sort()).join('_');
                      await db.collection('chats').doc(chatId).set({'members': [me, uid], 'last': '', 'lastAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
                      if (!mounted) return;
                      Navigator.pop(sheet);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(other: uid)));
                    },
                  ),
              ],
              if (groups.docs.isNotEmpty) ...[
                const Padding(padding: EdgeInsets.only(top: 16, bottom: 8), child: Text('الكروبات والقنوات', style: TextStyle(fontWeight: FontWeight.bold))),
                for (final d in groups.docs)
                  ListTile(
                    leading: CircleAvatar(backgroundImage: (d.data()['photo'] ?? '').toString().isNotEmpty ? NetworkImage(d.data()['photo']) : null, child: (d.data()['photo'] ?? '').toString().isEmpty ? const Icon(Icons.groups_outlined) : null),
                    title: Text(d.data()['name'] ?? ''),
                    subtitle: Text(d.data()['type'] == 'channel' ? 'قناة' : 'كروب'),
                    onTap: () async {
                      final members = List<String>.from(d.data()['members'] ?? []);
                      if (!members.contains(me)) await db.collection('groups').doc(d.id).update({'members': FieldValue.arrayUnion([me])});
                      if (!mounted) return;
                      Navigator.pop(sheet);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => GroupChatPage(groupId: d.id)));
                    },
                  ),
              ],
            ]),
          ),
        ),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر البحث: $e')));
    } finally {
      if (mounted) setState(() => searching = false);
    }
  }

  Future<void> createSpace(String type) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => CreateGroupPage(type: type)));
  }

  void showCreateMenu() => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateSpaceChooserPage()));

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
        TextField(
          controller: searchController,
          textDirection: TextDirection.ltr,
          onSubmitted: (_) => search(),
          decoration: InputDecoration(
            hintText: 'بحث',
            prefixIcon: const Icon(Icons.search, color: green),
            suffixIcon: searching
              ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)))
              : IconButton(onPressed: search, icon: const Icon(Icons.arrow_forward, color: green)),
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    extendBody: true,
    backgroundColor: const Color(0xFFF5F7F5),
    body: tab == 0 ? Column(children: [header(), Expanded(child: conversations())]) : tab == 1 ? const SafeArea(child: ProfilePage()) : const SafeArea(child: SettingsPage()),
    floatingActionButton: tab == 0 ? FloatingActionButton(onPressed: showCreateMenu, backgroundColor: green,
      foregroundColor: Colors.white, tooltip: 'إنشاء كروب أو قناة', child: const Icon(Icons.edit)) : null,
    bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'الدردشات'),
        NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
        NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'الإعدادات'),
      ]),
  );

  Widget conversations() => ListView(padding: const EdgeInsets.fromLTRB(12, 14, 12, 100), children: [
    const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: Text('المحادثات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17))),
    StreamBuilder<QuerySnapshot>(stream: db.collection('chats').where('members', arrayContains: me).snapshots(),
      builder: (c, s) {
        if (s.hasError) return Padding(padding: const EdgeInsets.all(12), child: Text('تعذر تحميل المحادثات: ' + s.error.toString()));
        if (!s.hasData) return const SizedBox.shrink();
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
            leading: CircleAvatar(
              backgroundColor: green.withOpacity(.12),
              backgroundImage: (m['photo'] ?? '').toString().isNotEmpty ? NetworkImage(m['photo']) : null,
              child: (m['photo'] ?? '').toString().isEmpty ? Icon(channel ? Icons.campaign_outlined : Icons.groups_2_outlined, color: green) : null,
            ),
            title: Text(m['name'] ?? ''), subtitle: Text('@${m['username'] ?? ''}  •  ${m['last'] ?? (channel ? 'قناة' : 'كروب')}', maxLines: 1),
            onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => GroupChatPage(groupId: d.id)))));
        }).toList());
      }),
  ]);
}
