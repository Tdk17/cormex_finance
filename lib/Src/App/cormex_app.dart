import 'package:flutter/material.dart';
import '../Core/di/service_locator.dart';
import '../Core/router/app_router.dart';
import 'app_theme.dart';

class CormexApp extends StatelessWidget {
  const CormexApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'CormeX Finance Pay',
        theme: AppTheme.light,
        routerConfig: sl<AppRouter>().router,
        debugShowCheckedModeBanner: false,
      );
}
