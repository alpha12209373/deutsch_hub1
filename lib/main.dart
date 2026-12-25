import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

final ValueNotifier<bool> darkMode = ValueNotifier(false);

Color get navy => darkMode.value ? const Color(0xFFEAF1F8) : const Color(0xFF18324B);
const blue = Color(0xFF397FD5), cyan = Color(0xFF54B8C5), mint = Color(0xFF64B69A), bg = Color(0xFFF7FAFC), border = Color(0xFFE8EEF3);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final prefs = await SharedPreferences.getInstance();
  darkMode.value = prefs.getBool('dark_mode') ?? false;
  runApp(DeutschApp(prefs: prefs));
}

class DeutschApp extends StatelessWidget {
  final SharedPreferences prefs;
  DeutschApp({super.key, required this.prefs});
  @override Widget build(BuildContext context) => ValueListenableBuilder<bool>(valueListenable: darkMode, builder: (context, dark, _) => MaterialApp(debugShowCheckedModeBanner: false, title: 'Deutsch & Ausbildung', themeMode: dark ? ThemeMode.dark : ThemeMode.light, theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: Colors.white, colorScheme: ColorScheme.fromSeed(seedColor: blue), fontFamily: 'Arial', appBarTheme: AppBarTheme(backgroundColor: Colors.transparent, foregroundColor: navy, elevation: 0)), darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.dark), fontFamily: 'Arial'), home: Directionality(textDirection: TextDirection.rtl, child: FirebaseAuth.instance.currentUser != null ? AppShell(prefs: prefs) : LoginPage(prefs: prefs))));
}

class LoginPage extends StatelessWidget {
  final SharedPreferences prefs;
  LoginPage({super.key, required this.prefs});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: darkMode,
    builder: (context, dark, _) {
      final surface = Theme.of(context).colorScheme.surface;
      final foreground = Theme.of(context).colorScheme.onSurface;
      final muted = Theme.of(context).colorScheme.onSurfaceVariant;
      return Scaffold(body: Stack(children: [
        Positioned(top: -95, left: -70, child: _GlowOrb(color: blue.withOpacity(dark ? .20 : .13), size: 250)),
        Positioned(bottom: 30, right: -110, child: _GlowOrb(color: cyan.withOpacity(dark ? .16 : .12), size: 270)),
        SafeArea(child: ListView(padding: EdgeInsets.fromLTRB(22,12,22,28), children: [
          Row(children: [
            Container(padding: EdgeInsets.symmetric(horizontal:13,vertical:9), decoration: BoxDecoration(color:surface,borderRadius:BorderRadius.circular(30),border:Border.all(color:Theme.of(context).colorScheme.outlineVariant)), child: Row(children:[Icon(Icons.language_rounded,color:blue,size:17),SizedBox(width:7),Text('Deutsch lernen',style:TextStyle(color:foreground,fontWeight:FontWeight.w800))])),
            Spacer(),
            IconButton.filledTonal(onPressed:() async {darkMode.value=!darkMode.value;await prefs.setBool('dark_mode',darkMode.value);},icon:Icon(dark?Icons.light_mode_rounded:Icons.dark_mode_rounded)),
          ]),
          SizedBox(height:25),
          Center(child:Container(width:142,height:142,decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF183B63),Color(0xFF287FC0),Color(0xFF42B7B0)]),borderRadius:BorderRadius.circular(42),boxShadow:[BoxShadow(color:blue.withOpacity(.25),blurRadius:32,offset:Offset(0,14))]),child:Stack(alignment:Alignment.center,children:[Positioned(top:18,right:20,child:Icon(Icons.auto_awesome_rounded,color:Color(0xFFFFD78A),size:22)),Icon(Icons.menu_book_rounded,size:72,color:Colors.white),Positioned(bottom:18,left:19,child:Icon(Icons.translate_rounded,color:Color(0xFFBCEEF0),size:25))]))),
          SizedBox(height:25),
          Text('خلّي الألمانية\nخطوتك الجاية',textAlign:TextAlign.center,style:TextStyle(color:foreground,fontSize:29,height:1.3,fontWeight:FontWeight.w900)),
          SizedBox(height:10),
          Text('تعلّم اللغة، واكتشف فرص التدريب المهني،\nوخلّي كل يوم يضيفلك شي جديد.',textAlign:TextAlign.center,style:TextStyle(color:muted,height:1.7,fontSize:14)),
          SizedBox(height:24),
          Container(padding:EdgeInsets.all(17),decoration:BoxDecoration(color:surface,borderRadius:BorderRadius.circular(24),border:Border.all(color:Theme.of(context).colorScheme.outlineVariant),boxShadow:[BoxShadow(color:Colors.black.withOpacity(dark ? .12 : .045),blurRadius:25,offset:Offset(0,10))]),child:Column(children:[
            _Feature(icon:Icons.menu_book_rounded,color:blue,title:'تعلّم اللغة الألمانية',subtitle:'دروس ومستويات من A1 إلى B2'),
            SizedBox(height:16),
            _Feature(icon:Icons.workspace_premium_rounded,color:mint,title:'التدريب المهني Ausbildung',subtitle:'تخصصات ومعلومات تساعدك تفهم الطريق'),
            SizedBox(height:20),
            SizedBox(height:58,width:double.infinity,child:FilledButton(
              onPressed:() async {try {
                final account=await GoogleSignIn(scopes:['email'],serverClientId:'1094083482631-m9mfes06thrn1iloin6njibfu1ject7m.apps.googleusercontent.com').signIn();
                if(account==null)return;
                final tokens=await account.authentication;
                final credential=GoogleAuthProvider.credential(accessToken:tokens.accessToken,idToken:tokens.idToken);
                final user=await FirebaseAuth.instance.signInWithCredential(credential);
                await prefs.setString('student_name',user.user?.displayName??account.displayName??'صديقنا');
                if(!context.mounted)return;
                Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>AppShell(prefs:prefs)));
              } catch(e) {if(!context.mounted)return;ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('تعذّر تسجيل الدخول: $e')));}},
              style:FilledButton.styleFrom(backgroundColor:Color(0xFF202124),foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(17))),
              child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[_GoogleMark(),SizedBox(width:12),Text('المتابعة باستخدام Google',style:TextStyle(fontSize:16,fontWeight:FontWeight.w800))]),
            )),
            SizedBox(height:10),
            SizedBox(height:49,width:double.infinity,child:OutlinedButton(onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>AppShell(prefs:prefs))),style:OutlinedButton.styleFrom(foregroundColor:foreground,side:BorderSide(color:Theme.of(context).colorScheme.outlineVariant),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),child:Text('استعراض التطبيق بدون تسجيل'))),
          ])),
          SizedBox(height:17),
          Text('تعلّم اليوم، حتى تفتخر بخطوتك باچر ✨',textAlign:TextAlign.center,style:TextStyle(color:muted,fontSize:12,fontWeight:FontWeight.w600)),
        ])),
      ]));
    },
  );
}
class _GlowOrb extends StatelessWidget {
  final Color color; final double size;
  _GlowOrb({required this.color,required this.size});
  @override Widget build(BuildContext context)=>IgnorePointer(child:Container(width:size,height:size,decoration:BoxDecoration(shape:BoxShape.circle,boxShadow:[BoxShadow(color:color,blurRadius:70,spreadRadius:25)])));
}

Widget _pill(IconData icon, String text) => Container(padding: EdgeInsets.symmetric(horizontal: 13, vertical: 8), decoration: BoxDecoration(color: Color(0xFFF0F7FF), borderRadius: BorderRadius.circular(30)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: blue, size: 17), SizedBox(width: 7), Text(text, style: TextStyle(color: navy, fontWeight: FontWeight.w700))]));
class _GoogleMark extends StatelessWidget {
  _GoogleMark();
  @override Widget build(BuildContext context)=>Container(width:30,height:30,alignment:Alignment.center,decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(8)),child:ShaderMask(shaderCallback:(bounds)=>LinearGradient(colors:[Color(0xFF4285F4),Color(0xFF34A853),Color(0xFFFBBC05),Color(0xFFEA4335),Color(0xFF4285F4)],stops:[0,.28,.52,.76,1]).createShader(bounds),child:Text('G',style:TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w900))));
}

class _Feature extends StatelessWidget {
  final IconData icon; final Color color; final String title, subtitle;
  _Feature({required this.icon, required this.color, required this.title, required this.subtitle});
  @override Widget build(BuildContext context) => Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: color.withOpacity(.10), borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: color)), SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(color: navy, fontWeight: FontWeight.w800)), SizedBox(height: 3), Text(subtitle, style: TextStyle(color: Color(0xFF8190A0), fontSize: 12))]))]);
}

class AppShell extends StatefulWidget {
  final SharedPreferences prefs;
  AppShell({super.key, required this.prefs});
  @override State<AppShell> createState() => _AppShellState();
}
class _AppShellState extends State<AppShell> {
  int tab = 0;
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: SafeArea(child: IndexedStack(index: tab, children: [NewsPage(name: widget.prefs.getString('student_name') ?? 'صديقنا'), LanguagePage(), AusbildungPage()])),
    bottomNavigationBar: SafeArea(top: false, maintainBottomViewPadding: true, minimum: EdgeInsets.fromLTRB(15, 6, 15, 18), child: ClipRRect(borderRadius: BorderRadius.circular(26), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18), child: Container(
      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface.withOpacity(.94), borderRadius: BorderRadius.circular(26), border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withOpacity(.65), width: 1.2), boxShadow: [BoxShadow(color: navy.withOpacity(.10), blurRadius: 25, offset: Offset(0, 8))]),
      child: Row(children: [
        _Nav(icon: Icons.home_rounded, label: 'الرئيسية', active: tab == 0, color: blue, tap: () => setState(() => tab = 0)),
        _Nav(icon: Icons.translate_rounded, label: 'تعلّم اللغة', active: tab == 1, color: cyan, tap: () => setState(() => tab = 1)),
        _Nav(icon: Icons.work_outline_rounded, label: 'التدريب المهني', active: tab == 2, color: mint, tap: () => setState(() => tab = 2)),
      ]),
    )))));
}
class _Nav extends StatelessWidget {
  final IconData icon; final String label; final bool active; final Color color; final VoidCallback tap;
  _Nav({required this.icon, required this.label, required this.active, required this.color, required this.tap});
  @override Widget build(BuildContext context) => Expanded(child: InkWell(onTap: tap, borderRadius: BorderRadius.circular(20), child: AnimatedContainer(duration: Duration(milliseconds: 220), padding: EdgeInsets.symmetric(vertical: 10, horizontal: 3), decoration: BoxDecoration(color: active ? color.withOpacity(.12) : Colors.transparent, borderRadius: BorderRadius.circular(19)), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: active ? color : Color(0xFF8998A8), size: 23), SizedBox(height: 4), Text(label, maxLines: 1, style: TextStyle(fontSize: 10.5, fontWeight: active ? FontWeight.w900 : FontWeight.w600, color: active ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurfaceVariant))]))));
}

class _TopAction extends StatelessWidget { final IconData icon; final VoidCallback onTap; _TopAction({required this.icon, required this.onTap}); @override Widget build(BuildContext context) => Material(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(14), child: InkWell(onTap: onTap, child: SizedBox(width: 43, height: 43, child: Icon(icon, color: Theme.of(context).colorScheme.onSurface)))); }

Future<void> widgetPrefsSetDark(bool value) async { final p = await SharedPreferences.getInstance(); await p.setBool('dark_mode', value); }

class NewsPage extends StatelessWidget {
  final String name;
  NewsPage({super.key, required this.name});
  @override Widget build(BuildContext context) => ListView(padding: EdgeInsets.fromLTRB(19, 17, 19, 22), children: [
    Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('أهلاً بيك 👋', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)), Text(name, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 25, fontWeight: FontWeight.w900))])), _TopAction(icon: Icons.notifications_none_rounded, onTap: () => showDialog(context: context, builder: (_) => AlertDialog(title: Text('الإشعارات'), content: Text('ماكو إشعارات جديدة حالياً.')))), SizedBox(width: 8), _TopAction(icon: darkMode.value ? Icons.light_mode_rounded : Icons.dark_mode_outlined, onTap: () async { darkMode.value = !darkMode.value; await widgetPrefsSetDark(darkMode.value); })]),
    SizedBox(height: 20),
    Container(padding: EdgeInsets.all(20), decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF1C4262), Color(0xFF347FC0)]), borderRadius: BorderRadius.circular(25)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Deutsch & Ausbildung', style: TextStyle(color: Colors.white70)), SizedBox(height: 9), Text('خطوتك الأولى نحو الألمانية ومستقبلك المهني', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, height: 1.4)), SizedBox(height: 13), Text('تعلّم • تطوّر • انطلق ✨', style: TextStyle(color: Colors.white70))])),
    SizedBox(height: 23),
    Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withOpacity(.7)),
        boxShadow: [BoxShadow(color: navy.withOpacity(.06), blurRadius: 22, offset: Offset(0, 9))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 43, height: 43, decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF347FC0), Color(0xFF54B8C5)]), borderRadius: BorderRadius.circular(15)), child: Icon(Icons.auto_awesome_rounded, color: Colors.white)),
          SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('مساحة إلك', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11, fontWeight: FontWeight.w700)),
            Text('أخبار الطلاب', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 19, fontWeight: FontWeight.w900)),
          ])),
          Container(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: cyan.withOpacity(.12), borderRadius: BorderRadius.circular(20)), child: Text('طاقة إيجابية ✨', style: TextStyle(color: cyan, fontSize: 10, fontWeight: FontWeight.w800))),
        ]),
        SizedBox(height: 16),
        Container(width: double.infinity, padding: EdgeInsets.all(17), decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF173B59), Color(0xFF286D91), Color(0xFF397FC0)]), borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('كلمة إلك اليوم 💙', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700)),
          SizedBox(height: 9),
          Text('لا تنتظر تصير جاهز 100%… ابدأ من هسه!', style: TextStyle(color: Colors.white, fontSize: 19, height: 1.45, fontWeight: FontWeight.w900)),
          SizedBox(height: 8),
          Text('كلمة ألمانية جديدة، درس صغير، أو معلومة عن Ausbildung… كل خطوة تسويها اليوم تقرّبك من الشي اللي تطمحله. لا تقارن نفسك بغيرك، قارن نفسك بأمس.', style: TextStyle(color: Colors.white.withOpacity(.88), fontSize: 12, height: 1.8)),
          SizedBox(height: 12),
          Row(children: [Icon(Icons.favorite_rounded, color: Color(0xFFFFD58A), size: 16), SizedBox(width: 6), Text('شد حيلك، إنت كدّها!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12))]),
        ])),
        SizedBox(height: 12),
        Row(children: [
          Expanded(child: _MotivationMini(icon: Icons.menu_book_rounded, color: blue, title: 'خطوة كل يوم', message: 'حتى القليل إذا تداوم عليه يصنع فرق كبير.')),
          SizedBox(width: 10),
          Expanded(child: _MotivationMini(icon: Icons.rocket_launch_rounded, color: mint, title: 'لا توقف', message: 'تعب اليوم هو فخر باچر، كمّل طريقك.')),
        ]),
      ]),
    ),
    SizedBox(height: 20), _Heading(title: 'أقسام التطبيق', sub: 'كلشي تحتاجه بمكان واحد'), SizedBox(height: 12),
    Row(children: [Expanded(child: _Quick(icon: Icons.translate, title: 'تعلّم اللغة', sub: 'دروس وتمارين', color: cyan)), SizedBox(width: 10), Expanded(child: _Quick(icon: Icons.work_outline, title: 'التدريب المهني', sub: 'تخصصات وفرص', color: mint))]),
  ]);
}
class _Heading extends StatelessWidget { final String title, sub; _Heading({required this.title, required this.sub}); @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w900, fontSize: 19)), SizedBox(height: 3), Text(sub, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12))]); }

class _MotivationMini extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, message;
  _MotivationMini({required this.icon, required this.color, required this.title, required this.message});
  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: 135),
    padding: EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withOpacity(.8)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 37, height: 37, decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 21)),
      SizedBox(height: 10),
      Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w900, fontSize: 12)),
      SizedBox(height: 5),
      Text(message, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11, height: 1.55)),
    ]),
  );
}

class _Quick extends StatelessWidget { final IconData icon; final String title, sub; final Color color; _Quick({required this.icon, required this.title, required this.sub, required this.color}); @override Widget build(BuildContext context) => Container(padding: EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme.of(context).colorScheme.outlineVariant)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color, size: 25), SizedBox(height: 9), Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w900, fontSize: 13)), Text(sub, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11))])); }

class LanguagePage extends StatelessWidget {
  LanguagePage({super.key});
  @override Widget build(BuildContext context) {
    final levels = [['A1','مبتدئ','الحروف والتعارف والتحيات',blue],['A2','أساسي','الحياة اليومية والتواصل',cyan],['B1','متوسط','المحادثة والعمل والدراسة',mint],['B2','فوق المتوسط','تواصل أكثر استقلالية',Color(0xFF9B86CF)]];
    return ListView(padding: EdgeInsets.fromLTRB(19, 19, 19, 22), children: [
      Text('تعلّم اللغة الألمانية', style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 23)), SizedBox(height: 6), Text('ابدأ من مستواك وتقدّم خطوة بخطوة', style: TextStyle(color: Color(0xFF81909F))),
      SizedBox(height: 18), Container(padding: EdgeInsets.all(18), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(21)), child: Row(children: [Icon(Icons.headphones_rounded, color: cyan, size: 40), SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Deutsch jeden Tag', style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 16)), SizedBox(height: 4), Text('خصص عشر دقائق يومياً لتطوير لغتك.', style: TextStyle(color: Color(0xFF718796), fontSize: 12))]))])),
      SizedBox(height: 22), Text('مستويات اللغة', style: TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.w900)), SizedBox(height: 11),
      ...levels.map((l) => Padding(padding: EdgeInsets.only(bottom: 10), child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LevelPage(level: l[0] as String, title: l[1] as String))), child: Container(padding: EdgeInsets.all(15), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)), child: Row(children: [Container(width: 51, height: 51, alignment: Alignment.center, decoration: BoxDecoration(color: (l[3] as Color).withOpacity(.12), borderRadius: BorderRadius.circular(15)), child: Text(l[0] as String, style: TextStyle(color: l[3] as Color, fontWeight: FontWeight.w900, fontSize: 18))), SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text((l[1] as String) + ' • ' + (l[0] as String), style: TextStyle(color: navy, fontWeight: FontWeight.w900)), SizedBox(height: 4), Text(l[2] as String, style: TextStyle(color: Color(0xFF81909F), fontSize: 12))])), Icon(Icons.chevron_left, color: blue)]))))),
    ]);
  }
}
class LevelPage extends StatelessWidget {
  final String level, title;
  LevelPage({super.key, required this.level, required this.title});
  @override
  Widget build(BuildContext context) {
    final topics = level == 'A1'
        ? [['الحروف والأصوات', 'Das Alphabet'], ['التحيات والتعارف', 'Begrüßung und Vorstellung'], ['الأرقام والعمر', 'Zahlen und Alter'], ['الأيام والوقت', 'Tage und Uhrzeit'], ['العائلة', 'Die Familie'], ['الطعام والشراب', 'Essen und Trinken']]
        : [['مفردات المستوى', 'Wortschatz'], ['القواعد الأساسية', 'Grammatik'], ['الاستماع والمحادثة', 'Hören und Sprechen'], ['القراءة والكتابة', 'Lesen und Schreiben']];
    return Scaffold(
      appBar: AppBar(title: Text('المستوى ' + level)),
      body: ListView(
        padding: EdgeInsets.all(18),
        children: [
          Text(title + ' • ' + level, style: TextStyle(color: navy, fontSize: 23, fontWeight: FontWeight.w900)),
          SizedBox(height: 7),
          Text('اختار درس حتى تبدأ التعلّم.', style: TextStyle(color: Color(0xFF81909F))),
          SizedBox(height: 15),
          ...topics.asMap().entries.map((entry) {
            return Card(
              color: Theme.of(context).colorScheme.surface,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(0xFFEFF6FF),
                  child: Text((entry.key + 1).toString(), style: TextStyle(color: blue, fontWeight: FontWeight.w900)),
                ),
                title: Text(entry.value[0], style: TextStyle(color: navy, fontWeight: FontWeight.bold)),
                subtitle: Text(entry.value[1]),
                trailing: Icon(Icons.chevron_left, color: blue),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonPage(title: entry.value[0], level: level))),
              ),
            );
          }),
        ],
      ),
    );
  }
}
class LessonPage extends StatelessWidget {
  final String title, level;
  LessonPage({super.key, required this.title, required this.level});
  @override Widget build(BuildContext context) {
    final phrases = [['Hallo!','مرحباً'],['Guten Morgen!','صباح الخير'],['Wie heißt du?','ما اسمك؟'],['Ich heiße Ahmed.','اسمي أحمد.'],['Danke schön.','شكراً جزيلاً'],['Bitte!','عفواً / تفضل'],['Auf Wiedersehen!','إلى اللقاء']];
    return Scaffold(appBar: AppBar(title: Text('درس ' + level)), body: ListView(padding: EdgeInsets.all(19), children: [Text(title, style: TextStyle(color: navy, fontSize: 23, fontWeight: FontWeight.w900)), SizedBox(height: 7), Text('اقرأ الجملة الألمانية وحاول تكررها بصوتك.', style: TextStyle(color: Color(0xFF81909F))), SizedBox(height: 16), ...phrases.map((p) => Container(margin: EdgeInsets.only(bottom: 9), padding: EdgeInsets.all(15), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: border)), child: Row(children: [Icon(Icons.volume_up_rounded, color: cyan), SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p[0], style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 17)), SizedBox(height: 4), Text(p[1], style: TextStyle(color: Color(0xFF81909F)))]))]))), Text('هذا محتوى تمهيدي، وستُضاف وحدات وتمارين أكثر لكل مستوى.', style: TextStyle(color: Color(0xFF8998A7), fontSize: 12))]));
  }
}

class AusbildungPage extends StatelessWidget {
  AusbildungPage({super.key});
  @override Widget build(BuildContext context) {
    final jobs = [
      ['Pflegefachmann/-frau','التمريض والرعاية الصحية','رعاية المرضى ومساندة الفرق الطبية.',Icons.health_and_safety_outlined,blue],
      ['Fachinformatiker/in','تقنية المعلومات','تطوير البرمجيات والشبكات والأنظمة.',Icons.computer_rounded,cyan],
      ['Mechatroniker/in','الميكاترونكس','الجمع بين الميكانيك والإلكترونيات والتحكم.',Icons.precision_manufacturing_outlined,mint],
      ['Hotelfachmann/-frau','إدارة الفنادق','العمل في الاستقبال وخدمات الضيافة.',Icons.hotel_outlined,Color(0xFF9B86CF)],
      ['Koch/Köchin','الطبخ وفنون الطعام','تحضير الطعام والعمل ضمن المطابخ المهنية.',Icons.restaurant_menu_rounded,Color(0xFFD99A56)],
    ];
    return ListView(padding: EdgeInsets.fromLTRB(19, 19, 19, 22), children: [
      Text('التدريب المهني Ausbildung', style: TextStyle(color: navy, fontSize: 23, fontWeight: FontWeight.w900)), SizedBox(height: 6), Text('تعرّف على نظام التدريب المهني المزدوج في ألمانيا.', style: TextStyle(color: Color(0xFF81909F))),
      SizedBox(height: 17), Container(padding: EdgeInsets.all(18), decoration: BoxDecoration(gradient: LinearGradient(colors: [Theme.of(context).colorScheme.surfaceContainerHighest, Theme.of(context).colorScheme.surface]), borderRadius: BorderRadius.circular(21)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.workspace_premium_outlined, color: mint, size: 35), SizedBox(height: 8), Text('شنو هو Ausbildung؟', style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 18)), SizedBox(height: 6), Text('هو تدريب مهني يجمع عادةً بين التعلّم النظري في مدرسة مهنية والتطبيق العملي داخل شركة أو مؤسسة. تختلف الشروط والمدة والراتب حسب المهنة والعقد.', style: TextStyle(color: Color(0xFF6F877F), height: 1.6, fontSize: 13))])),
      SizedBox(height: 20), Text('مجالات مهنية', style: TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.w900)), SizedBox(height: 11),
      ...jobs.map((j) => Padding(padding: EdgeInsets.only(bottom: 10), child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CareerPage(title: j[0] as String, arabic: j[1] as String, description: j[2] as String))), child: Container(padding: EdgeInsets.all(15), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)), child: Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: (j[4] as Color).withOpacity(.11), borderRadius: BorderRadius.circular(15)), child: Icon(j[3] as IconData, color: j[4] as Color)), SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(j[0] as String, style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 14)), SizedBox(height: 3), Text(j[1] as String, style: TextStyle(color: Color(0xFF81909F), fontSize: 12))])), Icon(Icons.chevron_left, color: blue)]))))),
      SizedBox(height: 6), Text('تختلف شروط القبول واللغة والراتب والمدة حسب المهنة وصاحب العمل والولاية؛ راجع الإعلان والعقد الرسمي قبل التقديم.', style: TextStyle(color: Color(0xFF8998A7), fontSize: 12, height: 1.5)),
    ]);
  }
}
class CareerPage extends StatelessWidget {
  final String title, arabic, description;
  CareerPage({super.key, required this.title, required this.arabic, required this.description});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('تفاصيل التخصص')), body: ListView(padding: EdgeInsets.all(19), children: [
    Container(height: 120, decoration: BoxDecoration(gradient: LinearGradient(colors: [Theme.of(context).colorScheme.surfaceContainerHighest, Theme.of(context).colorScheme.surface]), borderRadius: BorderRadius.circular(22)), child: Center(child: Icon(Icons.work_outline_rounded, color: mint, size: 62))),
    SizedBox(height: 18), Text(title, style: TextStyle(color: navy, fontSize: 22, fontWeight: FontWeight.w900)), SizedBox(height: 5), Text(arabic, style: TextStyle(color: cyan, fontWeight: FontWeight.w800)), SizedBox(height: 14), Text(description, style: TextStyle(color: Color(0xFF6F8090), height: 1.7)),
    SizedBox(height: 20), Text('قبل التقديم', style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 17)), SizedBox(height: 9),
    _Tip(text: 'راجع مستوى اللغة الألمانية المطلوب في إعلان الوظيفة.'), _Tip(text: 'جهّز السيرة الذاتية والشهادات المترجمة عند الحاجة.'), _Tip(text: 'تأكد من شروط التأشيرة والاعتراف بالشهادة من المصادر الرسمية.'),
    SizedBox(height: 14), Text('هذه معلومات تعريفية عامة وليست عرض تدريب أو ضمان قبول.', style: TextStyle(color: Color(0xFF8998A7), fontSize: 12)),
  ]));
}
class _Tip extends StatelessWidget { final String text; _Tip({required this.text}); @override Widget build(BuildContext context) => Padding(padding: EdgeInsets.only(bottom: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.check_circle_outline, color: mint, size: 19), SizedBox(width: 9), Expanded(child: Text(text, style: TextStyle(color: Color(0xFF718293), height: 1.5)))])); }
