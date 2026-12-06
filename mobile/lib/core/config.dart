/// Build-time settings. Override with --dart-define, for example:
///   flutter run --dart-define=API_URL=http://192.168.1.20:8000
class AppConfig {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://vtlinzofgpoasavgmldy.supabase.co',
  );

  /// Publishable key: safe to ship in the app. All data access is checked by the backend.
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_YBNBhoOtHibZjZXYJEmYQA_ReKDsPne',
  );

  /// 10.0.2.2 is the host computer as seen from the Android emulator.
  static const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8000');

  static const helpline = '1962';
}
