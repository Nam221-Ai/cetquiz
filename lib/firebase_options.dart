// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA4_y-vRJ2juetk9bpiILM-JLKyNB1Dj6o',
    appId: '1:234418814413:android:c77843f7ba0f2f13c79884',
    messagingSenderId: '234418814413',
    projectId: 'cet177quiz',
    databaseURL: 'https://cet177quiz-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA4_y-vRJ2juetk9bpiILM-JLKyNB1Dj6o',
    appId: '1:234418814413:ios:c77843f7ba0f2f13c79884',
    messagingSenderId: '234418814413',
    projectId: 'cet177quiz',
    databaseURL: 'https://cet177quiz-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA4_y-vRJ2juetk9bpiILM-JLKyNB1Dj6o',
    appId: '1:234418814413:web:c77843f7ba0f2f13c79884',
    messagingSenderId: '234418814413',
    projectId: 'cet177quiz',
    databaseURL: 'https://cet177quiz-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  static const FirebaseOptions currentPlatform = android;
}