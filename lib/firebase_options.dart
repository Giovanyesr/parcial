import 'package:firebase_core/firebase_core.dart' as firebase_core;

class DefaultFirebaseOptions {
  static firebase_core.FirebaseOptions get currentPlatform {
    return firebase_core.FirebaseOptions(
      apiKey: "AIzaSyC7hIWjzz9hQHCZOZS-4w_Iytdet_bxYJc",
      appId: "1:62799600243:web:db96234a99340333766806",
      messagingSenderId: "62799600243",
      projectId: "ecofresh-cee63",
      storageBucket: "ecofresh-cee63.firebasestorage.app",
    );
  }
}
