// File generated for NutriTrack AI fresh start
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android: return android;
      case TargetPlatform.iOS: return ios;
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  // Web and iOS are placeholders based on your Project ID. 
  // Focus on the 'android' block below as that matches your JSON.

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDO670mSVEZ_QjYeUf5F9HHN4OQRkUGFq8',
    appId: '1:157917348004:web:your_web_id',
    messagingSenderId: '157917348004',
    projectId: 'myfitness-af68e',
    authDomain: 'myfitness-af68e.firebaseapp.com',
    storageBucket: 'myfitness-af68e.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDO670mSVEZ_QjYeUf5F9HHN4OQRkUGFq8',
    appId: '1:157917348004:android:9d366db5a6fe9b5f64e631',
    messagingSenderId: '157917348004',
    projectId: 'myfitness-af68e',
    storageBucket: 'myfitness-af68e.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDO670mSVEZ_QjYeUf5F9HHN4OQRkUGFq8',
    appId: '1:157917348004:ios:your_ios_id',
    messagingSenderId: '157917348004',
    projectId: 'myfitness-af68e',
    storageBucket: 'myfitness-af68e.firebasestorage.app',
    iosBundleId: 'com.android.application',
  );
}