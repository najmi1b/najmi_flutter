import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyC-2Z8z5HdcySPSY-eMkozoNCkDvQ6tFGk',
    appId: '1:3552326205:web:42e8fef48225da63ae7054',
    messagingSenderId: '3552326205',
    projectId: 'assessment3-1cb6b',
    authDomain: 'assessment3-1cb6b.firebaseapp.com',
    databaseURL: 'https://assessment3-1cb6b-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'assessment3-1cb6b.firebasestorage.app',
    measurementId: 'G-WQYRRFS2J1',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAzTzEd8gFCn9orLk1e6QoAKLw874BRxD4',
    appId: '1:3552326205:android:8e09acde0eb51ed4ae7054',
    messagingSenderId: '3552326205',
    projectId: 'assessment3-1cb6b',
    databaseURL: 'https://assessment3-1cb6b-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'assessment3-1cb6b.firebasestorage.app',
  );
}
