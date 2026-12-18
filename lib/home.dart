import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'chat.dart';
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
    final q = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('ابحث عن مهاجر بيوزره'),
        content: TextField(controller: t, autofocus: true, textDirection: TextDirection.ltr, decoration: const InputDecoration(prefixText: '@', border: OutlineInputBorder())),
        actions: [FilledButton(onPressed: () => Navigator.pop(c, t.text.trim().toLowerCase().replaceAll('@', '')), child: const Text('بحث'))],
      ),
    );
    if (q == null || q.isEmpty) return;
    final d = await db.collection('usernames').doc(q).get();
    if (!mounted) return;
    if (!d.exists) {\n      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ما لكيت هالمستخدم')));\n      return;\n    }
    final uid = d['uid'] as String;
    if (uid == me) return;
    Navigator.push(context, PageRouteBuilder(pageBuilder: (_, a, __) => FadeTransition(opacity: a, child: ChatPage(other: uid))));
  }

  Widget header() {
    final n = (FirebaseAuth.instance.currentUser?.displayName ?? '').split(' ').first;
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF1B5E20), Color(0xFF43A047)]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(children: [
        Positioned(left: -30, top: -20, child: CircleAvatar(radius: 60, backgroundColor: Colors.white.withOpacity(.07))),
        Positioned(left: 60, bottom: -40, child: CircleAvatar(radius: 40, backgroundColor: Colors.white.withOpacity(.07))),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('هلا $n 👋', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('وين ما تروح، أهلك وياك', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: search,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
              child: const Row(children: [Icon(Icons.search, color: Colors.black45), SizedBox(width: 10), Text('ابحث بـ @اليوزر', style: TextStyle(color: Colors.black45))]),
            ),
          ),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext c) => Scaffold(
        extendBody: true,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: tab == 0
              ? Column(key: const ValueKey(0), children: [header(), Expanded(child: chats())])
              : SafeArea(key: const ValueKey(1), child: const ProfilePage()),
        ),
        floatingActionButton: tab == 0 ? FloatingActionButton.extended(onPressed: search, backgroundColor: green, foregroundColor: Colors.white, icon: const Icon(Icons.edit), label: const Text('محادثة جديدة')) : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'الدردشات'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
          ],
        ),
      );

  Widget chats() => StreamBuilder<QuerySnapshot>(
        stream: db.collection('chats').where('members', arrayContains: me).snapshots(),
        builder: (c, s) {
          if (s.hasError) return Center(child: Text('تعذر تحميل المحادثات: ${s.error}'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final docs = s.data!.docs.toList()
            ..sort((a, b) => ((b['lastAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0).compareTo((a['lastAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0));
          if (docs.isEmpty) {
            return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.travel_explore, size: 90, color: green.withOpacity(.5)),
              const SizedBox(height: 12),
              const Text('ما كو دردشات بعد', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Text('ابحث بيوزر صديقك وابدي المحادثة', style: TextStyle(color: Colors.black54)),
            ]));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 100),
            itemCount: docs.length,
            itemBuilder: (c, k) {
              final d = docs[k];
              final other = (d['members'] as List).firstWhere((e) => e != me) as String;
              return FutureBuilder<DocumentSnapshot>(
                future: db.collection('users').doc(other).get(),
                builder: (c, u) {
                  final m = u.data?.data() as Map?;
                  return Card(
                    elevation: 0, color: Theme.of(c).colorScheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: ListTile(
                      leading: Hero(tag: 'av$other', child: avatar(m)),
                      title: Text(m?['name'] ?? '...', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(d['last'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                      onTap: () => Navigator.push(c, PageRouteBuilder(transitionDuration: const Duration(milliseconds: 350), pageBuilder: (_, a, __) => FadeTransition(opacity: a, child: ChatPage(other: other)))),
                    ),
                  );
                },
              );
            },
          );
        },
      );
}
