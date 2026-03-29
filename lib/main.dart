import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/constants/hive_constants.dart';
import 'core/auth/auth_session_notifier.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/utils/app_logger.dart';
import 'data/models/user_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Hive — only used for login / session data
  await Hive.initFlutter();
  Hive.registerAdapter(UserModelAdapter());
  await Hive.openBox<UserModel>(HiveConstants.userBox);

  await setupDependencies();
  AppRouter.configure(sl<AuthSessionNotifier>());
  AppLogger.init();

  runApp(const RecipeScannerApp());
}
