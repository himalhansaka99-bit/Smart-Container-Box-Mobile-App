// Firebase options for smart-container-box-d01f4
// Generated from Firebase Console values

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Android - needs Android app registered in Firebase Console
  // Package name: com.smartcontainer.smartContainerApp
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDef8K4wDlgpFykiz4UDSBiGJgjccUNfzg',
    appId: '1:853787511067:android:0000000000000000', // ← Android app register කළාම update කරන්න
    messagingSenderId: '853787511067',
    projectId: 'smart-container-box-d01f4',
    databaseURL: 'https://smart-container-box-d01f4-default-rtdb.firebaseio.com',
    storageBucket: 'smart-container-box-d01f4.firebasestorage.app',
  );

  // Web app - values from Firebase Console
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDef8K4wDlgpFykiz4UDSBiGJgjccUNfzg',
    appId: '1:853787511067:web:81f97695ea6d83e3376bbe',
    messagingSenderId: '853787511067',
    projectId: 'smart-container-box-d01f4',
    databaseURL: 'https://smart-container-box-d01f4-default-rtdb.firebaseio.com',
    storageBucket: 'smart-container-box-d01f4.firebasestorage.app',
    authDomain: 'smart-container-box-d01f4.firebaseapp.com',
    measurementId: 'G-G2SR4F2DET',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDef8K4wDlgpFykiz4UDSBiGJgjccUNfzg',
    appId: '1:853787511067:ios:0000000000000000', // ← iOS app register කළාම update
    messagingSenderId: '853787511067',
    projectId: 'smart-container-box-d01f4',
    databaseURL: 'https://smart-container-box-d01f4-default-rtdb.firebaseio.com',
    storageBucket: 'smart-container-box-d01f4.firebasestorage.app',
    iosBundleId: 'com.smartcontainer.smartContainerApp',
  );
}
