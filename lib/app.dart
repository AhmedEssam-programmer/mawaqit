import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'pages/splash_page.dart';

class PrayerApp extends StatelessWidget {
  const PrayerApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mawaqit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const SplashPage(),
    );
  }
}
