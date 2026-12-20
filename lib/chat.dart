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
    await ref.collection('messages').add({
      'text': x, 'from': me, 'to': widget.other, 'at': FieldValue.serverTimestamp(), 'read': false,
    });
  }

  Future<void> markIncomingAsRead(List<QueryDocumentSnapshot> docs) async {
    for (final d in docs) {
      final data = d.data() as Map<String, dynamic>;
      if (data['from'] == widget.other && data['read'] != true) {
        d.reference.update({'read': true});
      }
    }
  }

  String timeLabel(dynamic value) {
    if (value is! Timestamp) return '';
    final date = value.toDate();
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  void dispose() {
    t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      elevation: 1,
      title: StreamBuilder<DocumentSnapshot>(
        stream: db.collection('users').doc(widget.other).snapshots(),
        builder: (c, s) {
          final m = s.data?.data() as Map?;
          return Row(children: [
            avatar(m, r: 19), const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m?['name'] ?? 'محادثة', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const Text('محادثة خاصة', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ])),
          ]);
        },
      ),
    ),
    body: StreamBuilder<DocumentSnapshot>(
      stream: db.collection('users').doc(me).snapshots(),
      builder: (context, prefs) {
        final bg = ((prefs.data?.data() as Map?)?['chatBackground'] ?? '').toString();
        return Container(
          decoration: bg.isNotEmpty
            ? BoxDecoration(image: DecorationImage(image: NetworkImage(bg), fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black.withOpacity(.18), BlendMode.darken)))
            : BoxDecoration(gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF111735), Color(0xFF172B50)])),
          child: Column(children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: db.collection('chats').doc(id).collection('messages').orderBy('at', descending: true).snapshots(),
                builder: (c, s) {
                  if (s.hasError) return Center(child: Text('تعذر تحميل الرسائل: ${s.error}'));
                  if (!s.hasData) return const Center(child: CircularProgressIndicator());
                  markIncomingAsRead(s.data!.docs);
                  return ListView(
                    reverse: true, padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                    children: [
                      for (final d in s.data!.docs)
                        Builder(builder: (context) {
                          final data = d.data() as Map<String, dynamic>;
                          final mine = data['from'] == me;
                          final read = data['read'] == true;
                          return TweenAnimationBuilder<double>(
                            key: ValueKey(d.id),
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 360),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) => Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, 18 * (1 - value)),
                                child: Transform.scale(scale: .96 + (.04 * value), child: child),
                              ),
                            ),
                            child: Align(
                            alignment: mine ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                            child: IntrinsicWidth(
                              child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: MediaQuery.of(c).size.width * .78, minWidth: 54),
                              child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.fromLTRB(13, 9, 11, 7),
                              decoration: BoxDecoration(
                                color: mine ? const Color(0xCC4DAFEA) : const Color(0xAA253A69),
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(17), topRight: const Radius.circular(17),
                                  bottomLeft: Radius.circular(mine ? 5 : 17), bottomRight: Radius.circular(mine ? 17 : 5),
                                ),
                                border: Border.all(color: Colors.white.withOpacity(.22), width: 1),\n                                boxShadow: [BoxShadow(color: const Color(0xFF52BFFF).withOpacity(.10), blurRadius: 14, offset: const Offset(0, 4))],
                              ),
                              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Align(alignment: AlignmentDirectional.centerStart,
                                  child: Text((data['text'] ?? '').toString(),
                                    style: TextStyle(fontSize: 15, height: 1.35,
                                      color: mine ? const Color(0xFF102344) : Colors.white))),
                                const SizedBox(height: 3),
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  Text(timeLabel(data['at']), style: TextStyle(fontSize: 10, color: mine ? Colors.black54 : Theme.of(c).colorScheme.onSurfaceVariant)),
                                  if (mine) ...[
                                    const SizedBox(width: 4),
                                    Icon(read ? Icons.done_all_rounded : Icons.check_rounded,
                                      size: 16, color: read ? const Color(0xFF1687D9) : const Color(0xFF52627D)),
                                  ],
                                ]),
                              ]),
                              ),
                              ),
                            ),
                          ),
                          );
                        }),
                    ],
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 7, 10, 9),
                child: Row(children: [
                  Expanded(child: TextField(
                    controller: t, minLines: 1, maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالة...', filled: true,
                      fillColor: const Color(0xAA263A68),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide(color: Colors.white.withOpacity(.24))),\n                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide(color: const Color(0xFF8ADFFF).withOpacity(.32))),\n                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: const BorderSide(color: Color(0xFF8ADFFF), width: 1.5)),
                    ),
                    onSubmitted: (_) => send(),
                  )),
                  const SizedBox(width: 8),
                  Material(color: const Color(0xFF72CFFF), shape: const CircleBorder(),
                    child: IconButton(onPressed: send, color: const Color(0xFF102044),
                      icon: const Icon(Icons.send_rounded))),
                ]),
              ),
            ),
          ]),
        );
      },
    ),
  );
}
