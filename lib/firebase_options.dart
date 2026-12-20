// Firebase settings for the "travel-guide-arkam" project.
// (Same file that "flutterfire configure" makes.)
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Travel Guide is set up for Android only.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBY0fzyYnZDjAiFhelRH8Z1W1XLqJnc92k',
    appId: '1:565370125953:android:b82978bb36cd229f87d780',
    messagingSenderId: '565370125953',
    projectId: 'travel-guide-arkam',
    storageBucket: 'travel-guide-arkam.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBY0fzyYnZDjAiFhelRH8Z1W1XLqJnc92k',
    appId: '1:565370125953:web:968ed14d4bb478c487d780',
    messagingSenderId: '565370125953',
    projectId: 'travel-guide-arkam',
    authDomain: 'travel-guide-arkam.firebaseapp.com',
    storageBucket: 'travel-guide-arkam.firebasestorage.app',
  );
}
