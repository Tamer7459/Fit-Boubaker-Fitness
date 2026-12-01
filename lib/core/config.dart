/// Runtime configuration.
///
/// Firebase Auth is the identity provider (email/password + Google).
/// Supabase is the data backend (Postgres/RLS/storage/functions) and receives
/// the Firebase ID token via `accessToken` (Supabase Third-Party Auth).
///
/// Supply your own keys with:
///   flutter run \
///     --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///     --dart-define=SUPABASE_KEY=eyJ... \
///     --dart-define=FIREBASE_API_KEY=AIza... \
///     --dart-define=FIREBASE_APP_ID=1:...:android:... \
///     --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
///     --dart-define=FIREBASE_PROJECT_ID=...
class AppConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://YOUR_PROJECT.supabase.co',
  );
  static const String supabaseKey = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'YOUR_SUPABASE_PUBLISHABLE_KEY',
  );

  static const String firebaseApiKey =
      String.fromEnvironment('FIREBASE_API_KEY');
  static const String firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String firebaseMessagingSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String firebaseProjectId =
      String.fromEnvironment('FIREBASE_PROJECT_ID');

  /// Web client ID from Firebase/Google Cloud OAuth credentials.
  /// Required by google_sign_in on Android to obtain an idToken.
  static const String googleServerClientId =
      String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  static bool get hasSupabase =>
      supabaseUrl.startsWith('https://') &&
      !supabaseUrl.contains('YOUR_PROJECT');

  static bool get hasFirebase =>
      firebaseApiKey.isNotEmpty && firebaseAppId.isNotEmpty;

  /// Set to false if you prefer to configure everything at build time.
  static const bool verboseLogs = true;
}
