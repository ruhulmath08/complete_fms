/// Build environment selected by the Dart entry point before startup.
enum AppFlavor {
  development,
  staging,
  production;

  /// Launcher name on Android and iOS.
  String get launcherName => switch (this) {
    AppFlavor.development => 'FMS Dev',
    AppFlavor.staging => 'FMS Stag',
    AppFlavor.production => 'FMS',
  };

  /// Default API host for this flavor. `API_BASE_URL` can override it per run.
  String get apiBaseUrl => switch (this) {
    AppFlavor.development => 'http://10.0.2.2:8001',
    AppFlavor.staging => 'http://10.0.2.2:8002',
    AppFlavor.production => 'http://10.0.2.2:8000',
  };
}

/// The flavor for this process. Production is the default so tests and the
/// existing entry point keep the current application identity.
class AppFlavorConfig {
  static AppFlavor _current = AppFlavor.production;

  static AppFlavor get current => _current;

  static void use(AppFlavor flavor) {
    _current = flavor;
  }
}
