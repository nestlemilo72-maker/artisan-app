import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: "AIzaSyEXAMPLE123", // paste from firebaseConfig.apiKey
      appId: "1:1234567890:web:abcdef123456", // paste from firebaseConfig.appId
      messagingSenderId:
          "1234567890", // paste from firebaseConfig.messagingSenderId
      projectId: "artisan-app", // paste from firebaseConfig.projectId
      authDomain:
          "artisan-app.firebaseapp.com", // paste from firebaseConfig.authDomain
      storageBucket:
          "artisan-app.appspot.com", // paste from firebaseConfig.storageBucket
    );
  }
}
