import 'package:cloud_firestore/cloud_firestore.dart';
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
      await ref.collection('messages').add({'text': value, 'from': me, 'at': FieldValue.serverTimestamp()});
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
      return Scaffold(appBar: AppBar(title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(info['name'] ?? ''), Text(channel ? 'قناة' : 'كروب', style: const TextStyle(fontSize: 12, color: Colors.black54))
      ])), body: Column(children: [
        Expanded(child: StreamBuilder<QuerySnapshot>(
          stream: db.collection('groups').doc(widget.groupId).collection('messages').orderBy('at', descending: true).snapshots(),
          builder: (context, s) {
            if (s.hasError) return Center(child: Text('تعذر تحميل الرسائل: ' + s.error.toString()));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            if (s.data!.docs.isEmpty) return const Center(child: Text('ابدأ أول رسالة هنا'));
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
      ]));
    });
}
