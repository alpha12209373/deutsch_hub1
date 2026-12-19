import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'home.dart';

class ChatPage extends StatefulWidget {
  final String other;
  const ChatPage({super.key, required this.other});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final t = TextEditingController();
  late final id = ([me, widget.other]..sort()).join('_');

  Future<void> send() async {
    final x = t.text.trim();
    if (x.isEmpty) return;
    t.clear();
    final ref = db.collection('chats').doc(id);
    await ref.set({'members': [me, widget.other], 'last': x, 'lastAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    await ref.collection('messages').add({'text': x, 'from': me, 'at': FieldValue.serverTimestamp()});
  }

  @override
  Widget build(BuildContext c) => Scaffold(
        appBar: AppBar(
          title: StreamBuilder<DocumentSnapshot>(
            stream: db.collection('users').doc(widget.other).snapshots(),
            builder: (c, s) {
              final m = s.data?.data() as Map?;
              return Row(children: [avatar(m, r: 18), const SizedBox(width: 10), Text(m?['name'] ?? '')]);
            },
          ),
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: db.collection('users').doc(me).snapshots(),
          builder: (context, prefs) {
            final bg = ((prefs.data?.data() as Map?)?['chatBackground'] ?? '').toString();
            return Container(
              decoration: bg.isEmpty ? null : BoxDecoration(
                image: DecorationImage(image: NetworkImage(bg), fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(Colors.black.withOpacity(.12), BlendMode.darken)),
              ),
              child: Column(children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: db.collection('chats').doc(id).collection('messages').orderBy('at', descending: true).snapshots(),
              builder: (c, s) => ListView(reverse: true, padding: const EdgeInsets.all(8), children: [
                for (final d in s.data?.docs ?? [])
                  Align(
                    alignment: d['from'] == me ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(c).size.width * .75),
                      decoration: BoxDecoration(
                          color: d['from'] == me ? Theme.of(c).colorScheme.primaryContainer : Theme.of(c).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14)),
                      child: Text(d['text']),
                    ),
                  ),
              ]),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(children: [
                Expanded(child: TextField(controller: t, decoration: InputDecoration(hintText: 'اكتب رسالة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(24))), onSubmitted: (_) => send())),
                IconButton.filled(onPressed: send, icon: const Icon(Icons.send)),
              ]),
            ),
          ),
        ]),
            );
          },
        ),
      );
}
