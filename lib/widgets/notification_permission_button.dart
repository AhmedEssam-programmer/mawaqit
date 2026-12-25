import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// ظاهر دايماً ويوضح حالة إذن الإشعارات.
class NotificationPermissionButton extends StatefulWidget {
  const NotificationPermissionButton({super.key});

  @override
  State<NotificationPermissionButton> createState() =>
      _NotificationPermissionButtonState();
}

class _NotificationPermissionButtonState
    extends State<NotificationPermissionButton> with WidgetsBindingObserver {
  final _android = FlutterLocalNotificationsPlugin()
      .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();
  bool _enabled = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // لما المستخدم يرجع من إعدادات الموبايل
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final enabled = await _android?.areNotificationsEnabled() ?? true;
    if (mounted) setState(() => _enabled = enabled);
  }

  Future<void> _enable() async {
    final granted = await _android?.requestNotificationsPermission() ?? false;
    // لو النظام ما عرضش النافذة أو المستخدم رفض، افتح الإعدادات
    if (!granted) {
      await AppSettings.openAppSettings(type: AppSettingsType.notification);
    }
    await _check();
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
          _enabled ? Icons.notifications_active : Icons.notifications_off),
      title: Text(_enabled ? 'إذن الإشعارات' : 'تفعيل الإشعارات'),
      subtitle: Text(_enabled
          ? 'مفعّل، اضغط لفتح إعدادات الإشعارات'
          : 'مقفول، اضغط للتفعيل'),
      onTap: _enabled
          ? () => AppSettings.openAppSettings(
          type: AppSettingsType.notification)
          : _enable,
    );
  }
}