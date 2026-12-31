// Default: Android emulator (10.0.2.2 = localhost laptop).
// Override tanpa ubah kode, contoh:
//   flutter run -d chrome --dart-define=API_BASE=http://localhost:8000
// HP asli / APK final: pakai URL server lewat --dart-define yang sama.
const String apiBase = String.fromEnvironment(
  'API_BASE',
  defaultValue: 'http://10.0.2.2:8000',
);
