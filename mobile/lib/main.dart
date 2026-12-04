import 'package:material_ui/material_ui.dart';
import 'package:mobile/app.dart';
import 'package:mobile/infrastructure/config/app_flavor.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/presentation/session/session_cubit.dart';

/// Starts the app as [flavor]. The flavor is set before GetIt builds the API client.
Future<void> appMain(AppFlavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  AppFlavorConfig.use(flavor);
  configureDependencies();
  await getIt<SessionCubit>().bootstrap();
  runApp(FarmManagerApp());
}

/// Production is the existing app: id `com.farmmanager.mobile`, host port 8000.
Future<void> main() => appMain(AppFlavor.production);
