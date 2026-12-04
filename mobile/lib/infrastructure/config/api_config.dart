import 'package:mobile/infrastructure/config/app_flavor.dart';

class ApiConfig {
  /// Set with `--dart-define=API_BASE_URL=...` to point one run at another host.
  /// Empty means the flavor default is used.
  static const String _override = String.fromEnvironment('API_BASE_URL');

  /// Android emulator addresses by flavor. Production is port 8000.
  /// Override for the iOS simulator (`localhost`) or a physical device (LAN IP).
  static String get baseUrl {
    if (_override.isNotEmpty) {
      return _override;
    }
    return AppFlavorConfig.current.apiBaseUrl;
  }
}
