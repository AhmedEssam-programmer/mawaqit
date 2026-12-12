import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'app.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();
  HijriCalendar.setLocal('ar');
  await Notifier.init();
  runApp(const PrayerApp());
}
