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
      case TargetPlatform.macOS:
        return macos;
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
    apiKey: 'AIzaSyCueof91LZIn-QTvvsuNDB8gTOStOY9qlc',
    appId: '1:518192693106:web:d38604728367fe1d69a7eb',
    messagingSenderId: '518192693106',
    projectId: 'testtt-431bd',
    authDomain: 'testtt-431bd.firebaseapp.com',
    storageBucket: 'testtt-431bd.firebasestorage.app',
    measurementId: 'G-PSL5HK3YQC',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAn7EHix-PEzcAK8tR7FkgZn1CBa0wLKiA',
    appId: '1:518192693106:android:7edf43efc01fd30b69a7eb',
    messagingSenderId: '518192693106',
    projectId: 'testtt-431bd',
    storageBucket: 'testtt-431bd.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC5iUZnLih1jVwUnvMhU5Fj01r4qhrvRY4',
    appId: '1:518192693106:ios:316619b1247bb6b269a7eb',
    messagingSenderId: '518192693106',
    projectId: 'testtt-431bd',
    storageBucket: 'testtt-431bd.firebasestorage.app',
    iosBundleId: 'com.example.testtt',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC5iUZnLih1jVwUnvMhU5Fj01r4qhrvRY4',
    appId: '1:518192693106:ios:316619b1247bb6b269a7eb',
    messagingSenderId: '518192693106',
    projectId: 'testtt-431bd',
    storageBucket: 'testtt-431bd.firebasestorage.app',
    iosBundleId: 'com.example.testtt',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCueof91LZIn-QTvvsuNDB8gTOStOY9qlc',
    appId: '1:518192693106:web:ccca46fa4fcec91369a7eb',
    messagingSenderId: '518192693106',
    projectId: 'testtt-431bd',
    authDomain: 'testtt-431bd.firebaseapp.com',
    storageBucket: 'testtt-431bd.firebasestorage.app',
    measurementId: 'G-T8CH4FQVW8',
  );
}
