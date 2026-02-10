import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDVqBcHWbnYr_JCywzXNqZorWczPkhKV30',
    appId: '1:576242586785:web:8768227d567fc7784a8ce0',
    messagingSenderId: '576242586785',
    projectId: 'amcp-2e5b8',
    authDomain: 'amcp-2e5b8.firebaseapp.com',
    storageBucket: 'amcp-2e5b8.firebasestorage.app',
    measurementId: 'G-0V0K59RQNM',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAe-YYK9duSmX9ULmUUhASYr4Q7T-0D-jo',
    appId: '1:576242586785:android:4887f29ba3b137ac4a8ce0',
    messagingSenderId: '576242586785',
    projectId: 'amcp-2e5b8',
    storageBucket: 'amcp-2e5b8.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDVqBcHWbnYr_JCywzXNqZorWczPkhKV30',
    appId: '1:576242586785:web:5cbd210742501e104a8ce0',
    messagingSenderId: '576242586785',
    projectId: 'amcp-2e5b8',
    authDomain: 'amcp-2e5b8.firebaseapp.com',
    storageBucket: 'amcp-2e5b8.firebasestorage.app',
    measurementId: 'G-PNL07M1P3C',
  );
}
