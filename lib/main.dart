import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

final ValueNotifier<bool> darkMode = ValueNotifier(false);

const navy = Color(0xFF18324B), blue = Color(0xFF397FD5), cyan = Color(0xFF54B8C5), mint = Color(0xFF64B69A), bg = Color(0xFFF7FAFC), border = Color(0xFFE8EEF3);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final prefs = await SharedPreferences.getInstance();
  darkMode.value = prefs.getBool('dark_mode') ?? false;
  runApp(DeutschApp(prefs: prefs));
}

class DeutschApp extends StatelessWidget {
  final SharedPreferences prefs;
  const DeutschApp({super.key, required this.prefs});
  @override Widget build(BuildContext context) => ValueListenableBuilder<bool>(valueListenable: darkMode, builder: (context, dark, _) => MaterialApp(debugShowCheckedModeBanner: false, title: 'Deutsch & Ausbildung', themeMode: dark ? ThemeMode.dark : ThemeMode.light, theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: Colors.white, colorScheme: ColorScheme.fromSeed(seedColor: blue), fontFamily: 'Arial', appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: navy, elevation: 0)), darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.dark), fontFamily: 'Arial'), home: Directionality(textDirection: TextDirection.rtl, child: LoginPage(prefs: prefs))));
}

class LoginPage extends StatelessWidget {
  final SharedPreferences prefs;
  const LoginPage({super.key, required this.prefs});
  @override Widget build(BuildContext context) => Scaffold(body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(24, 22, 24, 28), children: [
    Align(alignment: Alignment.centerRight, child: _pill(Icons.language, 'Deutsch lernen')),
    const SizedBox(height: 32),
    Center(child: Container(width: 174, height: 174, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFEAF5FF), Color(0xFFE8F8F4)]), borderRadius: BorderRadius.circular(48), boxShadow: [BoxShadow(color: blue.withOpacity(.12), blurRadius: 35, offset: const Offset(0, 15))]), child: Stack(alignment: Alignment.center, children: [
      Positioned(top: 24, right: 25, child: Icon(Icons.auto_awesome, color: cyan.withOpacity(.8), size: 25)),
      const Icon(Icons.menu_book_rounded, size: 78, color: navy),
      Positioned(bottom: 24, left: 26, child: Container(width: 42, height: 42, decoration: const BoxDecoration(color: blue, shape: BoxShape.circle), child: const Icon(Icons.translate, color: Colors.white))),
    ]))),
    const SizedBox(height: 30),
    const Text('تعلّم الألمانية،\nوافتح آفاق مستقبلك', textAlign: TextAlign.center, style: TextStyle(fontSize: 29, height: 1.35, fontWeight: FontWeight.w900, color: navy)),
    const SizedBox(height: 12),
    const Text('من أول كلمة ألمانية إلى اكتشاف طريقك المهني في ألمانيا', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF718296), height: 1.7, fontSize: 15)),
    const SizedBox(height: 28),
    const _Feature(icon: Icons.school_outlined, color: blue, title: 'تعلّم اللغة الألمانية', subtitle: 'دروس مرتبة من A1 إلى B2'),
    const SizedBox(height: 12),
    const _Feature(icon: Icons.work_outline, color: mint, title: 'التدريب المهني Ausbildung', subtitle: 'تخصصات ومعلومات وخطوات التقديم'),
    const SizedBox(height: 28),
    SizedBox(height: 58, child: FilledButton(onPressed: () async { try { final account = await GoogleSignIn(scopes: ['email'], serverClientId: '1094083482631-m9mfes06thrn1iloin6njibfu1ject7m.apps.googleusercontent.com').signIn(); if (account == null) return; final tokens = await account.authentication; final credential = GoogleAuthProvider.credential(accessToken: tokens.accessToken, idToken: tokens.idToken); await FirebaseAuth.instance.signInWithCredential(credential); if (!context.mounted) return; Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AppShell(prefs: prefs))); } catch (e) { if (!context.mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذّر تسجيل الدخول: $e'))); } },
      style: FilledButton.styleFrom(backgroundColor: navy, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [ _GoogleMark(), SizedBox(width: 12), Text('المتابعة باستخدام Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)) ]))),
    const SizedBox(height: 12),
    OutlinedButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AppShell(prefs: prefs))), style: OutlinedButton.styleFrom(foregroundColor: navy, side: const BorderSide(color: border), minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: const Text('استعراض التطبيق بدون تسجيل')),
    const SizedBox(height: 15),
    const Text('مساحة تعليمية تجمع اللغة والفرص المهنية', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9AA8B6), fontSize: 12)),
  ])));
}

Widget _pill(IconData icon, String text) => Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8), decoration: BoxDecoration(color: const Color(0xFFF0F7FF), borderRadius: BorderRadius.circular(30)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: blue, size: 17), const SizedBox(width: 7), Text(text, style: const TextStyle(color: navy, fontWeight: FontWeight.w700))]));
class _GoogleMark extends StatelessWidget { const _GoogleMark(); @override Widget build(BuildContext context) => Container(width: 28, height: 28, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)), child: const Center(child: Text('G', style: TextStyle(color: Color(0xFF4285F4), fontWeight: FontWeight.w900, fontSize: 20)))); }
class _Feature extends StatelessWidget {
  final IconData icon; final Color color; final String title, subtitle;
  const _Feature({required this.icon, required this.color, required this.title, required this.subtitle});
  @override Widget build(BuildContext context) => Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: color.withOpacity(.10), borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: color)), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: navy, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: Color(0xFF8190A0), fontSize: 12))]))]);
}

class AppShell extends StatefulWidget {
  final SharedPreferences prefs;
  const AppShell({super.key, required this.prefs});
  @override State<AppShell> createState() => _AppShellState();
}
class _AppShellState extends State<AppShell> {
  int tab = 0;
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: SafeArea(child: IndexedStack(index: tab, children: [NewsPage(name: widget.prefs.getString('student_name') ?? 'صديقنا'), const LanguagePage(), const AusbildungPage()])),
    bottomNavigationBar: SafeArea(top: false, maintainBottomViewPadding: true, minimum: const EdgeInsets.fromLTRB(15, 6, 15, 18), child: ClipRRect(borderRadius: BorderRadius.circular(26), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18), child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface.withOpacity(.94), borderRadius: BorderRadius.circular(26), border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withOpacity(.65), width: 1.2), boxShadow: [BoxShadow(color: navy.withOpacity(.10), blurRadius: 25, offset: const Offset(0, 8))]),
      child: Row(children: [
        _Nav(icon: Icons.home_rounded, label: 'الرئيسية', active: tab == 0, color: blue, tap: () => setState(() => tab = 0)),
        _Nav(icon: Icons.translate_rounded, label: 'تعلّم اللغة', active: tab == 1, color: cyan, tap: () => setState(() => tab = 1)),
        _Nav(icon: Icons.work_outline_rounded, label: 'التدريب المهني', active: tab == 2, color: mint, tap: () => setState(() => tab = 2)),
      ]),
    )))));
}
class _Nav extends StatelessWidget {
  final IconData icon; final String label; final bool active; final Color color; final VoidCallback tap;
  const _Nav({required this.icon, required this.label, required this.active, required this.color, required this.tap});
  @override Widget build(BuildContext context) => Expanded(child: InkWell(onTap: tap, borderRadius: BorderRadius.circular(20), child: AnimatedContainer(duration: const Duration(milliseconds: 220), padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3), decoration: BoxDecoration(color: active ? color.withOpacity(.12) : Colors.transparent, borderRadius: BorderRadius.circular(19)), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: active ? color : const Color(0xFF8998A8), size: 23), const SizedBox(height: 4), Text(label, maxLines: 1, style: TextStyle(fontSize: 10.5, fontWeight: active ? FontWeight.w900 : FontWeight.w600, color: active ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurfaceVariant))]))));
}

class _TopAction extends StatelessWidget { final IconData icon; final VoidCallback onTap; const _TopAction({required this.icon, required this.onTap}); @override Widget build(BuildContext context) => Material(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(14), child: InkWell(onTap: onTap, child: SizedBox(width: 43, height: 43, child: Icon(icon, color: Theme.of(context).colorScheme.onSurface)))); }

Future<void> widgetPrefsSetDark(bool value) async { final p = await SharedPreferences.getInstance(); await p.setBool('dark_mode', value); }

class NewsPage extends StatelessWidget {
  final String name;
  const NewsPage({super.key, required this.name});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(19, 17, 19, 22), children: [
    Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('أهلاً بيك 👋', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)), Text(name, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 25, fontWeight: FontWeight.w900))])), _TopAction(icon: Icons.notifications_none_rounded, onTap: () => showDialog(context: context, builder: (_) => const AlertDialog(title: Text('الإشعارات'), content: Text('ماكو إشعارات جديدة حالياً.')))), const SizedBox(width: 8), _TopAction(icon: darkMode.value ? Icons.light_mode_rounded : Icons.dark_mode_outlined, onTap: () async { darkMode.value = !darkMode.value; await widgetPrefsSetDark(darkMode.value); })]),
    const SizedBox(height: 20),
    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1C4262), Color(0xFF347FC0)]), borderRadius: BorderRadius.circular(25)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Deutsch & Ausbildung', style: TextStyle(color: Colors.white70)), SizedBox(height: 9), Text('خطوتك الأولى نحو الألمانية ومستقبلك المهني', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, height: 1.4)), SizedBox(height: 13), Text('تعلّم • تطوّر • انطلق ✨', style: TextStyle(color: Colors.white70))])),
    const SizedBox(height: 23),
    const _Heading(title: 'أخبار الطلاب', sub: 'مساحتك للكلام الحلو والتحفيز ✨'),
    const SizedBox(height: 12),
    Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF173B59), Color(0xFF286D91), Color(0xFF397FC0)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: blue.withOpacity(.18), blurRadius: 22, offset: const Offset(0, 10))],
      ),
      child: Stack(children: [
        Positioned(left: 0, top: 0, child: Icon(Icons.auto_awesome_rounded, color: Colors.white.withOpacity(.22), size: 35)),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 38, height: 38, decoration: BoxDecoration(color: Colors.white.withOpacity(.15), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.favorite_rounded, color: Color(0xFFFFD58A), size: 21)),
            const SizedBox(width: 10),
            const Text('كلمة إلك اليوم', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, fontSize: 12)),
          ]),
          const SizedBox(height: 15),
          const Text('لا تستصغر أي خطوة تسويها اليوم…', style: TextStyle(color: Colors.white, fontSize: 19, height: 1.5, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          const Text('حتى لو تتعلم كلمة وحدة بالألماني، أو تقرأ معلومة جديدة عن التدريب المهني؛ إنت ديبني مستقبلك شويّة شويّة. استمر، ترى تعبك ما يضيع 💙', style: TextStyle(color: Colors.white.withOpacity(.86), fontSize: 13, height: 1.8)),
        ]),
      ]),
    ),
    const SizedBox(height: 11),
    Row(children: [
      Expanded(child: _MotivationMini(icon: Icons.school_rounded, color: cyan, title: 'شد حيلك بالدراسة', message: 'مو لازم تكون سريع، المهم لا توقف.')),
      const SizedBox(width: 10),
      Expanded(child: _MotivationMini(icon: Icons.rocket_launch_rounded, color: mint, title: 'مستقبلك يستاهل', message: 'كل يوم تتقدم بيه هو فوز إلك.')),
    ]),
    const SizedBox(height: 20), const _Heading(title: 'أقسام التطبيق', sub: 'كلشي تحتاجه بمكان واحد'), const SizedBox(height: 12),
    const Row(children: [Expanded(child: _Quick(icon: Icons.translate, title: 'تعلّم اللغة', sub: 'دروس وتمارين', color: cyan)), SizedBox(width: 10), Expanded(child: _Quick(icon: Icons.work_outline, title: 'التدريب المهني', sub: 'تخصصات وفرص', color: mint))]),
  ]);
}
class _Heading extends StatelessWidget { final String title, sub; const _Heading({required this.title, required this.sub}); @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w900, fontSize: 19)), const SizedBox(height: 3), Text(sub, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12))]); }
class _NewsCard extends StatelessWidget {
  final IconData icon; final Color color; final String tag, title, body, date;
  const _NewsCard({required this.icon, required this.color, required this.tag, required this.title, required this.body, required this.date});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: Theme.of(context).colorScheme.outlineVariant)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withOpacity(.11), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Text(tag, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11)), const Spacer(), Text(date, style: const TextStyle(color: Color(0xFFA1ACB7), fontSize: 10))]), const SizedBox(height: 5), Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w900, fontSize: 14)), const SizedBox(height: 4), Text(body, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.5, fontSize: 12))]))]));
}

class _MotivationMini extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, message;
  const _MotivationMini({required this.icon, required this.color, required this.title, required this.message});
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 135),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withOpacity(.8)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 37, height: 37, decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 21)),
      const SizedBox(height: 10),
      Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w900, fontSize: 12)),
      const SizedBox(height: 5),
      Text(message, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11, height: 1.55)),
    ]),
  );
}

class _Quick extends StatelessWidget { final IconData icon; final String title, sub; final Color color; const _Quick({required this.icon, required this.title, required this.sub, required this.color}); @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme.of(context).colorScheme.outlineVariant)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color, size: 25), const SizedBox(height: 9), Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w900, fontSize: 13)), Text(sub, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11))])); }

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});
  @override Widget build(BuildContext context) {
    final levels = [['A1','مبتدئ','الحروف والتعارف والتحيات',blue],['A2','أساسي','الحياة اليومية والتواصل',cyan],['B1','متوسط','المحادثة والعمل والدراسة',mint],['B2','فوق المتوسط','تواصل أكثر استقلالية',const Color(0xFF9B86CF)]];
    return ListView(padding: const EdgeInsets.fromLTRB(19, 19, 19, 22), children: [
      const Text('تعلّم اللغة الألمانية', style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 23)), const SizedBox(height: 6), const Text('ابدأ من مستواك وتقدّم خطوة بخطوة', style: TextStyle(color: Color(0xFF81909F))),
      const SizedBox(height: 18), Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFFEFF8FA), borderRadius: BorderRadius.circular(21)), child: const Row(children: [Icon(Icons.headphones_rounded, color: cyan, size: 40), SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Deutsch jeden Tag', style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 16)), SizedBox(height: 4), Text('خصص عشر دقائق يومياً لتطوير لغتك.', style: TextStyle(color: Color(0xFF718796), fontSize: 12))]))])),
      const SizedBox(height: 22), const Text('مستويات اللغة', style: TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.w900)), const SizedBox(height: 11),
      ...levels.map((l) => Padding(padding: const EdgeInsets.only(bottom: 10), child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LevelPage(level: l[0] as String, title: l[1] as String))), child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)), child: Row(children: [Container(width: 51, height: 51, alignment: Alignment.center, decoration: BoxDecoration(color: (l[3] as Color).withOpacity(.12), borderRadius: BorderRadius.circular(15)), child: Text(l[0] as String, style: TextStyle(color: l[3] as Color, fontWeight: FontWeight.w900, fontSize: 18))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text((l[1] as String) + ' • ' + (l[0] as String), style: const TextStyle(color: navy, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(l[2] as String, style: const TextStyle(color: Color(0xFF81909F), fontSize: 12))])), const Icon(Icons.chevron_left, color: blue)]))))),
    ]);
  }
}
class LevelPage extends StatelessWidget {
  final String level, title;
  const LevelPage({super.key, required this.level, required this.title});
  @override
  Widget build(BuildContext context) {
    final topics = level == 'A1'
        ? [['الحروف والأصوات', 'Das Alphabet'], ['التحيات والتعارف', 'Begrüßung und Vorstellung'], ['الأرقام والعمر', 'Zahlen und Alter'], ['الأيام والوقت', 'Tage und Uhrzeit'], ['العائلة', 'Die Familie'], ['الطعام والشراب', 'Essen und Trinken']]
        : [['مفردات المستوى', 'Wortschatz'], ['القواعد الأساسية', 'Grammatik'], ['الاستماع والمحادثة', 'Hören und Sprechen'], ['القراءة والكتابة', 'Lesen und Schreiben']];
    return Scaffold(
      appBar: AppBar(title: Text('المستوى ' + level)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(title + ' • ' + level, style: const TextStyle(color: navy, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          const Text('اختار درس حتى تبدأ التعلّم.', style: TextStyle(color: Color(0xFF81909F))),
          const SizedBox(height: 15),
          ...topics.asMap().entries.map((entry) {
            return Card(
              color: Colors.white,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFEFF6FF),
                  child: Text((entry.key + 1).toString(), style: const TextStyle(color: blue, fontWeight: FontWeight.w900)),
                ),
                title: Text(entry.value[0], style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
                subtitle: Text(entry.value[1]),
                trailing: const Icon(Icons.chevron_left, color: blue),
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
  const LessonPage({super.key, required this.title, required this.level});
  @override Widget build(BuildContext context) {
    const phrases = [['Hallo!','مرحباً'],['Guten Morgen!','صباح الخير'],['Wie heißt du?','ما اسمك؟'],['Ich heiße Ahmed.','اسمي أحمد.'],['Danke schön.','شكراً جزيلاً'],['Bitte!','عفواً / تفضل'],['Auf Wiedersehen!','إلى اللقاء']];
    return Scaffold(appBar: AppBar(title: Text('درس ' + level)), body: ListView(padding: const EdgeInsets.all(19), children: [Text(title, style: const TextStyle(color: navy, fontSize: 23, fontWeight: FontWeight.w900)), const SizedBox(height: 7), const Text('اقرأ الجملة الألمانية وحاول تكررها بصوتك.', style: TextStyle(color: Color(0xFF81909F))), const SizedBox(height: 16), ...phrases.map((p) => Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: border)), child: Row(children: [const Icon(Icons.volume_up_rounded, color: cyan), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p[0], style: const TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 17)), const SizedBox(height: 4), Text(p[1], style: const TextStyle(color: Color(0xFF81909F)))]))]))), const Text('هذا محتوى تمهيدي، وستُضاف وحدات وتمارين أكثر لكل مستوى.', style: TextStyle(color: Color(0xFF8998A7), fontSize: 12))]));
  }
}

class AusbildungPage extends StatelessWidget {
  const AusbildungPage({super.key});
  @override Widget build(BuildContext context) {
    final jobs = [
      ['Pflegefachmann/-frau','التمريض والرعاية الصحية','رعاية المرضى ومساندة الفرق الطبية.',Icons.health_and_safety_outlined,blue],
      ['Fachinformatiker/in','تقنية المعلومات','تطوير البرمجيات والشبكات والأنظمة.',Icons.computer_rounded,cyan],
      ['Mechatroniker/in','الميكاترونكس','الجمع بين الميكانيك والإلكترونيات والتحكم.',Icons.precision_manufacturing_outlined,mint],
      ['Hotelfachmann/-frau','إدارة الفنادق','العمل في الاستقبال وخدمات الضيافة.',Icons.hotel_outlined,const Color(0xFF9B86CF)],
      ['Koch/Köchin','الطبخ وفنون الطعام','تحضير الطعام والعمل ضمن المطابخ المهنية.',Icons.restaurant_menu_rounded,const Color(0xFFD99A56)],
    ];
    return ListView(padding: const EdgeInsets.fromLTRB(19, 19, 19, 22), children: [
      const Text('التدريب المهني Ausbildung', style: TextStyle(color: navy, fontSize: 23, fontWeight: FontWeight.w900)), const SizedBox(height: 6), const Text('تعرّف على نظام التدريب المهني المزدوج في ألمانيا.', style: TextStyle(color: Color(0xFF81909F))),
      const SizedBox(height: 17), Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFEAF7F2), Color(0xFFF2FAF8)]), borderRadius: BorderRadius.circular(21)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.workspace_premium_outlined, color: mint, size: 35), SizedBox(height: 8), Text('شنو هو Ausbildung؟', style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 18)), SizedBox(height: 6), Text('هو تدريب مهني يجمع عادةً بين التعلّم النظري في مدرسة مهنية والتطبيق العملي داخل شركة أو مؤسسة. تختلف الشروط والمدة والراتب حسب المهنة والعقد.', style: TextStyle(color: Color(0xFF6F877F), height: 1.6, fontSize: 13))])),
      const SizedBox(height: 20), const Text('مجالات مهنية', style: TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.w900)), const SizedBox(height: 11),
      ...jobs.map((j) => Padding(padding: const EdgeInsets.only(bottom: 10), child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CareerPage(title: j[0] as String, arabic: j[1] as String, description: j[2] as String))), child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)), child: Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: (j[4] as Color).withOpacity(.11), borderRadius: BorderRadius.circular(15)), child: Icon(j[3] as IconData, color: j[4] as Color)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(j[0] as String, style: const TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 14)), const SizedBox(height: 3), Text(j[1] as String, style: const TextStyle(color: Color(0xFF81909F), fontSize: 12))])), const Icon(Icons.chevron_left, color: blue)]))))),
      const SizedBox(height: 6), const Text('تختلف شروط القبول واللغة والراتب والمدة حسب المهنة وصاحب العمل والولاية؛ راجع الإعلان والعقد الرسمي قبل التقديم.', style: TextStyle(color: Color(0xFF8998A7), fontSize: 12, height: 1.5)),
    ]);
  }
}
class CareerPage extends StatelessWidget {
  final String title, arabic, description;
  const CareerPage({super.key, required this.title, required this.arabic, required this.description});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('تفاصيل التخصص')), body: ListView(padding: const EdgeInsets.all(19), children: [
    Container(height: 120, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE9F5F4), Color(0xFFEEF4FF)]), borderRadius: BorderRadius.circular(22)), child: const Center(child: Icon(Icons.work_outline_rounded, color: mint, size: 62))),
    const SizedBox(height: 18), Text(title, style: const TextStyle(color: navy, fontSize: 22, fontWeight: FontWeight.w900)), const SizedBox(height: 5), Text(arabic, style: const TextStyle(color: cyan, fontWeight: FontWeight.w800)), const SizedBox(height: 14), Text(description, style: const TextStyle(color: Color(0xFF6F8090), height: 1.7)),
    const SizedBox(height: 20), const Text('قبل التقديم', style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 17)), const SizedBox(height: 9),
    const _Tip(text: 'راجع مستوى اللغة الألمانية المطلوب في إعلان الوظيفة.'), const _Tip(text: 'جهّز السيرة الذاتية والشهادات المترجمة عند الحاجة.'), const _Tip(text: 'تأكد من شروط التأشيرة والاعتراف بالشهادة من المصادر الرسمية.'),
    const SizedBox(height: 14), const Text('هذه معلومات تعريفية عامة وليست عرض تدريب أو ضمان قبول.', style: TextStyle(color: Color(0xFF8998A7), fontSize: 12)),
  ]));
}
class _Tip extends StatelessWidget { final String text; const _Tip({required this.text}); @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.check_circle_outline, color: mint, size: 19), const SizedBox(width: 9), Expanded(child: Text(text, style: const TextStyle(color: Color(0xFF718293), height: 1.5)))])); }
