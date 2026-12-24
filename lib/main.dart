import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const blue = Color(0xFF3478D4);
const ink = Color(0xFF172B4D);
const pale = Color(0xFFEFF5FF);
const subjectsByGrade = <String, List<String>>{
  'الأول المتوسط': ['الرياضيات','العلوم','اللغة العربية','اللغة الإنجليزية','الاجتماعيات','التربية الإسلامية'],
  'الثاني المتوسط': ['الرياضيات','العلوم','اللغة العربية','اللغة الإنجليزية','الاجتماعيات','التربية الإسلامية'],
  'الثالث المتوسط': ['الرياضيات','الفيزياء','الكيمياء','الأحياء','اللغة العربية','اللغة الإنجليزية','الاجتماعيات','التربية الإسلامية'],
  'الرابع الإعدادي': ['الرياضيات','الفيزياء','الكيمياء','الأحياء','اللغة العربية','اللغة الإنجليزية','التربية الإسلامية'],
  'الخامس الإعدادي': ['الرياضيات','الفيزياء','الكيمياء','الأحياء','اللغة العربية','اللغة الإنجليزية','التربية الإسلامية'],
  'السادس الإعدادي': ['الرياضيات','الفيزياء','الكيمياء','الأحياء','اللغة العربية','اللغة الإنجليزية','التربية الإسلامية'],
};
const universityMajors = ['الطب','طب الأسنان','الصيدلة','التمريض','الهندسة','علوم الحاسوب','تقنية المعلومات','القانون','الإدارة والاقتصاد','التربية','العلوم','الآداب','الزراعة','الفنون الجميلة','تخصص آخر'];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(DirasatiApp(prefs: prefs));
}

class DirasatiApp extends StatelessWidget {
  final SharedPreferences prefs;
  const DirasatiApp({super.key, required this.prefs});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'دراستي',
    theme: ThemeData(
      useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF8FAFE),
      colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.light),
      fontFamily: 'Arial',
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF8FAFE), foregroundColor: ink, elevation: 0, centerTitle: false),
      cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: Color(0xFFE8EEF8)))),
    ),
    home: Directionality(textDirection: TextDirection.rtl, child: StartGate(prefs: prefs)),
  );
}

class StartGate extends StatefulWidget {
  final SharedPreferences prefs;
  const StartGate({super.key, required this.prefs});
  @override State<StartGate> createState() => _StartGateState();
}
class _StartGateState extends State<StartGate> {
  @override Widget build(BuildContext context) {
    final name = widget.prefs.getString('student_name');
    final stage = widget.prefs.getString('stage');
    if (name == null || stage == null) return WelcomePage(prefs: widget.prefs);
    return HomePage(prefs: widget.prefs);
  }
}

class WelcomePage extends StatefulWidget {
  final SharedPreferences prefs;
  const WelcomePage({super.key, required this.prefs});
  @override State<WelcomePage> createState() => _WelcomePageState();
}
class _WelcomePageState extends State<WelcomePage> {
  final name = TextEditingController();
  String? stage, grade, major, branch;
  String? error;
  final grades = {
    'متوسط':['الأول المتوسط','الثاني المتوسط','الثالث المتوسط'],
    'إعدادي':['الرابع الإعدادي','الخامس الإعدادي','السادس الإعدادي'],
  };
  Future<void> save() async {
    if (name.text.trim().isEmpty || stage == null || (stage == 'جامعي' && major == null) || (stage != 'جامعي' && grade == null)) {
      setState(() => error = 'كمل المعلومات حتى نجهز دراستك'); return;
    }
    await widget.prefs.setString('student_name', name.text.trim());
    await widget.prefs.setString('stage', stage!);
    if (grade != null) await widget.prefs.setString('grade', grade!);
    if (major != null) await widget.prefs.setString('major', major!);
    if (branch != null) await widget.prefs.setString('branch', branch!);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(prefs: widget.prefs)));
  }
  @override Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(22, 28, 22, 30), children: [
      Container(height: 150, decoration: BoxDecoration(gradient: const LinearGradient(colors:[Color(0xFFE5F0FF),Color(0xFFF4F8FF)]), borderRadius: BorderRadius.circular(28)), child: const Center(child: Icon(Icons.auto_stories_rounded, size: 86, color: blue))),
      const SizedBox(height: 22),
      const Text('دراستي', textAlign: TextAlign.center, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: ink)),
      const SizedBox(height: 6),
      const Text('خطوة صغيرة كل يوم تصنع فرقاً كبيراً', textAlign: TextAlign.center, style: TextStyle(color: Colors.blueGrey, fontSize: 15)),
      const SizedBox(height: 28),
      const Text('خلّينا نتعرف عليك', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: ink)),
      const SizedBox(height: 12),
      TextField(controller: name, decoration: const InputDecoration(labelText:'اسم الطالب', prefixIcon:Icon(Icons.person_outline), filled:true, fillColor:Colors.white, border:OutlineInputBorder(borderRadius:BorderRadius.all(Radius.circular(16)),borderSide:BorderSide.none))),
      const SizedBox(height: 22),
      const Text('شنو مرحلتك الدراسية؟', style: TextStyle(fontWeight:FontWeight.bold,fontSize:17,color:ink)),
      const SizedBox(height: 12),
      Wrap(spacing:10, runSpacing:10, children: ['جامعي','إعدادي','متوسط'].map((v)=>ChoiceChip(label:Text(v), avatar:Icon(v=='جامعي'?Icons.school_outlined:v=='إعدادي'?Icons.menu_book_outlined:Icons.backpack_outlined), selected:stage==v, onSelected:(_) => setState(() { stage=v; grade=null; major=null; branch=null; }))).toList()),
      if (stage == 'جامعي') ...[
        const SizedBox(height:18), const Text('اختار تخصصك',style:TextStyle(fontWeight:FontWeight.bold,fontSize:17,color:ink)),
        const SizedBox(height:8), DropdownButtonFormField<String>(value:major, isExpanded:true, decoration:const InputDecoration(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.all(Radius.circular(15)),borderSide:BorderSide.none)), hint:const Text('التخصص الجامعي'), items:universityMajors.map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(), onChanged:(v)=>setState(()=>major=v)),
      ],
      if (stage == 'إعدادي' || stage == 'متوسط') ...[
        const SizedBox(height:18), Text('اختار صفك',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17,color:ink)),
        const SizedBox(height:8), DropdownButtonFormField<String>(value:grade, isExpanded:true, decoration:const InputDecoration(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.all(Radius.circular(15)),borderSide:BorderSide.none)), hint:const Text('الصف الدراسي'), items:grades[stage]!.map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(), onChanged:(v)=>setState(()=>grade=v)),
        if (stage=='إعدادي' && grade!='الرابع الإعدادي') ...[
          const SizedBox(height:14), const Text('الفرع الدراسي',style:TextStyle(fontWeight:FontWeight.bold,color:ink)),
          Wrap(spacing:8,children:['علمي','أدبي'].map((v)=>ChoiceChip(label:Text(v),selected:branch==v,onSelected:(_)=>setState(()=>branch=v))).toList()),
        ]
      ],
      if (error != null) Padding(padding:const EdgeInsets.only(top:10),child:Text(error!,style:const TextStyle(color:Colors.red))),
      const SizedBox(height:24),
      FilledButton.icon(onPressed:save, icon:const Icon(Icons.arrow_back_rounded), label:const Text('ابدأ رحلتك الدراسية'), style:FilledButton.styleFrom(backgroundColor:blue, minimumSize:const Size.fromHeight(56), shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(17)), textStyle:const TextStyle(fontSize:16,fontWeight:FontWeight.bold))),
      const SizedBox(height:12), const Text('بياناتك الدراسية تُحفظ على جهازك حالياً',textAlign:TextAlign.center,style:TextStyle(color:Colors.blueGrey,fontSize:12)),
    ])),
  );
}

class HomePage extends StatefulWidget {
  final SharedPreferences prefs;
  const HomePage({super.key, required this.prefs});
  @override State<HomePage> createState()=>_HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab=0;
  String? selectedSubject;
  List<String> get subjects {
    final stage=widget.prefs.getString('stage');
    if(stage=='جامعي') return ['مواد التخصص','محاضرات','مراجعة','واجبات'];
    return subjectsByGrade[widget.prefs.getString('grade')] ?? ['الرياضيات','اللغة العربية','اللغة الإنجليزية','العلوم'];
  }
  @override Widget build(BuildContext context) {
    final name=widget.prefs.getString('student_name')??'طالبنا';
    final stage=widget.prefs.getString('stage')??'';
    final detail=stage=='جامعي'?widget.prefs.getString('major')??'':widget.prefs.getString('grade')??'';
    final pages=[
      Dashboard(name:name, detail:detail, subjects:subjects, onStudy:(s){setState(()=>selectedSubject=s);setState(()=>tab=1);}),
      StudyTimer(subject:selectedSubject??subjects.first),
      SubjectsPage(subjects:subjects,onTap:(s){setState(()=>selectedSubject=s);setState(()=>tab=1);}),
      SettingsPage(prefs:widget.prefs),
    ];
    return Scaffold(
      appBar:AppBar(title:Row(children:[Container(padding:const EdgeInsets.all(8),decoration:BoxDecoration(color:pale,borderRadius:BorderRadius.circular(12)),child:const Icon(Icons.auto_stories_rounded,color:blue)),const SizedBox(width:10),const Text('دراستي',style:TextStyle(fontWeight:FontWeight.w900))]), actions:[IconButton(onPressed:()=>setState(()=>tab=3),icon:const Icon(Icons.settings_outlined))]),
      body:pages[tab],
      bottomNavigationBar:Container(decoration:const BoxDecoration(color:Colors.white,border:Border(top:BorderSide(color:Color(0xFFE8EEF8)))),child:NavigationBar(backgroundColor:Colors.white,indicatorColor:pale,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home,color:blue),label:'الرئيسية'),NavigationDestination(icon:Icon(Icons.timer_outlined),selectedIcon:Icon(Icons.timer,color:blue),label:'المؤقت'),NavigationDestination(icon:Icon(Icons.menu_book_outlined),selectedIcon:Icon(Icons.menu_book,color:blue),label:'المواد'),NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person,color:blue),label:'حسابي')])),
    );
  }
}

class Dashboard extends StatelessWidget {
  final String name,detail; final List<String> subjects; final ValueChanged<String> onStudy;
  const Dashboard({super.key,required this.name,required this.detail,required this.subjects,required this.onStudy});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF3478D4),Color(0xFF69A5F2)]),borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('أهلاً وسهلاً 👋',style:TextStyle(color:Colors.white70)),Text(name,style:const TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w900)),const SizedBox(height:5),Text(detail,style:const TextStyle(color:Colors.white,fontSize:15)),const SizedBox(height:16),const Text('كل جلسة دراسة تقربك من هدفك ✨',style:TextStyle(color:Colors.white,fontSize:14))]),
    ),
    const SizedBox(height:20),const Text('شنو ناوي تدرس اليوم؟',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:ink)),
    const SizedBox(height:12),GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:subjects.length,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,mainAxisSpacing:10,crossAxisSpacing:10,childAspectRatio:1.8),itemBuilder:(c,i)=>InkWell(onTap:()=>onStudy(subjects[i]),borderRadius:BorderRadius.circular(18),child:Card(child:Padding(padding:const EdgeInsets.all(13),child:Row(children:[Container(padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:pale,borderRadius:BorderRadius.circular(12)),child:Icon(_subjectIcon(subjects[i]),color:blue)),const SizedBox(width:9),Expanded(child:Text(subjects[i],style:const TextStyle(fontWeight:FontWeight.bold,color:ink),maxLines:2))]))))),
    const SizedBox(height:20),const Text('جلسة تركيز مقترحة',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:ink)),const SizedBox(height:10),
    Card(child:ListTile(leading:const CircleAvatar(backgroundColor:pale,child:Icon(Icons.timer,color:blue)),title:const Text('50 دقيقة دراسة'),subtitle:const Text('ثم استراحة 10 دقائق'),trailing:const Icon(Icons.arrow_forward_ios,size:16,color:blue),onTap:()=>onStudy(subjects.first))),
  ]);
}
IconData _subjectIcon(String s){if(s.contains('رياض'))return Icons.calculate_outlined;if(s.contains('فيزياء'))return Icons.bolt_outlined;if(s.contains('كيمياء'))return Icons.science_outlined;if(s.contains('أحياء'))return Icons.biotech_outlined;if(s.contains('إنجليزية'))return Icons.translate;if(s.contains('عربية'))return Icons.menu_book;return Icons.book_outlined;}

class SubjectsPage extends StatelessWidget {
  final List<String> subjects;final ValueChanged<String> onTap;
  const SubjectsPage({super.key,required this.subjects,required this.onTap});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[const Text('موادي الدراسية',style:TextStyle(fontSize:23,fontWeight:FontWeight.w900,color:ink)),const SizedBox(height:8),const Text('اختار مادة حتى تبدأ جلسة تركيز'),const SizedBox(height:16),...subjects.map((s)=>Card(child:ListTile(leading:const CircleAvatar(backgroundColor:pale,child:Icon(Icons.book_outlined,color:blue)),title:Text(s,style:const TextStyle(fontWeight:FontWeight.bold)),trailing:const Icon(Icons.chevron_left,color:blue),onTap:()=>onTap(s))))]);
}

class StudyTimer extends StatefulWidget {
  final String subject;const StudyTimer({super.key,required this.subject});
  @override State<StudyTimer> createState()=>_StudyTimerState();
}
class _StudyTimerState extends State<StudyTimer> {
  Timer? ticker;
  int studyMinutes = 50;
  int breakMinutes = 10;
  int remaining = 3000;
  bool running = false;
  bool isBreak = false;

  void start() {
    if (running) return;
    setState(() => running = true);
    ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) { timer.cancel(); return; }
      if (remaining > 0) {
        setState(() => remaining--);
      } else {
        timer.cancel();
        setState(() {
          isBreak = !isBreak;
          remaining = (isBreak ? breakMinutes : studyMinutes) * 60;
          running = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isBreak
              ? 'خلصت الدراسة! وقت الاستراحة 🌿'
              : 'خلصت الاستراحة! نرجع للدراسة 💪')),
        );
      }
    });
  }

  void reset() {
    ticker?.cancel();
    setState(() {
      running = false;
      isBreak = false;
      remaining = studyMinutes * 60;
    });
  }

  String get time {
    final minutes = (remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      Text(widget.subject, textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ink)),
      const SizedBox(height: 8),
      Text(isBreak ? 'وقت الاستراحة' : 'وقت التركيز',
        textAlign: TextAlign.center, style: const TextStyle(color: Colors.blueGrey, fontSize: 15)),
      const SizedBox(height: 26),
      Center(
        child: SizedBox(
          width: 250, height: 250,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const SizedBox.expand(
                child: CircularProgressIndicator(
                  value: 1, strokeWidth: 13, backgroundColor: pale,
                  valueColor: AlwaysStoppedAnimation(blue),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(time, style: const TextStyle(fontSize: 49, fontWeight: FontWeight.w900, color: ink)),
                  Text(isBreak ? 'دقيقة راحة' : 'دقيقة دراسة', style: const TextStyle(color: Colors.blueGrey)),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 24),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OutlinedButton.icon(onPressed: reset, icon: const Icon(Icons.refresh), label: const Text('إعادة')),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: running ? () { ticker?.cancel(); setState(() => running = false); } : start,
            icon: Icon(running ? Icons.pause : Icons.play_arrow),
            label: Text(running ? 'إيقاف مؤقت' : 'ابدأ'),
            style: FilledButton.styleFrom(backgroundColor: blue, minimumSize: const Size(140, 48)),
          ),
        ],
      ),
      const SizedBox(height: 28),
      const Text('اختار نظامك الدراسي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: ink)),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _preset('50 / 10', 50, 10),
        _preset('25 / 5', 25, 5),
        _preset('90 / 15', 90, 15),
      ]),
      const SizedBox(height: 12),
      const Text('الدراسة / الاستراحة بالدقائق', style: TextStyle(color: Colors.blueGrey)),
    ],
  );

  Widget _preset(String label, int study, int rest) => ChoiceChip(
    label: Text(label),
    selected: studyMinutes == study && breakMinutes == rest,
    onSelected: (_) {
      ticker?.cancel();
      setState(() {
        studyMinutes = study;
        breakMinutes = rest;
        remaining = study * 60;
        running = false;
        isBreak = false;
      });
    },
  );
}

class SettingsPage extends StatelessWidget {
  final SharedPreferences prefs;const SettingsPage({super.key,required this.prefs});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[
    const Text('حسابي',style:TextStyle(fontSize:23,fontWeight:FontWeight.w900,color:ink)),const SizedBox(height:16),
    Card(child:ListTile(leading:const CircleAvatar(backgroundColor:pale,child:Icon(Icons.person,color:blue)),title:Text(prefs.getString('student_name')??''),subtitle:Text('${prefs.getString('stage')??''} • ${prefs.getString('grade')??prefs.getString('major')??''}'))),
    Card(child:ListTile(leading:const Icon(Icons.edit_outlined,color:blue),title:const Text('تغيير المرحلة أو الصف'),onTap:()async{await prefs.remove('stage');await prefs.remove('grade');await prefs.remove('major');if(context.mounted)Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>WelcomePage(prefs:prefs)),(_)=>false);})),
    const SizedBox(height:18),const Text('دراستي — خطوتك اليومية نحو النجاح',textAlign:TextAlign.center,style:TextStyle(color:Colors.blueGrey)),
  ]);
}
