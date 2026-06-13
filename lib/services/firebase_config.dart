import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  // Nyalakan true jika ingin mengaktifkan Firebase
  static const bool useFirebase = true;

  // Masukkan informasi Firebase Console Anda di bawah ini:
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: "AIzaSyAvcGF1sFqUZwmEJvlMMRxtWBVi29wmQRE",
    appId: "1:1009001251553:web:de2d82c4614097087a2da0",
    messagingSenderId: "1009001251553",
    projectId: "cashclass-6ed13",
    storageBucket: "cashclass-6ed13.firebasestorage.app",
  );

  // Fungsi utilitas untuk memeriksa apakah konfigurasi sudah diisi oleh pengguna
  static bool get isConfigured {
    return useFirebase &&
        currentPlatform.apiKey != "MASUKKAN_API_KEY_ANDA_DISINI" &&
        currentPlatform.appId != "MASUKKAN_APP_ID_ANDA_DISINI" &&
        currentPlatform.projectId != "MASUKKAN_PROJECT_ID_ANDA_DISINI";
  }
}
