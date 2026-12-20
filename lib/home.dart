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
    extendBody: true, backgroundColor: const Color(0xFF090F25),
    body: tab == 0 || tab == 1 ? Column(children: [header(), Expanded(child: conversations(recentOnly: tab == 1))])
      : tab == 2 ? const SafeArea(child: ContactsView()) : const SafeArea(child: SettingsPage()),
    floatingActionButton: tab <= 1 ? FloatingActionButton(onPressed: showCreateMenu, backgroundColor: const Color(0xFF48BFFF), foregroundColor: Colors.white, tooltip: 'إنشاء كروب أو قناة', child: const Icon(Icons.add_comment_rounded)) : null,
    bottomNavigationBar: SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: ClipRRect(borderRadius: BorderRadius.circular(30), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Container(height: 76, decoration: BoxDecoration(color: const Color(0xD91A2852), borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0x99B8E9FF), width: 1.25),
          boxShadow: [BoxShadow(color: const Color(0xFF42BFFF).withOpacity(.16), blurRadius: 26, offset: const Offset(0, 7))]),
          child: Row(children: [
            _glassNavItem(Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'الرسائل', 0),
            _glassNavItem(Icons.history_rounded, Icons.history_rounded, 'الأخيرة', 1),
            _glassNavItem(Icons.people_outline_rounded, Icons.people_rounded, 'الأشخاص', 2),
            _glassNavItem(Icons.settings_outlined, Icons.settings_rounded, 'الإعدادات', 3),
          ])))))),
  );

  Widget _glassNavItem(IconData icon, IconData activeIcon, String label, int index) {
    final selected = tab == index;
    final color = selected ? const Color(0xFF8BE0FF) : const Color(0xFFB9C9E8);
    return Expanded(child: InkWell(borderRadius: BorderRadius.circular(24), onTap: () => setState(() => tab = index),
      child: AnimatedContainer(duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        decoration: BoxDecoration(color: selected ? const Color(0x5543BFFF) : Colors.white.withOpacity(.025),
          borderRadius: BorderRadius.circular(23), border: Border.all(color: selected ? const Color(0x8879D9FF) : Colors.transparent),
          boxShadow: selected ? [BoxShadow(color: const Color(0xFF43BFFF).withOpacity(.18), blurRadius: 16)] : []),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(selected ? activeIcon : icon, color: color, size: 23), const SizedBox(height: 3),
          Text(label, maxLines: 1, style: TextStyle(color: color, fontSize: 10.5, fontWeight: selected ? FontWeight.w900 : FontWeight.w500)),
        ]))));
  }

  Widget _glassTile(Widget child) => Padding(padding: const EdgeInsets.symmetric(vertical: 5),
    child: ClipRRect(borderRadius: BorderRadius.circular(23), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
      child: Container(decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0x332E70B9), Color(0x1AFFFFFF), Color(0x221A2C59)]),
        borderRadius: BorderRadius.circular(23), border: Border.all(color: const Color(0x447FD7FF))), child: child))));

  Widget conversations({bool recentOnly = false}) => StreamBuilder<QuerySnapshot>(
    stream: db.collection('chats').where('members', arrayContains: me).snapshots(),
    builder: (context, chatSnap) => StreamBuilder<QuerySnapshot>(
      stream: db.collection('groups').where('members', arrayContains: me).snapshots(),
      builder: (context, groupSnap) {
        if (chatSnap.hasError || groupSnap.hasError) return const Center(child: Text('تعذر تحميل المحادثات', style: TextStyle(color: Colors.white70)));
        if (!chatSnap.hasData || !groupSnap.hasData) return const Center(child: CircularProgressIndicator(color: skyBlue));
        final items = <Map<String, dynamic>>[];
        for (final d in chatSnap.data!.docs) {
          final m = d.data() as Map<String, dynamic>;
          final members = List<String>.from(m['members'] ?? []);
          final other = members.firstWhere((e) => e != me, orElse: () => '');
          if (other.isNotEmpty) items.add({'kind':'person','id':d.id,'other':other,'data':m,'at':m['lastAt']});
        }
        for (final d in groupSnap.data!.docs) {
          final m = d.data() as Map<String, dynamic>;
          items.add({'kind':m['type'] == 'channel' ? 'channel' : 'group','id':d.id,'data':m,'at':m['lastAt']});
        }
        items.sort((a,b) {
          final aa = a['at']; final bb = b['at'];
          final ad = aa is Timestamp ? aa : Timestamp(0,0);
          final bd = bb is Timestamp ? bb : Timestamp(0,0);
          return bd.compareTo(ad);
        });
        if (recentOnly) {
          final cutoff = DateTime.now().subtract(const Duration(days: 7));
          items.removeWhere((x) => x['at'] is! Timestamp || (x['at'] as Timestamp).toDate().isBefore(cutoff));
        }
        return ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 112), children: [
          Padding(padding: const EdgeInsets.fromLTRB(8, 2, 8, 12), child: Row(children: [
            Text(recentOnly ? 'آخر النشاطات' : 'كل محادثاتك', style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
            const Spacer(), Text('\${items.length}', style: const TextStyle(color: Color(0xFF8BD9FF), fontWeight: FontWeight.bold)),
          ])),
          if (items.isEmpty) Padding(padding: const EdgeInsets.only(top: 55), child: Column(children: [
            const Icon(Icons.forum_rounded, size: 52, color: Color(0xFF6CBCEB)), const SizedBox(height: 12),
            Text(recentOnly ? 'ماكو نشاط حديث' : 'محادثاتك وأشخاصك وكروباتك وقنواتك راح تظهر هنا سوه',
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          ])),
          for (final item in items) _conversationItem(item),
        ]);
      },
    ),
  );

  Widget _conversationItem(Map<String, dynamic> item) {
    final kind = item['kind'] as String;
    final m = item['data'] as Map<String, dynamic>;
    if (kind == 'person') {
      final other = item['other'] as String;
      return FutureBuilder<DocumentSnapshot>(future: db.collection('users').doc(other).get(), builder: (context, userSnap) {
        final u = userSnap.data?.data() as Map?;
        return _glassTile(ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: avatar(u, r: 26),
          title: Text((u?['name'] ?? 'مستخدم').toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          subtitle: Text((m['last'] ?? 'ابدأ المحادثة').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFB9C9E8))),
          trailing: const Icon(Icons.chevron_left_rounded, color: Color(0xFF8BD9FF)),
          onTap: () => Navigator.push(context, glassZoomRoute(ChatPage(other: other)))));
      });
    }
    final channel = kind == 'channel';
    final photo = (m['photo'] ?? '').toString();
    return _glassTile(ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: CircleAvatar(radius: 26, backgroundColor: const Color(0x3348BFFF), backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
        child: photo.isEmpty ? Icon(channel ? Icons.campaign_rounded : Icons.groups_rounded, color: const Color(0xFF8BD9FF)) : null),
      title: Text((m['name'] ?? (channel ? 'قناة' : 'كروب')).toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      subtitle: Text((m['last'] ?? (channel ? 'قناة' : 'كروب')).toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFB9C9E8))),
      trailing: Icon(channel ? Icons.campaign_outlined : Icons.groups_outlined, color: const Color(0xFF8BD9FF)),
      onTap: () => Navigator.push(context, glassZoomRoute(GroupChatPage(groupId: item['id'] as String)))));
  }
}

class ContactsView extends StatelessWidget {
  const ContactsView({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance.collection('users').orderBy('name').snapshots(),
    builder: (context, snap) {
      if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: skyBlue));
      final people = snap.data!.docs.where((d) => d.id != FirebaseAuth.instance.currentUser?.uid).toList();
      return ListView(padding: const EdgeInsets.fromLTRB(14, 24, 14, 110), children: [
        const Padding(padding: EdgeInsets.only(bottom: 16), child: Text('الأشخاص', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900))),
        for (final d in people) _contactTile(context, d),
      ]);
    },
  );
  Widget _contactTile(BuildContext context, QueryDocumentSnapshot d) {
    final u = d.data() as Map<String, dynamic>;
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: ClipRRect(borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(decoration: BoxDecoration(color: const Color(0x222F70B9), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0x337FD7FF))),
          child: ListTile(leading: avatar(u, r: 25),
            title: Text((u['name'] ?? 'مستخدم').toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            subtitle: Text('@\${u['username'] ?? ''}', style: const TextStyle(color: Color(0xFFB9C9E8))),
            trailing: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF8BD9FF)),
            onTap: () async {
              final current = FirebaseAuth.instance.currentUser!.uid;
              final id = ([current, d.id]..sort()).join('_');
              await FirebaseFirestore.instance.collection('chats').doc(id).set({'members':[current,d.id], 'last':'', 'lastAt':FieldValue.serverTimestamp()}, SetOptions(merge:true));
              if (!context.mounted) return;
              Navigator.push(context, glassZoomRoute(ChatPage(other: d.id)));
            }))))));
  }
}
