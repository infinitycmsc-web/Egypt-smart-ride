import 'package:flutter/material.dart';

import 'app.dart';
import 'core/app_config.dart';
import 'data/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.init(AppRole.driver);
  runApp(const SmartRideApp(role: AppRole.driver));
}
