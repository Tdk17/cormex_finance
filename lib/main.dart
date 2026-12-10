import 'package:flutter/material.dart';
import 'Src/App/cormex_app.dart';
import 'Src/Core/di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const CormexApp());
}
