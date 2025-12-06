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
        return ios;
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

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyClJFsZb7jUrQ_RerY0I-Jm_R8KdKehHEQ',
    appId: '1:1087572973884:android:3bd503765ca86d4bfba639',
    messagingSenderId: '1087572973884',
    projectId: 'augmented-interior-design-app',
    storageBucket: 'augmented-interior-design-app.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyClJFsZb7jUrQ_RerY0I-Jm_R8KdKehHEQ',
    appId: '1:1087572973884:web:3bd503765ca86d4bfba639', // Placeholder (using Android ID pattern but keeping structure)
    messagingSenderId: '1087572973884',
    projectId: 'augmented-interior-design-app',
    storageBucket: 'augmented-interior-design-app.firebasestorage.app',
  );

  // TODO: Add iOS configuration after creating iOS app in Firebase Console
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: '1087572973884',
    projectId: 'augmented-interior-design-app',
    storageBucket: 'augmented-interior-design-app.firebasestorage.app',
    iosBundleId: 'com.spacescape.spacescape',
  );
}
