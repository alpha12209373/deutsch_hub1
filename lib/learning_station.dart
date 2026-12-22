import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const _gold = Color(0xFFFFCE00);
const _board = Color(0xFF171717);
const _muted = Color(0xFF7B8190);

class _Lesson {
  final String id, de, ar;
  final List<List<String>> cards;
  const _Lesson(this.id, this.de, this.ar, this.cards);
}

const _lessons = <_Lesson>[
  _Lesson('greet', 'Begrüßung', 'التحيات', [
    ['Hallo', 'مرحباً'], ['Guten Morgen', 'صباح الخير'], ['Danke', 'شكراً'],
    ['Bitte', 'من فضلك'], ['Tschüss', 'مع السلامة'],
  ]),
  _Lesson('zahlen', 'Zahlen', 'الأرقام', [
    ['eins', 'واحد'], ['zwei', 'اثنان'], ['drei', 'ثلاثة'],
    ['vier', 'أربعة'], ['fünf', 'خمسة'],
  ]),
  _Lesson('farben', 'Farben', 'الألوان', [
    ['rot', 'أحمر'], ['blau', 'أزرق'], ['grün', 'أخضر'],
    ['gelb', 'أصفر'], ['schwarz', 'أسود'],
  ]),
  _Lesson('familie', 'Familie', 'العائلة', [
    ['Mutter', 'أم'], ['Vater', 'أب'], ['Bruder', 'أخ'],
    ['Schwester', 'أخت'], ['Kind', 'طفل'],
  ]),
  _Lesson('essen', 'Essen', 'الطعام', [
    ['Brot', 'خبز'], ['Wasser', 'ماء'], ['Apfel', 'تفاحة'],
    ['Käse', 'جبن'], ['Kaffee', 'قهوة'],
  ]),
];

class LearningStation extends StatefulWidget {
  const LearningStation({super.key});
  @override
  State<LearningStation> createState() => _LearningStationState();
}

class _LearningStationState extends State<LearningStation> {
  final _user = FirebaseAuth.instance.currentUser;
  final Set<String> _done = {};
  bool _loading = true;
  _Lesson? _current;
  int _index = 0;
  bool _flipped = false;
  bool _finished = false;

  DocumentReference<Map<String, dynamic>>? get _progressRef => _user == null
      ? null
      : FirebaseFirestore.instance.collection('users').doc(_user!.uid);

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final snap = await _progressRef?.get();
      final values = snap?.data()?['completedLessons'];
      if (values is List) _done.addAll(values.whereType<String>());
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _finishLesson() async {
    final lesson = _current;
    if (lesson == null) return;
    setState(() => _finished = true);
    if (_done.add(lesson.id)) {
      try {
        await _progressRef?.set({
          'completedLessons': FieldValue.arrayUnion([lesson.id]),
          'progressUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  void _open(_Lesson lesson) {
    setState(() {
      _current = lesson;
      _index = 0;
      _flipped = false;
      _finished = false;
    });
  }

  void _backHome() => setState(() {
    _current = null;
    _finished = false;
  });

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(backgroundColor: Color(0xFFF7F7F5),
        body: Center(child: CircularProgressIndicator(color: _gold)));
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7F5),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Deutsch Pro', style: TextStyle(fontWeight: FontWeight.w900, color: _board)),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: () async => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout_rounded, color: _board),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        child: _current == null ? _buildBoard() : _buildLesson(),
      ),
    );
  }

  Widget _buildBoard() {
    final count = _done.length.clamp(0, _lessons.length);
    final last = _lessons.lastIndexWhere((l) => _done.contains(l.id));
    final next = _lessons.indexWhere((l) => !_done.contains(l.id));
    return ListView(
      key: const ValueKey('board'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Hallo, Freund!', textDirection: TextDirection.ltr,
              style: TextStyle(fontSize: 35, height: 1.05, fontWeight: FontWeight.w900, color: _board)),
            const SizedBox(height: 8),
            Text('مرحباً يا صديقي، هذي محطات رحلتك',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(border: Border.all(color: Colors.black12), borderRadius: BorderRadius.circular(30)),
            child: Text('A1', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.grey.shade700))),
        ]),
        const SizedBox(height: 28),
        SizedBox(height: 24, child: Stack(alignment: Alignment.centerLeft, children: [
          Positioned(left: 9, right: 9, child: Container(height: 4, decoration: BoxDecoration(color: const Color(0xFFE2E3E5), borderRadius: BorderRadius.circular(8)))),
          Positioned(left: 9, child: FractionallySizedBox(
            widthFactor: _lessons.length <= 1 ? 0 : (last < 0 ? 0 : last / (_lessons.length - 1)),
            child: Container(height: 4, width: MediaQuery.of(context).size.width - 58,
              decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(8))),
          )),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: _lessons.map((l) {
            final done = _done.contains(l.id);
            return Container(width: 21, height: 21,
              decoration: BoxDecoration(shape: BoxShape.circle, color: done ? _gold : const Color(0xFFF7F7F5),
                border: Border.all(color: done ? _gold : const Color(0xFFD8DADF), width: 3)));
          }).toList()),
        ])),
        const SizedBox(height: 12),
        Text('$count من ${_lessons.length} محطات مكتملة',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        const SizedBox(height: 14),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: _board, borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(.13), blurRadius: 28, offset: const Offset(0, 14))]),
          child: Column(children: [
            const Padding(padding: EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              child: Row(children: [
                SizedBox(width: 48, child: Text('Gleis', style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold))),
                Expanded(child: Text('Ziel', style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold))),
                Text('Status', style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold)),
              ])),
            const Divider(height: 1, color: Color(0x44FFCE00)),
            ...List.generate(_lessons.length, (i) {
              final lesson = _lessons[i];
              final isDone = _done.contains(lesson.id);
              final isNext = !isDone && i == next;
              return Material(color: Colors.transparent, child: InkWell(
                onTap: () => _open(lesson),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x22FFCE00)))),
                  child: Row(children: [
                    SizedBox(width: 48, child: Text('${i + 1}',
                      style: TextStyle(fontSize: 29, height: 1, fontWeight: FontWeight.w900,
                        color: isDone ? Colors.white38 : Colors.white))),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(lesson.de, textDirection: TextDirection.ltr,
                        style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('${lesson.ar}، ${lesson.cards.length} كلمات',
                        style: const TextStyle(color: Colors.white60, fontSize: 12)),
                    ])),
                    const SizedBox(width: 8),
                    Text(isDone ? 'Angekommen' : isNext ? 'Einsteigen' : 'Geplant',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                        color: isNext ? _gold : Colors.white60)),
                  ]),
                ),
              ));
            }),
          ]),
        ),
        const SizedBox(height: 18),
        const Text('اضغط على أي محطة حتى تبدأ الدرس، وتقدر ترجع تكمل من أي وقت.',
          textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 12, height: 1.5)),
      ],
    );
  }

  Widget _buildLesson() {
    final lesson = _current!;
    final card = lesson.cards[_index];
    return Padding(
      key: ValueKey('lesson-${lesson.id}'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(children: [
        Row(children: [
          IconButton(onPressed: _backHome, icon: const Icon(Icons.arrow_back_rounded, color: _board)),
          const SizedBox(width: 8),
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(value: (_index + 1) / lesson.cards.length,
              minHeight: 8, backgroundColor: const Color(0xFFE3E4E6), color: _gold))),
          const SizedBox(width: 12),
          Text('${_index + 1} / ${lesson.cards.length}',
            style: const TextStyle(color: _muted, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 25),
        Text(lesson.de, textDirection: TextDirection.ltr,
          style: const TextStyle(fontSize: 35, fontWeight: FontWeight.w900, color: _board)),
        const SizedBox(height: 5),
        Text(lesson.ar, style: const TextStyle(color: _muted, fontSize: 15)),
        Expanded(child: Center(child: GestureDetector(
          onTap: () => setState(() => _flipped = !_flipped),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            transitionBuilder: (child, animation) => RotationYTransition(turns: animation, child: child),
            child: Container(
              key: ValueKey(_flipped),
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 280, maxHeight: 370),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _flipped ? _gold : _board,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(.16), blurRadius: 30, offset: const Offset(0, 16))],
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(_flipped ? 'المعنى بالعربي' : 'اضغط لتقليب البطاقة',
                  style: TextStyle(color: _flipped ? _board.withOpacity(.65) : Colors.white60, fontSize: 12)),
                const SizedBox(height: 28),
                Text(_flipped ? card[1] : card[0],
                  textAlign: TextAlign.center, textDirection: _flipped ? TextDirection.rtl : TextDirection.ltr,
                  style: TextStyle(color: _flipped ? _board : Colors.white, fontSize: _flipped ? 37 : 48,
                    fontWeight: FontWeight.w900, height: 1.15)),
                if (_flipped) ...[
                  const SizedBox(height: 22),
                  Text(card[0], textDirection: TextDirection.ltr,
                    style: TextStyle(color: _board.withOpacity(.7), fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ]),
            ),
          ),
        ))),
        if (_finished)
          Container(width: double.infinity, padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: _board, borderRadius: BorderRadius.circular(20)),
            child: Column(children: [
              const Text('Angekommen!', style: TextStyle(color: _gold, fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('أحسنت! وصلت إلى محطة ${lesson.de} وحفظت ${lesson.cards.length} كلمات.',
                textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, height: 1.6)),
              const SizedBox(height: 16),
              SizedBox(width: double.infinity, child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _board),
                onPressed: _backHome, child: const Text('العودة إلى المحطات'))),
            ]),
          )
        else
          Row(children: [
            Expanded(child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56), foregroundColor: _board,
                side: const BorderSide(color: Color(0xFFD5D7DB))),
              onPressed: _index == 0 ? null : () => setState(() { _index--; _flipped = false; }),
              child: const Text('السابق'))),
            const SizedBox(width: 12),
            Expanded(child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 56), backgroundColor: _gold, foregroundColor: _board),
              onPressed: () {
                if (_index == lesson.cards.length - 1) {
                  _finishLesson();
                } else {
                  setState(() { _index++; _flipped = false; });
                }
              },
              child: Text(_index == lesson.cards.length - 1 ? 'إنهاء الدرس' : 'التالي',
                style: const TextStyle(fontWeight: FontWeight.w900)))),
          ]),
      ]),
    );
  }
}

class RotationYTransition extends AnimatedWidget {
  const RotationYTransition({super.key, required Animation<double> turns, required this.child})
      : super(listenable: turns);
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final turns = listenable as Animation<double>;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..setEntry(3, 2, 0.001)..rotateY(turns.value * 3.14159),
      child: child,
    );
  }
}
