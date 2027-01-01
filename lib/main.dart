import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

final ValueNotifier<bool> darkMode = ValueNotifier(false);

Color get navy => darkMode.value ? const Color(0xFFEAF1F8) : const Color(0xFF18324B);
const blue = Color(0xFF748B72), cyan = Color(0xFFB69A72), mint = Color(0xFF789889), bg = Color(0xFFF7FAFC), border = Color(0xFFE8EEF3);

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

class LoginPage extends StatefulWidget {
 final SharedPreferences prefs;
 const LoginPage({super.key, required this.prefs});
 @override State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
 bool _busy = false;

 Future<void> _signInWithGoogle() async {
   setState(() => _busy = true);
   try {
     final googleUser = await GoogleSignIn().signIn();
     if (googleUser == null) {
       if (mounted) setState(() => _busy = false);
       return;
     }
     final googleAuth = await googleUser.authentication;
     final credential = GoogleAuthProvider.credential(
       accessToken: googleAuth.accessToken,
       idToken: googleAuth.idToken,
     );
     final result = await FirebaseAuth.instance.signInWithCredential(credential);
     final accountName = (result.user?.displayName ?? googleUser.displayName ?? '').trim();
     await widget.prefs.setString('student_name',
       accountName.isNotEmpty ? accountName : 'صديقنا');
     if (!mounted) return;
     Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AppShell(prefs: widget.prefs)));
   } on FirebaseAuthException catch (e) {
     _message(switch (e.code) {
       'account-exists-with-different-credential' => 'هذا البريد مرتبط بطريقة تسجيل ثانية.',
       'operation-not-allowed' => 'تسجيل Google مو مفعّل بفايربيس. فعّله من Authentication.',
       'invalid-credential' => 'تعذّر التحقق من حساب Google. حاول مرة ثانية.',
       _ => 'تعذّر تسجيل الدخول: ${e.message ?? e.code}',
     });
   } catch (e) {
     _message('ما تم تسجيل الدخول. تأكد من الإنترنت وحاول مرة ثانية.');
   } finally {
     if (mounted) setState(() => _busy = false);
   }
 }

 void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));

 @override Widget build(BuildContext context) => Scaffold(
   backgroundColor: const Color(0xFF071321),
   body: Stack(children: [
     Positioned.fill(child: Image.asset('assets/cities/berlin.jpg', fit: BoxFit.cover)),
     Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF06101D).withOpacity(.28), const Color(0xFF06101D).withOpacity(.42), const Color(0xFF06101D).withOpacity(.68)], stops: const [0, .42, 1])))),
     Positioned(top: -90, left: -80, child: _GlowOrb(color: const Color(0xFFB69A72).withOpacity(.22), size: 250)),
     SafeArea(child: Padding(
       padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
       child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
         Row(children: [
           ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('assets/app_icon.png', width: 52, height: 52, fit: BoxFit.cover)),
           const SizedBox(width: 12),
           const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
             Text('DEUTSCH', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 2.2)),
             Text('& AUSBILDUNG', style: TextStyle(color: Color(0xFFE2C48C), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2.1)),
           ])),
           Material(color: Colors.white.withOpacity(.13), borderRadius: BorderRadius.circular(14), child: IconButton(onPressed: () async { darkMode.value = !darkMode.value; await widget.prefs.setBool('dark_mode', darkMode.value); }, icon: Icon(darkMode.value ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: Colors.white))),
         ]),
         const SizedBox(height: 38),
         const Text('أهلاً بيك من جديد 👋', style: TextStyle(color: Colors.white, fontSize: 29, height: 1.3, fontWeight: FontWeight.w900)),
         const SizedBox(height: 10),
         const Text('سجّل دخولك بحساب Google حتى تكمّل تعلّمك وتحفظ تقدّمك ودروسك.', style: TextStyle(color: Color(0xFFD5E1EA), fontSize: 13, height: 1.8)),
         const Spacer(),
         const _LoginDecor(),
         const Spacer(),
         Padding(
           padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
           child: Container(
             padding: const EdgeInsets.all(5),
             decoration: BoxDecoration(
               color: Colors.white.withOpacity(.13),
               borderRadius: BorderRadius.circular(25),
               border: Border.all(color: Colors.white.withOpacity(.38), width: 1.2),
               boxShadow: [BoxShadow(color: Colors.black.withOpacity(.22), blurRadius: 28, offset: const Offset(0, 12))],
             ),
             child: SizedBox(height: 62, width: double.infinity, child: FilledButton(
               onPressed: _busy ? null : _signInWithGoogle,
               style: FilledButton.styleFrom(
                 backgroundColor: Colors.white,
                 foregroundColor: const Color(0xFF1D2935),
                 elevation: 0,
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
               ),
               child: _busy
                 ? const SizedBox(width: 23, height: 23, child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF1D2935)))
                 : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                     const _GoogleMark(),
                     const SizedBox(width: 12),
                     const Text('المتابعة باستخدام Google', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                   ]),
             )),
           ),
         ),
       ]),
     )),
   ]),
 );
}

class _LoginDecor extends StatelessWidget {
 const _LoginDecor();
 @override Widget build(BuildContext context) => SizedBox(
   height: 220,
   child: Stack(alignment: Alignment.center, children: [
     Container(
       width: 190, height: 190,
       decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE2C48C).withOpacity(.28), width: 1.2)),
     ),
     Container(
       width: 148, height: 148,
       decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(.07), border: Border.all(color: Colors.white.withOpacity(.18)), boxShadow: [BoxShadow(color: const Color(0xFF8CA99B).withOpacity(.18), blurRadius: 45, spreadRadius: 8)]),
       child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
         Icon(Icons.auto_stories_rounded, color: Color(0xFFE2C48C), size: 43),
         SizedBox(height: 9),
         Text('LERNEN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 3, fontSize: 12)),
         SizedBox(height: 3),
         Text('WACHSEN • ERFOLG', style: TextStyle(color: Color(0xFFD5E1EA), fontSize: 7, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
       ]),
     ),
     Positioned(top: 12, right: 22, child: _DecorChip(icon: Icons.translate_rounded, label: 'Deutsch', rotate: -.08)),
     Positioned(bottom: 17, left: 13, child: _DecorChip(icon: Icons.school_rounded, label: 'Ausbildung', rotate: .06)),
     Positioned(top: 34, left: 25, child: Icon(Icons.star_rounded, color: const Color(0xFFE2C48C).withOpacity(.85), size: 20)),
     Positioned(bottom: 31, right: 32, child: Icon(Icons.auto_awesome_rounded, color: Colors.white.withOpacity(.8), size: 19)),
   ]),
 );
}

class _DecorChip extends StatelessWidget {
 final IconData icon; final String label; final double rotate;
 const _DecorChip({required this.icon, required this.label, required this.rotate});
 @override Widget build(BuildContext context) => Transform.rotate(
   angle: rotate,
   child: Container(
     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
     decoration: BoxDecoration(color: const Color(0xFF172B3A).withOpacity(.78), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white.withOpacity(.2)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.18), blurRadius: 15, offset: const Offset(0, 6))]),
     child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: const Color(0xFFE2C48C), size: 16), const SizedBox(width: 7), Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11))]),
   ),
 );
}

class _GoogleMark extends StatelessWidget {
 const _GoogleMark();
 @override Widget build(BuildContext context) => const Text('G', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Color(0xFF4285F4)));
}

class _GlowOrb extends StatelessWidget {
  final Color color; final double size;
  _GlowOrb({required this.color,required this.size});
  @override Widget build(BuildContext context)=>IgnorePointer(child:Container(width:size,height:size,decoration:BoxDecoration(shape:BoxShape.circle,boxShadow:[BoxShadow(color:color,blurRadius:70,spreadRadius:25)])));
}

class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.tint = Colors.white});
  final Widget child;
  final Color tint;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(.35), width: 1.2),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [tint.withOpacity(.24), tint.withOpacity(.05)],
          ),
        ),
        child: Material(type: MaterialType.transparency, child: child),
      ),
    ),
  );
}

class AppShell extends StatefulWidget {
  final SharedPreferences prefs;
  AppShell({super.key, required this.prefs});
  @override State<AppShell> createState() => _AppShellState();
}
class _AppShellState extends State<AppShell> {
  int tab = 0;
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: SafeArea(child: IndexedStack(index: tab, children: [NewsPage(name: widget.prefs.getString('student_name') ?? 'صديقنا'), LanguagePage(), AusbildungPage(), SettingsPage(prefs: widget.prefs)])),
    bottomNavigationBar: SafeArea(top: false, maintainBottomViewPadding: true, minimum: EdgeInsets.fromLTRB(18, 4, 18, 17), child: ClipRRect(borderRadius: BorderRadius.circular(24), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16), child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 2, vertical: 5),
      child: Row(children: [
        _Nav(icon: Icons.home_rounded, label: 'الرئيسية', active: tab == 0, color: blue, tap: () => setState(() => tab = 0)),
        _Nav(icon: Icons.translate_rounded, label: 'تعلّم اللغة', active: tab == 1, color: cyan, tap: () => setState(() => tab = 1)),
        _Nav(icon: Icons.work_outline_rounded, label: 'التدريب المهني', active: tab == 2, color: mint, tap: () => setState(() => tab = 2)),
        _Nav(icon: Icons.tune_rounded, label: 'الإعدادات', active: tab == 3, color: cyan, tap: () => setState(() => tab = 3)),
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
    CityCarousel(),
    SizedBox(height: 18),
    Container(padding: EdgeInsets.all(20), decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF243C35), Color(0xFF6F8771)]), borderRadius: BorderRadius.circular(25)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Deutsch & Ausbildung', style: TextStyle(color: Colors.white70)), SizedBox(height: 9), Text('خطوتك الأولى نحو الألمانية ومستقبلك المهني', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, height: 1.4)), SizedBox(height: 13), Text('تعلّم • تطوّر • انطلق ✨', style: TextStyle(color: Colors.white70))])),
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
          Container(width: 43, height: 43, decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF6F8771), Color(0xFFB69A72)]), borderRadius: BorderRadius.circular(15)), child: Icon(Icons.auto_awesome_rounded, color: Colors.white)),
          SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('مساحة إلك', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11, fontWeight: FontWeight.w700)),
            Text('أخبار الطلاب', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 19, fontWeight: FontWeight.w900)),
          ])),
          Container(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: cyan.withOpacity(.12), borderRadius: BorderRadius.circular(20)), child: Text('طاقة إيجابية ✨', style: TextStyle(color: cyan, fontSize: 10, fontWeight: FontWeight.w800))),
        ]),
        SizedBox(height: 16),
        Container(width: double.infinity, padding: EdgeInsets.all(17), decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF253D35), Color(0xFF526F60), Color(0xFF82947A)]), borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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

class CityCarousel extends StatefulWidget {
  const CityCarousel({super.key});
  @override State<CityCarousel> createState() => _CityCarouselState();
}
class _CityCarouselState extends State<CityCarousel> {
  final PageController controller = PageController(viewportFraction: .91);
  Timer? timer;
  int current = 0;
  int direction = 1;
  final cities = const [
    {'name':'برلين','latin':'BERLIN','tag':'قلب ألمانيا النابض','fact':'بوابة براندنبورغ ومعالم تاريخية وثقافية مميزة.','credit':'Fred Romero • CC BY 2.0','image':'assets/cities/berlin.jpg'},
    {'name':'هامبورغ','latin':'HAMBURG','tag':'مدينة الميناء الجميلة','fact':'مدينة بحرية تشتهر بالميناء وقاعة إلبفيلهارموني الموسيقية.','credit':'Fred Romero • CC BY 2.0','image':'assets/cities/hamburg.jpg'},
    {'name':'كولن','latin':'COLOGNE','tag':'سحر الراين والكاتدرائية','fact':'كاتدرائية كولن الشهيرة وإطلالات نهر الراين.','credit':'TeKappa • CC BY-SA 4.0','image':'assets/cities/cologne.jpg'},
    {'name':'ميونخ','latin':'MUNICH','tag':'أناقة بافاريا','fact':'ساحة مارين بلاتس ومبانيها التاريخية وأجواؤها البافارية.','credit':'Tspec7 • CC BY-SA 3.0','image':'assets/cities/munich.jpg'},
  ];
  @override void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !controller.hasClients) return;
      var next = current + direction;
      if (next >= cities.length || next < 0) {
        direction = -direction;
        next = current + direction;
      }
      controller.animateToPage(next, duration: const Duration(milliseconds: 850), curve: Curves.easeInOutCubic);
    });
  }
  @override void dispose() { timer?.cancel(); controller.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children:[Expanded(child:Text('اكتشف ألمانيا 🇩🇪',style:TextStyle(color:cs.onSurface,fontSize:19,fontWeight:FontWeight.w900))),Text('مدن تستاهل تنعرف',style:TextStyle(color:cs.onSurfaceVariant,fontSize:11))]),
      const SizedBox(height:11),
      SizedBox(height:205,child:PageView.builder(controller:controller,itemCount:cities.length,onPageChanged:(i)=>setState(() { current=i; if (current == cities.length - 1) direction=-1; else if (current == 0) direction=1; }),itemBuilder:(context,index){
        final city=cities[index];
        return Padding(padding:const EdgeInsets.only(left:8),child:GestureDetector(
          onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CityDetailPage(city:city))),
          child:ClipRRect(borderRadius:BorderRadius.circular(24),child:Stack(fit:StackFit.expand,children:[
            Image.asset(city['image']!,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF263F36),Color(0xFF718875)])),child:const Center(child:Icon(Icons.location_city_rounded,color:Colors.white54,size:75)))),
            DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.black.withOpacity(.04),Colors.black.withOpacity(.78)]))),
            Positioned(top:14,right:15,child:Container(padding:const EdgeInsets.symmetric(horizontal:11,vertical:6),decoration:BoxDecoration(color:Colors.black.withOpacity(.34),borderRadius:BorderRadius.circular(30),border:Border.all(color:Colors.white24)),child:Text(city['latin']!,style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w800,letterSpacing:1.4)))),
            Positioned(right:17,left:16,bottom:17,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(city['name']!,style:const TextStyle(color:Colors.white,fontSize:27,fontWeight:FontWeight.w900)),const SizedBox(height:3),Text(city['tag']!,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700)),const SizedBox(height:8),Row(children:[const Icon(Icons.touch_app_rounded,color:Color(0xFFFFD58A),size:16),const SizedBox(width:5),const Text('اضغط واكتشف المدينة',style:TextStyle(color:Colors.white70,fontSize:11))])]))
          ]))));
      })),
      const SizedBox(height:10),
      Row(mainAxisAlignment:MainAxisAlignment.center,children:List.generate(cities.length,(i)=>AnimatedContainer(duration:const Duration(milliseconds:250),margin:const EdgeInsets.symmetric(horizontal:3),width:current==i?22:7,height:7,decoration:BoxDecoration(color:current==i?blue:cs.outlineVariant,borderRadius:BorderRadius.circular(9)))))
    ]);
  }
}
class CityDetailPage extends StatelessWidget {
  final Map<String,String> city;
  const CityDetailPage({super.key,required this.city});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text('اكتشف '+city['name']!)),body:ListView(padding:const EdgeInsets.all(18),children:[
    ClipRRect(borderRadius:BorderRadius.circular(24),child:Image.asset(city['image']!,height:225,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(height:225,color:const Color(0xFF253D35),child:const Icon(Icons.location_city,color:Colors.white,size:70)))),
    const SizedBox(height:18),Text(city['name']!,style:TextStyle(color:Theme.of(context).colorScheme.onSurface,fontSize:27,fontWeight:FontWeight.w900)),
    const SizedBox(height:7),Text(city['tag']!,style:TextStyle(color:blue,fontWeight:FontWeight.w800)),
    const SizedBox(height:14),Text(city['fact']!,style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant,fontSize:15,height:1.8)),
    const SizedBox(height:8),Text('الصورة: '+(city['credit'] ?? 'Wikimedia Commons'),style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant,fontSize:10)),
    const SizedBox(height:18),Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(18),border:Border.all(color:Theme.of(context).colorScheme.outlineVariant)),child:const Text('تعلّم اسم المدينة بالألمانية، وحاول تستخدمها بجملة قصيرة. كل كلمة جديدة تقرّبك من فهم الحياة بألمانيا! ✨',style:TextStyle(height:1.8)))
  ]));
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
 @override Widget build(BuildContext context){final cs=Theme.of(context).colorScheme;final levels=[['A1','مبتدئ','الحروف والتعارف والتحيات',blue],['A2','أساسي','الحياة اليومية والتواصل',cyan],['B1','متوسط','المحادثة والعمل والدراسة',mint],['B2','فوق المتوسط','تواصل أكثر استقلالية',const Color(0xFF9B86CF)]];
 return ListView(padding:const EdgeInsets.all(19),children:[Text('تعلّم اللغة الألمانية',style:TextStyle(color:cs.onSurface,fontSize:24,fontWeight:FontWeight.w900)),const SizedBox(height:6),Text('اختار مستواك، وبعدها اختار المدرّس اللي يناسبك.',style:TextStyle(color:cs.onSurfaceVariant)),const SizedBox(height:18),Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF123B60),Color(0xFF197C91)]),borderRadius:BorderRadius.circular(22)),child:const Row(children:[Icon(Icons.headphones,color:Colors.white,size:38),SizedBox(width:12),Expanded(child:Text('محاضرة كل يوم تقرّبك من هدفك.',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800)))])),const SizedBox(height:22),_Heading(title:'مستويات اللغة',sub:'من البداية إلى المستوى المتقدم'),const SizedBox(height:12),
 ...levels.map((l){final color=l[3] as Color;return Padding(padding:const EdgeInsets.only(bottom:11),child:Material(color:cs.surface,borderRadius:BorderRadius.circular(19),child:InkWell(borderRadius:BorderRadius.circular(19),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LevelPage(level:l[0] as String,title:l[1] as String))),child:Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(borderRadius:BorderRadius.circular(19),border:Border.all(color:cs.outlineVariant)),child:Row(children:[Container(width:54,height:54,alignment:Alignment.center,decoration:BoxDecoration(color:color.withOpacity(.13),borderRadius:BorderRadius.circular(15)),child:Text(l[0] as String,style:TextStyle(color:color,fontWeight:FontWeight.w900,fontSize:19))),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text((l[1] as String)+' • '+(l[0] as String),style:TextStyle(color:cs.onSurface,fontWeight:FontWeight.w900)),const SizedBox(height:4),Text(l[2] as String,style:TextStyle(color:cs.onSurfaceVariant,fontSize:12))])),Icon(Icons.chevron_left,color:color)])))));})
 ]);}
}
class LevelPage extends StatelessWidget {
 final String level,title;
 LevelPage({super.key,required this.level,required this.title});
 @override Widget build(BuildContext context){
 final cs=Theme.of(context).colorScheme;
 final names=[['ضياء العبدالله','38 محاضرة','شرح متسلسل مع أمثلة وتطبيقات.',Icons.school,blue,true],['مدرّس القواعد','قريباً','قواعد اللغة بطريقة مبسطة.',Icons.auto_stories,cyan,false],['مدرّس المحادثة','قريباً','تدريب النطق والمواقف اليومية.',Icons.record_voice_over,mint,false],['مدرّس الاستماع','قريباً','تقوية فهم الكلام الألماني.',Icons.headphones,const Color(0xFF9B86CF),false],['مدرّس المفردات','قريباً','كلمات وتعبيرات كل يوم.',Icons.translate,const Color(0xFFD99A56),false]];
 return Scaffold(appBar:AppBar(title:Text('مدرّسو مستوى '+level)),body:ListView(padding:const EdgeInsets.all(18),children:[
 Container(padding:const EdgeInsets.all(18),decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF102D4C),Color(0xFF1B7890)]),borderRadius:BorderRadius.all(Radius.circular(22))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('المستوى '+level,style:const TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w900)),const SizedBox(height:6),Text(title+' • اختار المدرّس اللي ترتاح وياه',style:const TextStyle(color:Color(0xFFDCEEF7)))])),
 const SizedBox(height:20),_Heading(title:'اختار مدرّسك',sub:'اختار أسلوب الشرح المناسب إلك'),const SizedBox(height:12),
 ...names.map((t){
 final color=t[4] as Color;final active=t[5] as bool;
 return Padding(padding:const EdgeInsets.only(bottom:10),child:Card(color:cs.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),side:BorderSide(color:cs.outlineVariant)),child:ListTile(
 leading:CircleAvatar(backgroundColor:color.withOpacity(.13),child:Icon(t[3] as IconData,color:color)),
 title:Text(t[0] as String,style:TextStyle(color:cs.onSurface,fontWeight:FontWeight.w900)),
 subtitle:Text((t[2] as String)+'\n'+(t[1] as String),style:TextStyle(color:cs.onSurfaceVariant,height:1.5)),
 isThreeLine:true,trailing:Icon(active?Icons.chevron_left:Icons.lock_clock,color:active?blue:cs.onSurfaceVariant),
 onTap:active?()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>TeacherLecturesPage(level:level,teacher:t[0] as String,count:38))):null
 )));
 }),
 Text('حالياً محاضرات ضياء العبدالله هي المتاحة، وباقي مسارات المدرّسين نضيف محتواها بالتدريج.',style:TextStyle(color:cs.onSurfaceVariant,fontSize:11,height:1.6))
 ]));
 }
}
class TeacherLecturesPage extends StatelessWidget {
 final String level,teacher;final int count;
 TeacherLecturesPage({super.key,required this.level,required this.teacher,required this.count});
 @override Widget build(BuildContext context){
 final cs=Theme.of(context).colorScheme;
 final titles=['مقدمة المستوى وأهدافه','الحروف الألمانية وطريقة لفظها','الأصوات المركبة والنطق الصحيح','التحيات والتعارف','تقديم النفس والاسم','السؤال عن البلد واللغة','الأرقام من 0 إلى 20','العمر وتاريخ الميلاد','أيام الأسبوع','الأشهر والفصول','الساعة والوقت','أفراد العائلة','الحالة الاجتماعية','المهن والوظائف','الأماكن داخل المدينة','السؤال عن الاتجاهات','وسائل النقل','الطعام والشراب','في المطعم والمقهى','التسوق والأسعار','الألوان والصفات','أدوات التعريف der die das','الضمائر الشخصية','الفعل sein','الفعل haben','تصريف الأفعال المنتظمة','ترتيب الجملة الألمانية','أدوات الاستفهام','النفي nicht و kein','حروف الجر الأساسية','حالة Akkusativ','حالة Dativ تمهيدياً','الأفعال المنفصلة','كتابة رسالة قصيرة','قراءة نص بسيط','محادثة يومية','مراجعة شاملة وتمارين','اختبار نهاية المستوى'];
 return Scaffold(appBar:AppBar(title:Text('محاضرات '+teacher)),body:ListView(padding:const EdgeInsets.all(18),children:[
 Container(padding:const EdgeInsets.all(18),decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF102D4C),Color(0xFF1B7890)]),borderRadius:BorderRadius.all(Radius.circular(22))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(teacher,style:const TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w900)),const SizedBox(height:6),Text('المستوى '+level,style:const TextStyle(color:Color(0xFFDCEEF7))),const SizedBox(height:10),Text(count.toString()+' محاضرة',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800))])),
 const SizedBox(height:18),_Heading(title:'قائمة المحاضرات',sub:'38 محاضرة مرتبة بالتسلسل'),const SizedBox(height:10),
 ...List.generate(count,(i){
 return Card(color:cs.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:BorderSide(color:cs.outlineVariant)),child:ListTile(
 leading:CircleAvatar(backgroundColor:blue.withOpacity(.12),child:Text((i+1).toString(),style:const TextStyle(color:blue,fontWeight:FontWeight.w900))),
 title:Text(titles[i],style:TextStyle(color:cs.onSurface,fontWeight:FontWeight.w800)),
 trailing:const Icon(Icons.play_circle_outline,color:blue),
 onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LessonPage(title:titles[i],level:level)))
 ));
 })
 ]));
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


class SettingsPage extends StatefulWidget {
  final SharedPreferences prefs;
  const SettingsPage({super.key, required this.prefs});
  @override State<SettingsPage> createState() => _SettingsPageState();
}
class _SettingsPageState extends State<SettingsPage> {
  late bool notifications, reduceMotion, autoSpeak, sounds;
  late double fontScale;
  late String level;
  late int dailyGoal;
  @override void initState() {
    super.initState();
    notifications = widget.prefs.getBool('notifications_enabled') ?? true;
    reduceMotion = widget.prefs.getBool('reduce_motion') ?? false;
    fontScale = widget.prefs.getDouble('font_scale') ?? 1.0;
    level = widget.prefs.getString('learning_level') ?? 'A1';
    dailyGoal = widget.prefs.getInt('daily_goal') ?? 10;
    autoSpeak = widget.prefs.getBool('auto_speak') ?? true;
    sounds = widget.prefs.getBool('app_sounds') ?? true;
  }
  Future<void> _saveBool(String key, bool value) async {
    await widget.prefs.setBool(key, value);
  }
  Future<void> _pickLevel() async {
    final value = await showModalBottomSheet<String>(context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => _glassSheet(ctx, 'اختار مستواك', [
        for (final v in ['A1','A2','B1','B2','C1','C2'])
          ListTile(leading: Icon(level == v ? Icons.radio_button_checked : Icons.radio_button_off, color: mint),
            title: Text(v, style: const TextStyle(fontWeight: FontWeight.w900)),
            subtitle: Text({'A1':'مبتدئ','A2':'أساسي','B1':'متوسط','B2':'فوق المتوسط','C1':'متقدم','C2':'إتقان'}[v]!),
            onTap: () => Navigator.pop(ctx, v)),
      ]));
    if (value != null) { setState(() => level = value); await widget.prefs.setString('learning_level', value); }
  }
  Future<void> _pickGoal() async {
    final value = await showModalBottomSheet<int>(context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => _glassSheet(ctx, 'هدفك اليومي', [
        for (final v in [5,10,15,20,30,45,60])
          ListTile(leading: Icon(dailyGoal == v ? Icons.radio_button_checked : Icons.radio_button_off, color: mint),
            title: Text('$v دقيقة', style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(v <= 10 ? 'بداية خفيفة' : v <= 20 ? 'توازن يومي' : v <= 30 ? 'تقدم ثابت' : 'تحدّي قوي'),
            onTap: () => Navigator.pop(ctx, v)),
      ]));
    if (value != null) { setState(() => dailyGoal = value); await widget.prefs.setInt('daily_goal', value); }
  }
  Widget _glassSheet(BuildContext ctx, String title, List<Widget> rows) => SafeArea(
    minimum: const EdgeInsets.all(12),
    child: ClipRRect(borderRadius: BorderRadius.circular(25), child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8,18,8,14),
        decoration: BoxDecoration(color: Theme.of(ctx).colorScheme.surface.withOpacity(.94),
          borderRadius: BorderRadius.circular(25), border: Border.all(color: Theme.of(ctx).colorScheme.outlineVariant.withOpacity(.7))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 9), ...rows,
        ]),
      ),
    )),
  );
  void _glassDialog(String title, String message) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: Theme.of(ctx).colorScheme.surface.withOpacity(.96),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
      content: Text(message, style: const TextStyle(height: 1.7)),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('تمام'))],
    ));
  }
  Widget _section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(right: 5, bottom: 9),
        child: Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w900))),
      Glass(child: Column(children: children)),
    ]),
  );
  Widget _tile(IconData icon, String title, String subtitle, VoidCallback onTap, {Color? color, Widget? trailing}) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
    leading: Container(width: 42, height: 42,
      decoration: BoxDecoration(color: (color ?? mint).withOpacity(.13), borderRadius: BorderRadius.circular(14)),
      child: Icon(icon, color: color ?? mint)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
    subtitle: subtitle.isEmpty ? null : Text(subtitle, style: const TextStyle(fontSize: 11, height: 1.5)),
    trailing: trailing ?? const Icon(Icons.chevron_left_rounded, size: 20),
    onTap: onTap,
  );
  Widget _stat(String value, String label, IconData icon) => Expanded(
    child: Glass(child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: const Color(0xFFFFCE45), size: 20),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
        ]),
      ]),
    )),
  );
  Widget _badge(IconData icon) => Container(width: 40, height: 40,
    decoration: BoxDecoration(color: mint.withOpacity(.12), borderRadius: BorderRadius.circular(14),
      border: Border.all(color: mint.withOpacity(.16))),
    child: Icon(icon, color: mint, size: 21));

  @override Widget build(BuildContext context) {
    final cs = ColorScheme.fromSeed(seedColor: const Color(0xFFFFCE45), brightness: Brightness.dark);
    return Theme(
      data: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorScheme: cs, scaffoldBackgroundColor: const Color(0xFF141229)),
      child: Stack(children: [
      const Positioned.fill(child: ColoredBox(color: Color(0xFF141229))),
      Positioned(top: -60, right: -50, child: _orb(260, const Color(0xFFE0353B))),
      Positioned(top: 300, left: -90, child: _orb(240, const Color(0xFFFFCE45))),
      Positioned(bottom: -60, right: -30, child: _orb(220, const Color(0xFF6B4EE6))),
      ListView(padding: const EdgeInsets.fromLTRB(19,20,19,32), children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('خلّي تجربتك على ذوقك', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
            Text('الإعدادات', style: TextStyle(color: cs.onSurface, fontSize: 28, fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text('Settings • Personalize your learning', textDirection: TextDirection.ltr,
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 10)),
          ])),
          Container(width: 53, height: 53, decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF789889), Color(0xFFB69A72)]),
            boxShadow: [BoxShadow(color: mint.withOpacity(.22), blurRadius: 18, offset: const Offset(0,7))]),
            child: const Icon(Icons.tune_rounded, color: Colors.white, size: 27)),
        ]),
        const SizedBox(height: 18),
        ClipRRect(borderRadius: BorderRadius.circular(25), child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
                colors: [mint.withOpacity(.19), cyan.withOpacity(.10)]),
              borderRadius: BorderRadius.circular(25), border: Border.all(color: cs.outlineVariant.withOpacity(.6))),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(16),
                child: Image.asset('assets/app_icon.png', width: 58, height: 58, fit: BoxFit.cover)),
              const SizedBox(width: 13),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Deutsch & Ausbildung', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                SizedBox(height: 4),
                Text('تعلّم الألمانية، واصنع خطوتك الجاية.', style: TextStyle(fontSize: 11, height: 1.5)),
              ])),
              const Icon(Icons.verified_rounded, color: mint, size: 22),
            ]),
          ),
        )),
        const SizedBox(height: 13),
        Row(children: [
          _stat(level, 'مستواك', Icons.stairs_rounded),
          const SizedBox(width: 10),
          _stat('$dailyGoal د', 'هدفك اليومي', Icons.flag_rounded),
        ]),
        const SizedBox(height: 21),
        ClipRRect(borderRadius: BorderRadius.circular(23), child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
                colors: [Color(0xFF193B35), Color(0xFF345344), Color(0xFF77613E)]),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: const Color(0xFFD8BD83).withOpacity(.45))),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(width: 46, height: 46, decoration: BoxDecoration(
                color: Colors.white.withOpacity(.13), borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD88A), size: 26)),
              title: const Text('Deutsch Premium', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
              subtitle: const Text('مميزات حصرية وتجربة تعلّم أوسع', style: TextStyle(color: Colors.white70, fontSize: 11)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFFFD88A), size: 16),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PremiumPage(prefs: widget.prefs))),
            ),
          ),
        )),
        const SizedBox(height: 22),
        _section('تعلّم الألمانية', [
          ListTile(leading: _badge(Icons.stairs_rounded), title: const Text('المستوى', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: const Text('حدد مستواك الحالي باللغة الألمانية', style: TextStyle(fontSize: 11)),
            trailing: Text(level, style: const TextStyle(color: mint, fontWeight: FontWeight.w900)), onTap: _pickLevel),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          ListTile(leading: _badge(Icons.flag_rounded), title: const Text('الهدف اليومي', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: const Text('اختار شكد دقيقة تتعلم باليوم', style: TextStyle(fontSize: 11)),
            trailing: Text('$dailyGoal دقيقة', style: const TextStyle(color: mint, fontWeight: FontWeight.w900)), onTap: _pickGoal),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          SwitchListTile(secondary: _badge(Icons.record_voice_over_rounded), title: const Text('نطق الكلمات تلقائياً', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: const Text('تشغيل النطق عند فتح الكلمات', style: TextStyle(fontSize: 11)), value: autoSpeak,
            onChanged: (v) async { setState(() => autoSpeak = v); await _saveBool('auto_speak', v); }),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          SwitchListTile(secondary: _badge(Icons.volume_up_rounded), title: const Text('الأصوات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: const Text('أصوات التفاعل داخل التطبيق', style: TextStyle(fontSize: 11)), value: sounds,
            onChanged: (v) async { setState(() => sounds = v); await _saveBool('app_sounds', v); }),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          SwitchListTile(secondary: _badge(Icons.notifications_active_outlined), title: const Text('تذكير يومي', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: const Text('تفضيل استقبال تذكير للدراسة', style: TextStyle(fontSize: 11)), value: notifications,
            onChanged: (v) async { setState(() => notifications = v); await _saveBool('notifications_enabled', v); }),
        ]),
        _section('المظهر والتخصيص', [
          SwitchListTile(secondary: _badge(Icons.dark_mode_rounded), title: const Text('الوضع الليلي', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: const Text('بدّل بين المظهر الفاتح والداكن', style: TextStyle(fontSize: 11)),
            value: darkMode.value, onChanged: (v) async { darkMode.value = v; await widget.prefs.setBool('dark_mode', v); if (mounted) setState(() {}); }),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          ListTile(leading: _badge(Icons.format_size_rounded), title: const Text('حجم الخط', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: Slider(value: fontScale, min: .85, max: 1.2, divisions: 7, label: (fontScale * 100).round().toString() + '%',
              onChanged: (v) async { setState(() => fontScale = v); await widget.prefs.setDouble('font_scale', v); })),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          SwitchListTile(secondary: _badge(Icons.motion_photos_off_rounded), title: const Text('تقليل الحركة', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: const Text('خيار لتقليل المؤثرات المتحركة', style: TextStyle(fontSize: 11)), value: reduceMotion,
            onChanged: (v) async { setState(() => reduceMotion = v); await _saveBool('reduce_motion', v); }),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          _tile(Icons.apps_rounded, 'أيقونة التطبيق', 'تغيير الأيقونة يحتاج إعداد أيقونات أندرويد البديلة؛ نعرض الخيارات حالياً بدون تغيير أيقونة النظام.', () =>
            _glassDialog('أيقونات التطبيق', 'الخطة تتضمن 6 تصاميم: أيقونتين مجاناً و4 أيقونات Premium. تفعيل التبديل الفعلي يحتاج ربط كل تصميم بأيقونة Android بديلة.')),
        ]),
        _section('التطبيق', [
          _tile(Icons.share_rounded, 'شارك التطبيق', 'شارك Deutsch & Ausbildung ويا أصدقائك', () =>
            _glassDialog('مشاركة التطبيق', 'تگدر تشارك رابط التطبيق من صفحة المتجر بعد نشره.')),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          _tile(Icons.star_rate_rounded, 'قيّمنا', 'رأيك يساعدنا نطوّر التطبيق', () => _glassDialog('قيّمنا', 'شكراً لدعمك! رابط التقييم نضيفه بعد نشر التطبيق بالمتجر.')),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          _tile(Icons.mail_outline_rounded, 'تواصل ويانا', 'للاقتراحات والملاحظات', () => _glassDialog('تواصل ويانا', 'قناة التواصل الرسمية نضيفها قبل الإطلاق العام.')),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          _tile(Icons.info_outline_rounded, 'حول التطبيق', 'Deutsch & Ausbildung • الإصدار 1.0.2', () =>
            _glassDialog('حول التطبيق', 'Deutsch & Ausbildung يساعدك تتعلم اللغة الألمانية وتتعرف على مجالات التدريب المهني Ausbildung.')),
          Divider(height: 1, color: cs.outlineVariant.withOpacity(.5)),
          _tile(Icons.privacy_tip_outlined, 'الخصوصية', 'معلومات عامة عن بيانات حسابك', () =>
            _glassDialog('الخصوصية', 'يُستخدم حساب Google لتسجيل الدخول وحفظ هوية الحساب. لا تشارك كلمة المرور أو رموز التحقق مع أي شخص.')),
        ]),
        _section('الحساب', [
          _tile(Icons.logout_rounded, 'تسجيل الخروج', 'الخروج من حساب Google على هذا التطبيق', () async {
            final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
              title: const Text('تسجيل الخروج؟'), content: const Text('راح ترجع لصفحة تسجيل الدخول.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('خروج')),
              ],
            ));
            if (ok == true && mounted) {
              await GoogleSignIn().signOut();
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => LoginPage(prefs: widget.prefs)), (_) => false);
            }
          }, color: const Color(0xFFC87979)),
        ]),
        Center(child: Padding(padding: const EdgeInsets.only(top: 3),
          child: Text('صُمّم حتى تكون رحلتك بالتعلّم أسهل ✨', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)))),
      ]),
    ]));
  }
  Widget _orb(double size, Color color) => Container(width: size, height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}


class PremiumPage extends StatefulWidget {
  final SharedPreferences prefs;
  const PremiumPage({super.key, required this.prefs});
  @override State<PremiumPage> createState() => _PremiumPageState();
}
class _PremiumPageState extends State<PremiumPage> with SingleTickerProviderStateMixin {
  final _code = TextEditingController();
  late final AnimationController _glow = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  bool _busy = false;
  static const _testCode = 'DEUTSCH-7D-TEST';
  int get _expiry => widget.prefs.getInt('premium_test_expiry') ?? 0;
  bool get _active => DateTime.now().millisecondsSinceEpoch < _expiry;
  int get _daysLeft => _active ? ((_expiry - DateTime.now().millisecondsSinceEpoch) / Duration.millisecondsPerDay).ceil() : 0;
  String _date(int value) {
    final d = DateTime.fromMillisecondsSinceEpoch(value);
    return d.day.toString().padLeft(2, '0') + '/' + d.month.toString().padLeft(2, '0') + '/' + d.year.toString();
  }
  void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    behavior: SnackBarBehavior.floating, content: Text(value)));
  Future<void> _activate() async {
    if (_busy || _active) return;
    if (_code.text.trim().isEmpty) { _message('اكتب كود التفعيل أولاً.'); return; }
    setState(() => _busy = true);
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    if (_code.text.trim().toUpperCase() != _testCode) {
      setState(() => _busy = false);
      _message('الكود مو صحيح. تأكد من كتابته وحاول مرة ثانية.');
      return;
    }
    final until = DateTime.now().add(const Duration(days: 7)).millisecondsSinceEpoch;
    await widget.prefs.setInt('premium_test_expiry', until);
    if (!mounted) return;
    setState(() => _busy = false);
    await showDialog<void>(context: context, barrierDismissible: false, builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Theme.of(ctx).colorScheme.surface, borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFFD7B66F).withOpacity(.5))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 78, height: 78, decoration: const BoxDecoration(shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFFB89A5C), Color(0xFFE7D09A)])),
            child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFF25352F), size: 42)),
          const SizedBox(height: 17),
          const Text('أهلاً بيك بعالم Premium', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text('تم تفعيل تجربة الأسبوع بنجاح. هسه تگدر تستكشف تجربة المميز.',
            textAlign: TextAlign.center, style: TextStyle(height: 1.7, fontSize: 13)),
          const SizedBox(height: 15),
          Text('تنتهي التجربة بتاريخ ' + _date(until),
            style: const TextStyle(color: Color(0xFFB89A5C), fontWeight: FontWeight.w900)),
          const SizedBox(height: 18),
          SizedBox(width: double.infinity, height: 49, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB89A5C), foregroundColor: const Color(0xFF1D2C26)),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ابدأ التجربة', style: TextStyle(fontWeight: FontWeight.w900)))),
        ])),
    ));
  }
  @override void dispose() { _code.dispose(); _glow.dispose(); super.dispose(); }
  Widget _feature(IconData icon, String title, String detail) {
    final cs = Theme.of(context).colorScheme;
    return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withOpacity(.6))),
      child: Row(children: [
        Container(width: 43, height: 43, decoration: BoxDecoration(color: const Color(0xFFB89A5C).withOpacity(.13),
          borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: const Color(0xFFB89A5C))),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
          const SizedBox(height: 4),
          Text(detail, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11, height: 1.5)),
        ])),
        Text('قريباً', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 9, fontWeight: FontWeight.w800)),
      ]));
  }
  @override Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(appBar: AppBar(title: const Text('Deutsch Premium', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 12, 18, 30), children: [
        AnimatedBuilder(animation: _glow, builder: (context, child) => Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
              colors: [Color(0xFF152E27), Color(0xFF314A3B), Color(0xFF76603C)]),
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: const Color(0xFFE7D09A).withOpacity(.25 + _glow.value * .35)),
            boxShadow: [BoxShadow(color: const Color(0xFFB89A5C).withOpacity(.08 + _glow.value * .09), blurRadius: 27, offset: const Offset(0, 11))]),
          child: child),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 52, height: 52, decoration: BoxDecoration(color: Colors.white.withOpacity(.12), borderRadius: BorderRadius.circular(17)),
                child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD88A), size: 30)),
              const Spacer(),
              const Text('EXCLUSIVE ACCESS', style: TextStyle(color: Color(0xFFFFD88A), fontSize: 8, letterSpacing: 1.1, fontWeight: FontWeight.w900)),
            ]),
            const SizedBox(height: 18),
            const Text('تجربة تعلّم بمستوى ثاني ✨', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text('مساحة المميزات الحصرية لتجربة Deutsch & Ausbildung.',
              style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.7)),
            const SizedBox(height: 17),
            Row(children: [
              Icon(_active ? Icons.verified_rounded : Icons.lock_outline_rounded, color: const Color(0xFFFFD88A), size: 19),
              const SizedBox(width: 8),
              Expanded(child: Text(_active ? 'اشتراكك التجريبي فعّال' : 'عضوية Premium بانتظار التفعيل',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12))),
              if (_active) Text(_daysLeft.toString() + ' يوم', style: const TextStyle(color: Color(0xFFFFD88A), fontWeight: FontWeight.w900)),
            ]),
          ])),
        const SizedBox(height: 22),
        Text('مميزات العضوية', style: TextStyle(color: cs.onSurface, fontSize: 19, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        _feature(Icons.apps_rounded, 'أربع أيقونات حصرية', 'اختار شكل أيقونة التطبيق من 4 تصاميم Premium إضافية.'),
        _feature(Icons.palette_outlined, 'ثيمات وألوان خاصة', 'ألوان وخلفيات زجاجية إضافية لتخصيص شكل التطبيق.'),
        _feature(Icons.quiz_outlined, 'تدريبات واختبارات موسّعة', 'اختبارات مفردات وقواعد ومراجعة تثبّت الألماني.'),
        _feature(Icons.insights_rounded, 'متابعة تقدّمك', 'إحصائيات للدروس والإنجازات وسلسلة أيام التعلّم.'),
        Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(16)),
          child: Text('تنبيه: هاي المميزات ضمن خطة Premium المقترحة، ونفعّل كل ميزة داخل التطبيق بعد إكمال برمجتها. كود الأسبوع الحالي للاختبار المحلي فقط.',
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11, height: 1.6))),
        const SizedBox(height: 21),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: cs.surface,
          borderRadius: BorderRadius.circular(22), border: Border.all(color: cs.outlineVariant.withOpacity(.7))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('عندك كود تفعيل؟', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text('اكتب الكود هنا حتى نتحقق من صلاحية التجربة.', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11)),
            const SizedBox(height: 13),
            TextField(controller: _code, enabled: !_busy && !_active, textCapitalization: TextCapitalization.characters,
              autocorrect: false, decoration: InputDecoration(hintText: 'DEUTSCH-XXXX-XXXX',
                prefixIcon: const Icon(Icons.key_rounded), filled: true, fillColor: cs.surfaceContainerLow,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, height: 52, child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB89A5C), foregroundColor: const Color(0xFF1D2C26),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: _busy || _active ? null : _activate,
              child: AnimatedSwitcher(duration: const Duration(milliseconds: 220), child: _busy
                ? const Row(key: ValueKey('checking'), mainAxisAlignment: MainAxisAlignment.center, children: [
                    SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1D2C26))),
                    SizedBox(width: 9), Text('دا نتحقق من الكود...', style: TextStyle(fontWeight: FontWeight.w900))])
                : Row(key: const ValueKey('ready'), mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(_active ? Icons.check_circle_rounded : Icons.lock_open_rounded), const SizedBox(width: 8),
                    Text(_active ? 'التجربة مفعّلة' : 'تحقق وفعّل Premium', style: const TextStyle(fontWeight: FontWeight.w900))])))),
            if (_active) ...[
              const SizedBox(height: 12),
              Text('عضويتك فعّالة • تنتهي بتاريخ ' + _date(_expiry) + ' • متبقي ' + _daysLeft.toString() + ' يوم',
                style: TextStyle(color: cs.onSurface, fontSize: 11, fontWeight: FontWeight.w800)),
            ],
          ])),
        const SizedBox(height: 13),
        Center(child: Text('نسخة تجريبية للاختبار • ليست عملية شراء فعلية',
          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 10))),
      ]));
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
