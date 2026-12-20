import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Welcome extends StatefulWidget {
 const Welcome({super.key});
 @override State<Welcome> createState()=>_WelcomeState();
}
class _WelcomeState extends State<Welcome> with TickerProviderStateMixin {
 late final AnimationController glow=AnimationController(vsync:this,duration:const Duration(seconds:4))..repeat(reverse:true);
 bool loading=false;
 @override void dispose(){glow.dispose();super.dispose();}
 Future<void> signInGoogle() async {
  if(loading)return; setState(()=>loading=true);
  try{
   final g=await GoogleSignIn().signIn(); if(g==null)return;
   final a=await g.authentication;
   final res=await FirebaseAuth.instance.signInWithCredential(GoogleAuthProvider.credential(accessToken:a.accessToken,idToken:a.idToken));
   final u=res.user;
   if(u!=null){final ref=FirebaseFirestore.instance.collection('users').doc(u.uid);final snap=await ref.get();
    if(!snap.exists){await ref.set({'name':u.displayName??'','username':'','photo':u.photoURL??'','bio':'','country':'','phone':u.phoneNumber??''});}
    else{await ref.set({'name':u.displayName??'','photo':u.photoURL??''},SetOptions(merge:true));}
   }
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('تعذر تسجيل الدخول: $e')));}
  finally{if(mounted)setState(()=>loading=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(
  backgroundColor:const Color(0xFF070D22),
  body:Stack(children:[
   const Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:RadialGradient(center:Alignment(-.7,-.8),radius:1.35,colors:[Color(0xFF244B88),Color(0xFF101B43),Color(0xFF070D22)])))),
   AnimatedBuilder(animation:glow,builder:(_,__)=>Stack(children:[
    Positioned(top:90,right:-100,child:_orb(300,Color(0xFF3DCBFF).withOpacity(.10+.10*glow.value))),
    Positioned(bottom:20,left:-120,child:_orb(340,Color(0xFF626BFF).withOpacity(.10+.12*glow.value))),
   ])),
   SafeArea(child:LayoutBuilder(builder:(context,box)=>SingleChildScrollView(
    padding:const EdgeInsets.fromLTRB(24,28,24,24),
    child:ConstrainedBox(constraints:BoxConstraints(minHeight:box.maxHeight-52),child:Column(
     mainAxisAlignment:MainAxisAlignment.center,children:[
      Row(mainAxisAlignment:MainAxisAlignment.center,children:[
       Container(width:42,height:42,decoration:BoxDecoration(shape:BoxShape.circle,color:const Color(0xFF65D8FF).withOpacity(.14),border:Border.all(color:const Color(0xFF8DE4FF).withOpacity(.5))),child:const Icon(Icons.forum_rounded,color:Color(0xFF8DE4FF))),
       const SizedBox(width:12),const Text('دردشة',style:TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w900,letterSpacing:1.2)),
      ]),
      const SizedBox(height:42),
      AnimatedBuilder(animation:glow,builder:(_,__)=>Container(
       width:154,height:154,decoration:BoxDecoration(shape:BoxShape.circle,gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF54D8FF),Color(0xFF3858C8),Color(0xFF172C68)]),
        boxShadow:[BoxShadow(color:const Color(0xFF39BFFF).withOpacity(.18+.20*glow.value),blurRadius:45,spreadRadius:4)]),
       child:const Icon(Icons.forum_rounded,color:Colors.white,size:76))),
      const SizedBox(height:30),
      const Text('مساحتك للتواصل',style:TextStyle(color:Colors.white,fontSize:31,fontWeight:FontWeight.w900)),
      const SizedBox(height:10),
      const Text('محادثاتك وأصدقاؤك ومجموعاتك، كلها بمكان واحد',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFFB5D4F5),fontSize:14,height:1.6)),
      const SizedBox(height:38),
      ClipRRect(borderRadius:BorderRadius.circular(30),child:BackdropFilter(filter:ImageFilter.blur(sigmaX:26, sigmaY:26),child:Container(
       width:double.infinity,padding:const EdgeInsets.fromLTRB(20,25,20,20),
       decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Colors.white.withOpacity(.16),Colors.white.withOpacity(.055)]),borderRadius:BorderRadius.circular(30),border:Border.all(color:Colors.white.withOpacity(.24),width:1.2),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.20),blurRadius:28,offset:const Offset(0,14))]),
       child:Column(children:[
        const Text('أهلاً بك من جديد',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold)),
        const SizedBox(height:8),const Text('سجّل دخولك وابدأ محادثتك الأولى',style:TextStyle(color:Color(0xFFB8D4F0),fontSize:13)),
        const SizedBox(height:25),
        SizedBox(height:60,width:double.infinity,child:ElevatedButton(
         onPressed:loading?null:signInGoogle,
         style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF8BE0FF),foregroundColor:const Color(0xFF0B1B3E),elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),side:const BorderSide(color:Colors.white,width:1)),
         child:loading?const SizedBox(width:23,height:23,child:CircularProgressIndicator(strokeWidth:2)):const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.account_circle_rounded,size:23),SizedBox(width:11),Text('المتابعة باستخدام Google',style:TextStyle(fontWeight:FontWeight.w900,fontSize:16))]),
        )),
       ]),
      ))),
      const SizedBox(height:22),
      Row(mainAxisAlignment:MainAxisAlignment.center,children:[
       _chip(Icons.lock_outline,'دخول آمن'),const SizedBox(width:8),_chip(Icons.groups_2_outlined,'مجموعات'),const SizedBox(width:8),_chip(Icons.bolt_rounded,'سريع'),
      ]),
     ],
    )),
   ))),
  ]),
 );
 Widget _orb(double size,Color color)=>Container(width:size,height:size,decoration:BoxDecoration(shape:BoxShape.circle,gradient:RadialGradient(colors:[color,Colors.transparent])));
 Widget _chip(IconData icon,String label)=>ClipRRect(borderRadius:BorderRadius.circular(30),child:BackdropFilter(filter:ImageFilter.blur(sigmaX:12, sigmaY:12),child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),decoration:BoxDecoration(color:Colors.white.withOpacity(.07),border:Border.all(color:Colors.white.withOpacity(.12)),borderRadius:BorderRadius.circular(30)),child:Row(children:[Icon(icon,color:const Color(0xFF8ADFFF),size:14),const SizedBox(width:5),Text(label,style:const TextStyle(color:Color(0xFFC3D9F5),fontSize:11))]))));
}
