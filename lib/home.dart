import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'theme_store.dart';

const ink = Color(0xFF172B4D);
const blue = Color(0xFF3978F6);
const cyan = Color(0xFF38BFD8);
const violet = Color(0xFF8A68E8);

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  final List<Widget> pages = const [HomeTab(), LearnTab(), AusbildungTab(), AccountTab()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xE91B2940)
                      : const Color(0xEFFFFFFF),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white.withOpacity(.8)),
                  boxShadow: [BoxShadow(color: ink.withOpacity(.10), blurRadius: 25, offset: const Offset(0, 8))],
                ),
                child: Row(children: [
                  _nav(Icons.home_outlined, Icons.home_rounded, 'الرئيسية', 0),
                  _nav(Icons.menu_book_outlined, Icons.menu_book_rounded, 'تعلم اللغة', 1),
                  _nav(Icons.work_outline_rounded, Icons.work_rounded, 'التدريب المهني', 2),
                  _nav(Icons.person_outline_rounded, Icons.person_rounded, 'حسابي', 3),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _nav(IconData icon, IconData active, String label, int index) {
    final selected = tab == index;
    final color = selected ? blue : Theme.of(context).colorScheme.onSurfaceVariant;
    return Expanded(child: InkWell(
      onTap: () => setState(() => tab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        decoration: BoxDecoration(color: selected ? blue.withOpacity(.10) : Colors.transparent, borderRadius: BorderRadius.circular(18)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(selected ? active : icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(label, maxLines: 1, style: TextStyle(color: color, fontSize: 10, fontWeight: selected ? FontWeight.w800 : FontWeight.w500)),
        ]),
      ),
    ));
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});
  @override
  Widget build(BuildContext context) {
    final name = (FirebaseAuth.instance.currentUser?.displayName ?? 'صديقي').split(' ').first;
    return SafeArea(child: ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 112),
      children: [
        Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(gradient: const LinearGradient(colors: [blue, violet]), borderRadius: BorderRadius.circular(16)),
            child: const constIcon(Icons.auto_stories_rounded)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Deutsch Pro', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 19, fontWeight: FontWeight.w900)),
            Text('خطوتك الأولى نحو الألمانية', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
          ])),
          Container(width: 42, height: 42, decoration: BoxDecoration(color: blue.withOpacity(.09), shape: BoxShape.circle),
            child: IconButton(onPressed: () => appThemeMode.value = appThemeMode.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
              icon: const Icon(Icons.contrast_rounded, color: blue))),
        ]),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF244B86), Color(0xFF3978F6), Color(0xFF63BBD8)]),
            boxShadow: [BoxShadow(color: blue.withOpacity(.22), blurRadius: 25, offset: const Offset(0, 12))],
          ),
          child: Stack(children: [
            Positioned(left: -10, bottom: -30, child: Icon(Icons.language_rounded, size: 145, color: Colors.white.withOpacity(.10))),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Guten Morgen!', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('هلا $name، مستعد تتعلم؟', style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('تعلم الألماني خطوة بخطوة، من أول كلمة إلى المحادثة بثقة.', style: TextStyle(color: Colors.white, height: 1.6, fontSize: 13)),
              const SizedBox(height: 17),
              Container(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                decoration: BoxDecoration(color: Colors.white.withOpacity(.18), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white30)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 5),
                  Text('ابدأ أول درس', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ])),
            ]),
          ]),
        ),
        const SizedBox(height: 22),
        const SectionTitle(title: 'مسارك التعليمي', subtitle: 'اختار المستوى المناسب وابدأ'),
        const SizedBox(height: 12),
        Row(children: const [
          Expanded(child: StatCard(icon: Icons.menu_book_rounded, value: '4', label: 'مستويات', tint: blue)),
          SizedBox(width: 10),
          Expanded(child: StatCard(icon: Icons.quiz_rounded, value: 'اختبر', label: 'نفسك باستمرار', tint: violet)),
          SizedBox(width: 10),
          Expanded(child: StatCard(icon: Icons.work_rounded, value: 'Ausbildung', label: 'دليل مهني', tint: cyan)),
        ]),
        const SizedBox(height: 24),
        const SectionTitle(title: 'مستويات اللغة الألمانية', subtitle: 'من المبتدئ إلى المتوسط المتقدم'),
        const SizedBox(height: 12),
        ...levelData.map((l) => LevelTile(level: l, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LevelDetails(level: l))))),
        const SizedBox(height: 18),
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: violet.withOpacity(.08), borderRadius: BorderRadius.circular(22), border: Border.all(color: violet.withOpacity(.16))),
          child: const Row(children: [
            Icon(Icons.lightbulb_rounded, color: violet, size: 30),
            SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('نصيحة اليوم', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
              SizedBox(height: 4),
              Text('خصص 15 دقيقة يومياً للمفردات، وراجع الكلمات بصوت عالي حتى تثبت بذاكرتك.', style: TextStyle(height: 1.5, fontSize: 12)),
            ])),
          ]),
        ),
      ],
    ));
  }
}

class constIcon extends StatelessWidget {
  final IconData icon;
  const constIcon(this.icon, {super.key});
  @override
  Widget build(BuildContext context) => Icon(icon, color: Colors.white, size: 25);
}

class StatCard extends StatelessWidget {
  final IconData icon; final String value; final String label; final Color tint;
  const StatCard({super.key, required this.icon, required this.value, required this.label, required this.tint});
  @override
  Widget build(BuildContext context) => Container(
    height: 105, padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(19), border: Border.all(color: tint.withOpacity(.17)), boxShadow: [BoxShadow(color: ink.withOpacity(.035), blurRadius: 12, offset: const Offset(0, 5))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: tint, size: 21), const Spacer(),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface, fontSize: value.length > 6 ? 12 : 18)),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10)),
    ]),
  );
}

class SectionTitle extends StatelessWidget {
  final String title; final String subtitle;
  const SectionTitle({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface)),
    const SizedBox(height: 3),
    Text(subtitle, style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
  ]);
}

const levelData = [
  {'level':'A1','title':'المبتدئ','desc':'الحروف، التعارف، الأرقام والجمل اليومية','duration':'6–8 أسابيع','color':0xFF3D9BE9},
  {'level':'A2','title':'الأساسي','desc':'المواقف اليومية، الماضي والمستقبل البسيط','duration':'8–10 أسابيع','color':0xFF38BFA6},
  {'level':'B1','title':'المتوسط','desc':'التعبير عن الرأي وفهم النصوص والمحادثات','duration':'10–14 أسبوع','color':0xFF8A68E8},
  {'level':'B2','title':'فوق المتوسط','desc':'النقاش والعمل والدراسة بلغة أكثر استقلالية','duration':'12–16 أسبوع','color':0xFFE39A42},
];

class LevelTile extends StatelessWidget {
  final Map<String, dynamic> level; final VoidCallback onTap;
  const LevelTile({super.key, required this.level, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = Color(level['color'] as int);
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: Material(
      color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(19),
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(19),
        child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(borderRadius: BorderRadius.circular(19), border: Border.all(color: c.withOpacity(.20))),
          child: Row(children: [
            Container(width: 52, height: 52, alignment: Alignment.center, decoration: BoxDecoration(color: c.withOpacity(.13), borderRadius: BorderRadius.circular(16)), child: Text(level['level'], style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 18))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(level['title'], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
              const SizedBox(height: 3),
              Text(level['desc'], style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11)),
            ])),
            Icon(Icons.arrow_forward_ios_rounded, size: 16, color: c),
          ]),
        ),
      ),
    ));
  }
}

class LearnTab extends StatelessWidget {
  const LearnTab({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 110), children: [
    const SectionTitle(title: 'تعلم اللغة الألمانية', subtitle: 'دروس مرتبة حسب مستويات CEFR'),
    const SizedBox(height: 18),
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF315FAD), Color(0xFF55AFCB)]), borderRadius: BorderRadius.circular(23)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Lerne Deutsch!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
        SizedBox(height: 6),
        Text('اسمع، اقرأ، احچي، واكتب. كل مهارة إلها تمارينها.', style: TextStyle(color: Colors.white, height: 1.5)),
      ])),
    const SizedBox(height: 20),
    ...levelData.map((l) => LevelTile(level: l, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LevelDetails(level: l))))),
    const SizedBox(height: 10),
    const SectionTitle(title: 'شنو راح تتعلم؟', subtitle: 'المهارات الأساسية الأربع'),
    const SizedBox(height: 12),
    const SkillCard(icon: Icons.translate_rounded, title: 'المفردات والقواعد', text: 'كلمات جديدة مع أمثلة، ترتيب الجملة، تصريف الأفعال وأدوات التعريف.', color: blue),
    const SkillCard(icon: Icons.headphones_rounded, title: 'الاستماع والنطق', text: 'تدريب على فهم الجمل اليومية وطريقة نطق الأصوات الألمانية.', color: violet),
    const SkillCard(icon: Icons.forum_rounded, title: 'المحادثة', text: 'حوارات قصيرة بمواقف حقيقية مثل التعارف والتسوق والعمل.', color: cyan),
    const SkillCard(icon: Icons.edit_note_rounded, title: 'القراءة والكتابة', text: 'قراءة نصوص مناسبة للمستوى وكتابة رسائل وجمل صحيحة.', color: Color(0xFFE39A42)),
  ]));
}

class SkillCard extends StatelessWidget {
  final IconData icon; final String title; final String text; final Color color;
  const SkillCard({super.key, required this.icon, required this.title, required this.text, required this.color});
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: color.withOpacity(.15))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: color)),
      const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 4),
        Text(text, style: TextStyle(fontSize: 12, height: 1.5, color: Theme.of(context).hintColor)),
      ])),
    ]));
}

class LevelDetails extends StatelessWidget {
  final Map<String, dynamic> level;
  const LevelDetails({super.key, required this.level});
  static const lessons = {
    'A1': [
      ('01','Begrüßung – التحية','Hallo! Guten Morgen! Guten Abend!','هلو! صباح الخير! مساء الخير!','تستخدم Hallo للتحية العامة، وGuten Morgen بالصباح، وGuten Abend بالمساء.'),
      ('02','Sich vorstellen – التعريف بالنفس','Ich heiße Ali. Ich komme aus dem Irak.','اسمي علي. أني من العراق.','Ich heiße = اسمي، Ich komme aus = أني من.'),
      ('03','Zahlen – الأرقام','eins, zwei, drei, vier, fünf','واحد، اثنين، ثلاثة، أربعة، خمسة','احفظ الأرقام من 0 إلى 20، وتدرّب على ذكر عمرك ورقم هاتفك.'),
      ('04','Das Verb sein – فعل يكون','ich bin, du bist, er ist','أنا أكون، أنت تكون، هو يكون','الفعل sein من أهم الأفعال الشاذة: ich bin, du bist, er/sie/es ist.'),
      ('05','Artikel – أدوات التعريف','der Mann, die Frau, das Kind','الرجل، المرأة، الطفل','كل اسم ألماني إله جنس نحوي: der مذكر، die مؤنث، das محايد. احفظ الاسم ويا أداته.'),
    ],
    'A2': [
      ('01','Perfekt – الماضي المحكي','Ich habe Deutsch gelernt.','تعلمت اللغة الألمانية.','غالباً نستخدم haben أو sein مع Partizip II حتى نحچي عن الماضي.'),
      ('02','Trennbare Verben – الأفعال المنفصلة','Ich stehe um sieben Uhr auf.','أنهض الساعة السابعة.','بعض الأفعال تنفصل بادئتها وتروح لنهاية الجملة مثل aufstehen.'),
      ('03','Dativ – حالة الداتيف','Ich helfe dem Mann.','أساعد الرجل.','بعض الأفعال وحروف الجر تحتاج Dativ، وتتغير أداة الاسم.'),
      ('04','Einkaufen – التسوق','Was kostet das?','بشكد هذا؟','تدرّب على السؤال عن السعر والكمية وطلب المساعدة بالمحل.'),
    ],
    'B1': [
      ('01','Nebensätze – الجمل الثانوية','Ich lerne Deutsch, weil ich eine Prüfung habe.','أتعلم ألماني لأن عندي امتحان.','بعد weil يروح الفعل المصرف إلى نهاية الجملة الثانوية.'),
      ('02','Konjunktiv II – الطلب المهذب','Könnten Sie mir bitte helfen?','ممكن تساعدني من فضلك؟','Könnten وwürden تخلي الطلب ألطف وأكثر رسمية.'),
      ('03','Relativsätze – جمل الوصل','Das ist der Mann, der hier arbeitet.','هذا الرجل الذي يعمل هنا.','ضمير الوصل يربط الاسم بمعلومة إضافية، وحالته تعتمد على موقعه.'),
      ('04','Meinung – إبداء الرأي','Meiner Meinung nach ist das wichtig.','برأيي هذا مهم.','استخدم عبارات مثل Ich denke, dass... وMeiner Meinung nach.'),
    ],
    'B2': [
      ('01','Passiv – المبني للمجهول','Der Brief wird geschrieben.','الرسالة تُكتب.','يتكون Präsens Passiv من werden مصرفاً + Partizip II.'),
      ('02','Argumentieren – بناء الحجة','Einerseits..., andererseits...','من جهة... ومن جهة ثانية...','رتّب رأيك: فكرة، سبب، مثال، ثم نتيجة.'),
      ('03','Nominalisierung – تحويل الفعل لاسم','Nach dem Essen gehen wir spazieren.','بعد الأكل نطلع نتمشى.','التحويل إلى أسماء شائع باللغة الرسمية والأكاديمية.'),
      ('04','Beruf und Studium – العمل والدراسة','Ich bewerbe mich um eine Ausbildungsstelle.','أقدّم على مكان تدريب مهني.','تدرّب على مفردات السيرة الذاتية والمقابلات ومراسلات العمل.'),
    ],
  };
  @override
  Widget build(BuildContext context) {
    final code = level['level'] as String;
    final items = lessons[code] ?? lessons['A1']!;
    return Scaffold(appBar: AppBar(title: Text('مستوى $code'), backgroundColor: Colors.transparent),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        LevelTile(level: level, onTap: () {}),
        const SizedBox(height: 8),
        const SectionTitle(title: 'دروس هذا المستوى', subtitle: 'افتح الدرس واقرأ الشرح وجرب التمرين'),
        const SizedBox(height: 12),
        ...items.map((item) => LessonCard(item: item)),
        const SizedBox(height: 10),
        const Text('ملاحظة: هذا مسار تأسيسي، ونضيف دروس أكثر وتمارين تدريجية لكل مستوى.', style: TextStyle(fontSize: 12, height: 1.5)),
      ]));
  }
}

class LessonCard extends StatelessWidget {
  final (String, String, String, String, String) item;
  const LessonCard({super.key, required this.item});
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0, margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: BorderSide(color: blue.withOpacity(.13))),
    child: ExpansionTile(
      leading: CircleAvatar(backgroundColor: blue.withOpacity(.10), child: Text(item.$1, style: const TextStyle(color: blue, fontWeight: FontWeight.bold))),
      title: Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        _ExampleLine(label: 'بالألماني', value: item.$3, color: blue),
        _ExampleLine(label: 'بالعراقي', value: item.$4, color: cyan),
        Align(alignment: Alignment.centerRight, child: Text('الشرح', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w900))),
        const SizedBox(height: 5),
        Text(item.$5, style: const TextStyle(height: 1.6)),
      ],
    ),
  );
}

class _ExampleLine extends StatelessWidget {
  final String label; final String value; final Color color;
  const _ExampleLine({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: color.withOpacity(.08), borderRadius: BorderRadius.circular(12)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
      const SizedBox(height: 3), Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
    ]));
}

const jobs = [
  {'name':'التمريض','de':'Pflegefachmann / Pflegefachfrau','duration':'3 سنوات','language':'غالباً B2','icon':'health','summary':'رعاية المرضى ومتابعة حالتهم والعمل ضمن فريق طبي.','details':'تتعلم قياس العلامات الحيوية، مساعدة المرضى بالحركة والنظافة، توثيق الرعاية، والتواصل مع الأطباء والعائلة. يحتاج صبر ومسؤولية وتعاطف وقدرة على العمل بنظام المناوبات. التدريب يجمع بين دروس المدرسة المهنية والتطبيق داخل مستشفى أو مركز رعاية.'},
  {'name':'تقنية المعلومات','de':'Fachinformatiker/in','duration':'3 سنوات غالباً','language':'غالباً B1–B2','icon':'computer','summary':'برمجة، شبكات، دعم فني أو تحليل الأنظمة حسب التخصص.','details':'توجد مسارات مثل تطوير التطبيقات، تكامل الأنظمة، الشبكات وتحليل البيانات. تتعلم أساسيات البرمجة وقواعد البيانات وحل المشاكل والتعامل مع المستخدمين. يفيدك المنطق والإنكليزي التقني ومشاريع عملية بسيطة.'},
  {'name':'الكهرباء','de':'Elektroniker/in','duration':'3.5 سنوات غالباً','language':'غالباً B1–B2','icon':'electric','summary':'تركيب وفحص وصيانة الأنظمة والأجهزة الكهربائية.','details':'تتعلم قراءة المخططات، قواعد السلامة، قياس الجهد والتيار، تركيب الدوائر، وتشخيص الأعطال. العمل يحتاج دقة والتزام صارم بإجراءات السلامة وقد يتضمن مواقع عمل مختلفة.'},
  {'name':'الميكاترونكس والسيارات','de':'Mechatroniker/in','duration':'3.5 سنوات غالباً','language':'غالباً B1–B2','icon':'car','summary':'صيانة الأنظمة الميكانيكية والكهربائية والإلكترونية.','details':'تجمع المهنة بين الميكانيك والكهرباء والتحكم. تتعلم فحص الأعطال، استخدام أدوات القياس، صيانة المحركات والأنظمة الحديثة وقراءة الوثائق الفنية. مناسبة للي يحب الشغل العملي وحل المشاكل.'},
  {'name':'الفندقة','de':'Hotelfachmann / Hotelfachfrau','duration':'3 سنوات غالباً','language':'غالباً B1–B2','icon':'hotel','summary':'استقبال الضيوف، الحجوزات وخدمات الفندق.','details':'تتعلم الاستقبال وخدمة الزبائن وإدارة الحجوزات وتنظيم الفعاليات والتنسيق بين أقسام الفندق. التواصل الواضح واللباقة والمرونة والعمل بالمناوبات مهارات مهمة.'},
  {'name':'الطبخ','de':'Koch / Köchin','duration':'3 سنوات غالباً','language':'غالباً B1','icon':'chef','summary':'تحضير الطعام وتنظيم المطبخ والالتزام بالنظافة.','details':'تتعلم تجهيز المكونات وطرق الطهي والتخزين الصحي وتنظيم وقت المطبخ وحساب الكميات. تحتاج تحمل ضغط العمل والعمل الجماعي والانتباه لقواعد النظافة وسلامة الغذاء.'},
  {'name':'اللوجستيات','de':'Fachkraft für Lagerlogistik','duration':'3 سنوات غالباً','language':'غالباً B1','icon':'box','summary':'استلام البضائع وتخزينها وتجهيز الطلبات والشحن.','details':'تتعلم فحص البضائع وإدارة المخزون واستخدام أنظمة المستودعات وتجهيز الشحنات وتوثيق الحركة. الدقة والتنظيم والقدرة على العمل الحركي مهمة.'},
  {'name':'التجارة والمبيعات','de':'Kaufmann / Kauffrau im Einzelhandel','duration':'3 سنوات غالباً','language':'غالباً B2','icon':'shop','summary':'خدمة الزبائن، عرض المنتجات والمبيعات وإدارة المتجر.','details':'تتعلم التواصل مع الزبائن، ترتيب المنتجات، إدارة المخزون، عمليات البيع والدفع، وفهم احتياجات السوق. تحتاج لغة محكية جيدة وحسابات أساسية وروح خدمة.'},
];

class AusbildungTab extends StatelessWidget {
  const AusbildungTab({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 110), children: [
    const SectionTitle(title: 'دليل Ausbildung', subtitle: 'كل اللي تحتاج تعرفه عن التدريب المهني الألماني'),
    const SizedBox(height: 16),
    Container(padding: const EdgeInsets.all(19), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6B55C9), Color(0xFF3978F6)]), borderRadius: BorderRadius.circular(23)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Ausbildung', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        SizedBox(height: 7),
        Text('مو مجرد دراسة نظرية؛ تتعلم مهنة وتطبقها بمكان العمل وبنفس الوقت تدرس بمدرسة مهنية.', style: TextStyle(color: Colors.white, height: 1.6)),
      ])),
    const SizedBox(height: 18),
    const SectionTitle(title: 'شنو هو التدريب المهني؟', subtitle: 'النظام المزدوج Duale Ausbildung'),
    const SizedBox(height: 9),
    const InfoCard(title: 'الشركة + المدرسة المهنية', body: 'تقضي جزءاً من الأسبوع أو فترات محددة بالشركة حتى تتعلم الشغل عملياً، وبقية الوقت بمدرسة Berufsschule حتى تدرس النظريات والمواد المرتبطة بالمهنة.'),
    const InfoCard(title: 'المدة والراتب', body: 'المدة تختلف حسب المهنة، وغالباً تكون بين سنتين وثلاث سنوات ونصف. بكثير من برامج التدريب المزدوج تحصل على مكافأة تدريب شهرية، ومقدارها يختلف حسب السنة والمهنة والشركة والاتفاقية.'),
    const InfoCard(title: 'العقد والامتحانات', body: 'توقّع عقد تدريب يوضح المدة والمهام والمكافأة والإجازات. عادةً توجد اختبارات مرحلية ونهائية، والجهة المسؤولة تختلف حسب المجال مثل IHK أو HWK.'),
    const SizedBox(height: 17),
    const SectionTitle(title: 'شنو تحتاج حتى تقدم؟', subtitle: 'المتطلبات تختلف حسب الشركة والمهنة'),
    const InfoCard(title: 'اللغة الألمانية', body: 'مستوى B1 قد يكون بداية لبعض المهن، بينما مجالات مثل التمريض والتعامل اليومي المكثف مع الناس قد تطلب B2. هذا مو شرط موحد؛ لازم تتأكد من إعلان الشركة والجهة المختصة.'),
    const InfoCard(title: 'الدراسة والوثائق', body: 'جهّز شهادة الدراسة وكشف الدرجات، وترجمة ألمانية معتمدة إذا طُلبت. بعض الشركات تطلب معادلة أو إثبات مستوى دراسي محدد حسب الولاية والمهنة.'),
    const InfoCard(title: 'ملف التقديم', body: 'عادةً تحتاج Lebenslauf (سيرة ذاتية)، Anschreiben (رسالة تحفيز)، شهاداتك، وأي تدريب أو خبرة أو شهادات لغة عندك. خلي المعلومات دقيقة ومرتبة.'),
    const InfoCard(title: 'المقابلة والاختيار', body: 'ممكن يسوون مقابلة أو اختبار بسيط. حضّر تعريف بنفسك، وليش اخترت المهنة، وشنو تعرف عن الشركة، وأمثلة تثبت اهتمامك والتزامك.'),
    const SizedBox(height: 17),
    const SectionTitle(title: 'خطوات التقديم', subtitle: 'رتّب أمورك وحدة وحدة'),
    const StepCard(number: '1', title: 'اختار المهنة', body: 'قارن طبيعة العمل والمدة واللغة المطلوبة، ولا تختار على أساس الراتب وحده.'),
    const StepCard(number: '2', title: 'طوّر لغتك', body: 'اشتغل على اللغة اليومية ومفردات المهنة، وتدرّب على المقابلة بالألماني.'),
    const StepCard(number: '3', title: 'جهّز أوراقك', body: 'سيرة ذاتية ورسالة تحفيز وشهادات مترجمة حسب متطلبات الإعلان.'),
    const StepCard(number: '4', title: 'قدّم وتابع', body: 'اقرأ شروط كل إعلان، قدّم قبل الموعد، وتابع بريدك حتى ترد على الشركة.'),
    const StepCard(number: '5', title: 'راجع العقد والشروط', body: 'اقرأ المكافأة وساعات العمل والإجازات وفترة التجربة والمهام قبل التوقيع.'),
    const SizedBox(height: 17),
    const SectionTitle(title: 'مجالات التدريب المتاحة', subtitle: 'اضغط على أي مهنة حتى تقرأ التفاصيل'),
    const SizedBox(height: 10),
    ...jobs.map((job) => JobTile(job: job)),
    const SizedBox(height: 12),
    const Text('تنبيه: المعلومات عامة للتعريف بالنظام، وليست ضمان قبول أو بديلاً عن شروط الشركة والجهات الرسمية. تحقق من الإعلان والعقد الحاليين قبل التقديم.', style: TextStyle(fontSize: 11, height: 1.6)),
  ]));
}

class InfoCard extends StatelessWidget {
  final String title; final String body;
  const InfoCard({super.key, required this.title, required this.body});
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(17), border: Border.all(color: blue.withOpacity(.13))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
      const SizedBox(height: 5), Text(body, style: TextStyle(height: 1.6, fontSize: 12, color: Theme.of(context).hintColor)),
    ]));
}

class StepCard extends StatelessWidget {
  final String number; final String title; final String body;
  const StepCard({super.key, required this.number, required this.title, required this.body});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    CircleAvatar(radius: 16, backgroundColor: violet.withOpacity(.13), child: Text(number, style: const TextStyle(color: violet, fontWeight: FontWeight.w900))),
    const SizedBox(width: 10), Expanded(child: Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 4),
        Text(body, style: TextStyle(fontSize: 12, height: 1.5, color: Theme.of(context).hintColor)),
      ]))),
  ]));
}

class JobTile extends StatelessWidget {
  final Map<String, String> job;
  const JobTile({super.key, required this.job});
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0, margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: BorderSide(color: cyan.withOpacity(.15))),
    child: ExpansionTile(
      leading: Container(width: 43, height: 43, decoration: BoxDecoration(color: cyan.withOpacity(.12), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.work_outline_rounded, color: cyan)),
      title: Text(job['name']!, style: const TextStyle(fontWeight: FontWeight.w900)),
      subtitle: Text(job['de']!, style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
      children: [
        _JobMeta(label: 'المدة التقريبية', value: job['duration']!),
        _JobMeta(label: 'اللغة المتوقعة غالباً', value: job['language']!),
        Align(alignment: Alignment.centerRight, child: Text(job['summary']!, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.5))),
        const SizedBox(height: 7),
        Text(job['details']!, style: TextStyle(fontSize: 12, height: 1.65, color: Theme.of(context).hintColor)),
      ],
    ),
  );
}

class _JobMeta extends StatelessWidget {
  final String label; final String value;
  const _JobMeta({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
    Text('$label: ', style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
    Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
  ]));
}

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(18, 22, 18, 110), children: [
      const SectionTitle(title: 'حسابي', subtitle: 'معلومات حسابك وإعدادات التطبيق'),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF315FAD), Color(0xFF55AFCB)]), borderRadius: BorderRadius.circular(22)),
        child: Row(children: [
          CircleAvatar(radius: 30, backgroundColor: Colors.white24, backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
            child: user?.photoURL == null ? const Icon(Icons.person_rounded, color: Colors.white, size: 32) : null),
          const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(user?.displayName ?? 'متعلم Deutsch Pro', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
            Text(user?.email ?? 'حساب Google', style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ])),
        ])),
      const SizedBox(height: 18),
      ListTile(leading: const Icon(Icons.brightness_6_rounded, color: blue), title: const Text('الوضع الفاتح والداكن'), subtitle: const Text('بدّل شكل التطبيق حسب راحتك'),
        trailing: ValueListenableBuilder<ThemeMode>(valueListenable: appThemeMode, builder: (_, mode, __) => Switch(value: mode == ThemeMode.dark, onChanged: (v) => appThemeMode.value = v ? ThemeMode.dark : ThemeMode.light))),
      const Divider(),
      ListTile(leading: const Icon(Icons.info_outline_rounded, color: violet), title: const Text('عن Deutsch Pro'), subtitle: const Text('تعلم الألمانية ودليل التدريب المهني')),
      const Divider(),
      ListTile(leading: const Icon(Icons.logout_rounded, color: Colors.redAccent), title: const Text('تسجيل الخروج'), onTap: () async {
        await FirebaseAuth.instance.signOut();
      }),
    ]));
  }
}
