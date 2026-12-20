import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'chat.dart';
import 'group.dart';
import 'group_create.dart';
import 'profile.dart';
import 'settings.dart';
import 'notification_service.dart';

final db = FirebaseFirestore.instance;
String get me => FirebaseAuth.instance.currentUser!.uid;
const green = Color(0xFF8DDCFF);
const deepIndigo = Color(0xFF111735);
const skyBlue = Color(0xFF72CFFF);

Route<T> glassZoomRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 420),
  reverseTransitionDuration: const Duration(milliseconds: 320),
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (_, animation, secondary, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: ScaleTransition(
      scale: Tween<double>(begin: .86, end: 1).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: child,
    ),
  ),
);

Widget avatar(Map? u, {double r = 24}) {
  final p = (u?['photo'] ?? '') as String;
  final n = (u?['name'] ?? '?') as String;
  return CircleAvatar(radius: r, backgroundColor: skyBlue.withOpacity(.18), backgroundImage: p.isNotEmpty ? NetworkImage(p) : null,
    child: p.isEmpty ? Text(n.isEmpty ? '?' : n[0], style: TextStyle(color: skyBlue, fontWeight: FontWeight.bold, fontSize: r * .8)) : null);
}

Widget _unreadBadge(int count) {
  if (count <= 0) return const SizedBox.shrink();
  final label = count > 99 ? '99+' : count.toString();
  return Container(
    constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: const BoxDecoration(color: Color(0xFF2E7D32), shape: BoxShape.circle),
    alignment: Alignment.center,
    child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
  );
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
  void initState() {
    super.initState();
    NotificationService.registerDevice();
  }

  @override
  void dispose() { searchController.dispose(); super.dispose(); }

  Future<void> search() async {
    final raw = searchController.text.trim();
    final q = raw.replaceFirst(RegExp(r'^@'), '').toLowerCase();
    if (q.isEmpty || searching) return;
    FocusScope.of(context).unfocus();
    setState(() => searching = true);
    try {
      final userDocs = <String, Map<String,dynamic>>{};
      final groupDocs = <String, Map<String,dynamic>>{};
      final ur = await db.collection('usernames').doc(q).get();
      if (ur.exists) {
        final uid = (ur.data()?['uid'] ?? '').toString();
        if (uid.isNotEmpty) { final d = await db.collection('users').doc(uid).get(); if (d.exists) userDocs[d.id] = d.data()!; }
      }
      final gr = await db.collection('groupUsernames').doc(q).get();
      if (gr.exists) {
        final gid = (gr.data()?['groupId'] ?? '').toString();
        if (gid.isNotEmpty) { final d = await db.collection('groups').doc(gid).get(); if (d.exists) groupDocs[d.id] = d.data()!; }
      }
      final exactUsers = await db.collection('users').where('username', isEqualTo: q).limit(10).get();
      for (final d in exactUsers.docs) { userDocs[d.id] = d.data(); }
      final exactGroups = await db.collection('groups').where('username', isEqualTo: q).limit(10).get();
      for (final d in exactGroups.docs) { groupDocs[d.id] = d.data(); }
      final us = await db.collection('users').orderBy('name').startAt([raw]).endAt(['$raw\uf8ff']).limit(20).get();
      for (final d in us.docs) { userDocs[d.id] = d.data(); }
      final gs = await db.collection('groups').orderBy('name').startAt([raw]).endAt(['$raw\uf8ff']).limit(20).get();
      for (final d in gs.docs) { groupDocs[d.id] = d.data(); }
      if (!mounted) return;
      await showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true,
        builder: (sheet) => SafeArea(child: SizedBox(height: MediaQuery.of(sheet).size.height * .72,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            const Text('نتائج البحث', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (userDocs.isEmpty && groupDocs.isEmpty) const Padding(padding: EdgeInsets.all(28), child: Center(child: Text('ماكو نتائج مطابقة'))),
            if (userDocs.isNotEmpty) ...[
              const Padding(padding: EdgeInsets.only(top: 16, bottom: 8), child: Text('الأشخاص', style: TextStyle(fontWeight: FontWeight.bold))),
              for (final e in userDocs.entries.where((e) => e.key != me))
                ListTile(leading: avatar(e.value), title: Text((e.value['name'] ?? 'مستخدم').toString()),
                  subtitle: Text((e.value['username'] ?? '').toString().isEmpty ? 'حساب غربة' : '@${e.value['username']}'),
                  onTap: () async {
                    final uid = e.key; final chatId = ([me, uid]..sort()).join('_');
                    await db.collection('chats').doc(chatId).set({'members':[me,uid], 'last':'', 'lastAt':FieldValue.serverTimestamp()}, SetOptions(merge:true));
                    if (!mounted) return; Navigator.pop(sheet);
                    Navigator.push(context, glassZoomRoute(ChatPage(other: uid)));
                  }),
            ],
            if (groupDocs.isNotEmpty) ...[
              const Padding(padding: EdgeInsets.only(top: 16, bottom: 8), child: Text('الكروبات والقنوات', style: TextStyle(fontWeight: FontWeight.bold))),
              for (final e in groupDocs.entries)
                ListTile(leading: CircleAvatar(child: const Icon(Icons.groups_outlined)),
                  title: Text((e.value['name'] ?? '').toString()), subtitle: Text(e.value['type'] == 'channel' ? 'قناة' : 'كروب'),
                  onTap: () async {
                    final members = List<String>.from(e.value['members'] ?? []);
                    if (!members.contains(me)) await db.collection('groups').doc(e.key).update({'members':FieldValue.arrayUnion([me])});
                    if (!mounted) return; Navigator.pop(sheet);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => GroupChatPage(groupId: e.key)));
                  }),
            ],
          ]))));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر البحث: $e')));
    } finally { if (mounted) setState(() => searching = false); }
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
        colors: [Color(0xFF111735), Color(0xFF273B78), Color(0xFF287DB8)]), borderRadius: BorderRadius.vertical(bottom: Radius.circular(32))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('محادثاتك', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4), const Text('تواصل مع أصدقائك بكل سهولة', style: TextStyle(color: Color(0xFFD8EFFF))),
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
            filled: true, fillColor: Colors.white.withOpacity(.16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide(color: Colors.white.withOpacity(.28))),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    extendBody: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: tab == 0 ? Column(children: [header(), Expanded(child: conversations())]) : tab == 1 ? const SafeArea(child: ProfilePage()) : const SafeArea(child: SettingsPage()),
    floatingActionButton: tab == 0 ? FloatingActionButton(onPressed: showCreateMenu, backgroundColor: skyBlue,
      foregroundColor: Colors.white, tooltip: 'إنشاء كروب أو قناة', child: const Icon(Icons.edit)) : null,
    bottomNavigationBar: SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 9),
      child: ClipRRect(borderRadius: BorderRadius.circular(28), child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(height: 70, decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? const Color(0xCC18244B) : const Color(0xBFDCEEFF),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withOpacity(.68), width: 1.2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.12), blurRadius: 24, offset: const Offset(0, 8))],
        ), child: Row(children: [
          _glassNavItem(Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'الدردشات', 0),
          _glassNavItem(Icons.person_outline_rounded, Icons.person_rounded, 'حسابي', 1),
          _glassNavItem(Icons.settings_outlined, Icons.settings_rounded, 'الإعدادات', 2),
        ])),
      )),
    )),
  );

  Widget _glassNavItem(IconData icon, IconData activeIcon, String label, int index) {
    final selected = tab == index;
    final color = selected ? const Color(0xFF8BE0FF) : const Color(0xFFB5C9E8);
    return Expanded(child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => setState(() => tab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
        decoration: BoxDecoration(color: selected ? const Color(0x3372CFFF) : Colors.white.withOpacity(.045), borderRadius: BorderRadius.circular(20)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(selected ? activeIcon : icon, color: color, size: 23),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: selected ? FontWeight.w800 : FontWeight.w500)),
        ]),
      ),
    ));
  }

  Widget _glassTile(Widget child) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: ClipRRect(borderRadius: BorderRadius.circular(22), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16), child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white.withOpacity(.13), Colors.white.withOpacity(.045)]), borderRadius: BorderRadius.circular(22), border: Border.all(color: skyBlue.withOpacity(.22))), child: child))));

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
            return _glassTile(ListTile(leading: avatar(data), title: Text(data?['name'] ?? '...'),
              subtitle: Row(children: [
                Expanded(child: Text(m['last'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis)),
                StreamBuilder<QuerySnapshot>(
                  stream: db.collection('chats').doc(d.id).collection('messages').where('to', isEqualTo: me).snapshots(),
                  builder: (context, unread) {
                    final count = unread.data?.docs.where((msg) => (msg.data() as Map<String, dynamic>)['read'] != true).length ?? 0;
                    return _unreadBadge(count);
                  },
                ),
              ]),
              onTap: () => Navigator.push(c, glassZoomRoute(ChatPage(other: other)))));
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
          return _glassTile(ListTile(
            leading: CircleAvatar(
              backgroundColor: skyBlue.withOpacity(.12),
              backgroundImage: (m['photo'] ?? '').toString().isNotEmpty ? NetworkImage(m['photo']) : null,
              child: (m['photo'] ?? '').toString().isEmpty ? Icon(channel ? Icons.campaign_outlined : Icons.groups_2_outlined, color: green) : null,
            ),
            title: Text(m['name'] ?? ''), subtitle: Row(children: [
              Expanded(child: Text('@${m['username'] ?? ''}  •  ${m['last'] ?? (channel ? 'قناة' : 'كروب')}', maxLines: 1, overflow: TextOverflow.ellipsis)),
              StreamBuilder<QuerySnapshot>(
                stream: db.collection('groups').doc(d.id).collection('messages').where('unreadBy', arrayContains: me).snapshots(),
                builder: (context, unread) => _unreadBadge(unread.data?.docs.length ?? 0),
              ),
            ]),
            onTap: () => Navigator.push(c, glassZoomRoute(GroupChatPage(groupId: d.id)))));
        }).toList());
      }),
  ]);
}
