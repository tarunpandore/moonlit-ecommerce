import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are only configured for Android (moonlit-16dc0).',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBDL_02RzlH8KPhgRMVpVBVQI4nOpmSrUE',
    appId: '1:663670352573:android:9d173621176d8826c065d4',
    messagingSenderId: '663670352573',
    projectId: 'moonlit-16dc0',
    storageBucket: 'moonlit-16dc0.firebasestorage.app',
  );
}
