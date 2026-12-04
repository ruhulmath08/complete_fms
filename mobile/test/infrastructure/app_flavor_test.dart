import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/infrastructure/config/api_config.dart';
import 'package:mobile/infrastructure/config/app_flavor.dart';

void main() {
  tearDown(() => AppFlavorConfig.use(AppFlavor.production));

  test('launcher names identify the three flavors', () {
    expect(AppFlavor.development.launcherName, 'FMS Dev');
    expect(AppFlavor.staging.launcherName, 'FMS Stag');
    expect(AppFlavor.production.launcherName, 'FMS');
  });

  test('default hosts stay off one another', () {
    expect(AppFlavor.production.apiBaseUrl, 'http://10.0.2.2:8000');
    expect(AppFlavor.development.apiBaseUrl, 'http://10.0.2.2:8001');
    expect(AppFlavor.staging.apiBaseUrl, 'http://10.0.2.2:8002');
    expect({
      AppFlavor.development.apiBaseUrl,
      AppFlavor.staging.apiBaseUrl,
    }, isNot(contains(AppFlavor.production.apiBaseUrl)));
  });

  test('the API client uses the selected flavor unless overridden', () {
    const override = String.fromEnvironment('API_BASE_URL');
    AppFlavorConfig.use(AppFlavor.development);
    expect(
      ApiConfig.baseUrl,
      override.isEmpty ? 'http://10.0.2.2:8001' : override,
    );

    AppFlavorConfig.use(AppFlavor.staging);
    expect(
      ApiConfig.baseUrl,
      override.isEmpty ? 'http://10.0.2.2:8002' : override,
    );

    AppFlavorConfig.use(AppFlavor.production);
    expect(
      ApiConfig.baseUrl,
      override.isEmpty ? 'http://10.0.2.2:8000' : override,
    );
  });
}
