import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('غربة مهيأ حالياً لنظام Android فقط.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDun8E3GQrhVNFVXISvZ3vJxHqdNoQgrgY',
    appId: '1:1094083482631:android:ea815d8b0497aadb9106a2',
    messagingSenderId: '1094083482631',
    projectId: 'learnigerman',
    storageBucket: 'learnigerman.firebasestorage.app',
  );
}
