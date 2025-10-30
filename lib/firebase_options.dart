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
    apiKey: 'AIzaSyB9o_9PEYkgHQAFXLXpFgZ6nzYfFXXlOhs',
    appId: '1:254522526633:web:bf66d681a60dbf028c52b8',
    messagingSenderId: '254522526633',
    projectId: 'turnos-fd8a8',
    authDomain: 'turnos-fd8a8.firebaseapp.com',
    databaseURL: 'https://turnos-fd8a8-default-rtdb.firebaseio.com',
    storageBucket: 'turnos-fd8a8.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB9o_9PEYkgHQAFXLXpFgZ6nzYfFXXlOhs',
    appId: '1:254522526633:android:bf66d681a60dbf028c52b8',
    messagingSenderId: '254522526633',
    projectId: 'turnos-fd8a8',
    authDomain: 'turnos-fd8a8.firebaseapp.com',
    databaseURL: 'https://turnos-fd8a8-default-rtdb.firebaseio.com',
    storageBucket: 'turnos-fd8a8.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB9o_9PEYkgHQAFXLXpFgZ6nzYfFXXlOhs',
    appId: '1:254522526633:ios:bf66d681a60dbf028c52b8',
    messagingSenderId: '254522526633',
    projectId: 'turnos-fd8a8',
    authDomain: 'turnos-fd8a8.firebaseapp.com',
    databaseURL: 'https://turnos-fd8a8-default-rtdb.firebaseio.com',
    storageBucket: 'turnos-fd8a8.firebasestorage.app',
    iosBundleId: 'turnos.guardias',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyB9o_9PEYkgHQAFXLXpFgZ6nzYfFXXlOhs',
    appId: '1:254522526633:ios:bf66d681a60dbf028c52b8',
    messagingSenderId: '254522526633',
    projectId: 'turnos-fd8a8',
    authDomain: 'turnos-fd8a8.firebaseapp.com',
    databaseURL: 'https://turnos-fd8a8-default-rtdb.firebaseio.com',
    storageBucket: 'turnos-fd8a8.firebasestorage.app',
    iosBundleId: 'turnos.guardias',
  );
}