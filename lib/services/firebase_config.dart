import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  // Nyalakan true jika ingin mengaktifkan Firebase
  static const bool useFirebase = true;

  // Masukkan informasi Firebase Console Anda di bawah ini:
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: "MASUKKAN_API_KEY_ANDA_DISINI",
    appId: "MASUKKAN_APP_ID_ANDA_DISINI",
    messagingSenderId: "MASUKKAN_SENDER_ID_ANDA_DISINI",
    projectId: "MASUKKAN_PROJECT_ID_ANDA_DISINI",
    storageBucket: "MASUKKAN_STORAGE_BUCKET_ANDA_DISINI",
  );

  // Fungsi utilitas untuk memeriksa apakah konfigurasi sudah diisi oleh pengguna
  static bool get isConfigured {
    return useFirebase &&
        currentPlatform.apiKey != "MASUKKAN_API_KEY_ANDA_DISINI" &&
        currentPlatform.appId != "MASUKKAN_APP_ID_ANDA_DISINI" &&
        currentPlatform.projectId != "MASUKKAN_PROJECT_ID_ANDA_DISINI";
  }
}
