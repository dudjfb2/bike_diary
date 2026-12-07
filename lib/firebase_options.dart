// File generated for FlutterFire configuration.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Configured for Firebase project: bike-diary-app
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
          'you can reconfigure this by running the FlutterFire CLI.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBiAI0Ju668C47V_Ny0Xh18Li9qF5EHTeg',
    appId: '1:476009717808:web:d0e8ebeed2733f0cab4df5',
    messagingSenderId: '476009717808',
    projectId: 'bike-diary-app',
    authDomain: 'bike-diary-app.firebaseapp.com',
    storageBucket: 'bike-diary-app.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBiAI0Ju668C47V_Ny0Xh18Li9qF5EHTeg',
    appId: '1:476009717808:android:d0e8ebeed2733f0cab4df5',
    messagingSenderId: '476009717808',
    projectId: 'bike-diary-app',
    storageBucket: 'bike-diary-app.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBiAI0Ju668C47V_Ny0Xh18Li9qF5EHTeg',
    appId: '1:476009717808:ios:d0e8ebeed2733f0cab4df5',
    messagingSenderId: '476009717808',
    projectId: 'bike-diary-app',
    storageBucket: 'bike-diary-app.firebasestorage.app',
    iosBundleId: 'com.lpnu.bikedairy',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBiAI0Ju668C47V_Ny0Xh18Li9qF5EHTeg',
    appId: '1:476009717808:ios:d0e8ebeed2733f0cab4df5',
    messagingSenderId: '476009717808',
    projectId: 'bike-diary-app',
    storageBucket: 'bike-diary-app.firebasestorage.app',
    iosBundleId: 'com.lpnu.bikedairy',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBiAI0Ju668C47V_Ny0Xh18Li9qF5EHTeg',
    appId: '1:476009717808:web:d0e8ebeed2733f0cab4df5',
    messagingSenderId: '476009717808',
    projectId: 'bike-diary-app',
    authDomain: 'bike-diary-app.firebaseapp.com',
    storageBucket: 'bike-diary-app.firebasestorage.app',
  );
}
