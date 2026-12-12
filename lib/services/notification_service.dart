import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// إشعار "رمضان كريم" بصوت مخصص (ملف ramadan_kareem.mp3)
class Notifier {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _ramadanId = 100;
  static const _channelId = 'ramadan_kareem_v3';

  // تنبيهات الصلاة: كل صلاة ليها رقم ثابت (1000..1099) عشان نقدر نلغيها ونعيد جدولتها
  static const _prayerBaseId = 1000;
  static const _prayerIdRange = 100;
  static const _prayerChannel = 'prayer_default_v1'; // نغمة الإشعار العادية
  static const _adhanChannel = 'adhan_v1'; // صوت الأذان (ملف adhan.mp3)
  static const _iftarChannel = 'iftar_v1'; // صوت الإفطار (ملف iftar.mp3)

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId, // لو غيرت الصوت لاحقاً لازم تغير رقم القناة لأن أندرويد بيثبّت صوت القناة
      'رمضان كريم',
      channelDescription: 'تنبيه دخول شهر رمضان',
      audioAttributesUsage: AudioAttributesUsage.notification,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('ramadan_kareem'),
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      sound: 'ramadan_kareem.mp3',
    ),
  );

  static Future<void> init() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings);

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    // نمسح القنوات القديمة اللي اتثبتت من غير صوت
    await android?.deleteNotificationChannel('ramadan_kareem_v1');
    await android?.deleteNotificationChannel('ramadan_kareem_v2');

    // ننشئ القناة صراحةً ومعاها الصوت (أضمن من إنها تتعمل أول ما يظهر إشعار)
    await android?.createNotificationChannel(const AndroidNotificationChannel(
      _channelId,
      'رمضان كريم',
      description: 'تنبيه دخول شهر رمضان',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      sound: RawResourceAndroidNotificationSound('ramadan_kareem'),
    ));

    // قناة تنبيه الصلاة العادي + قناة الأذان (أندرويد بيثبّت صوت القناة، فلازم قناتين منفصلتين)
    await android?.createNotificationChannel(const AndroidNotificationChannel(
      _prayerChannel,
      'تنبيهات الصلاة',
      description: 'تنبيه عند دخول وقت الصلاة',
      importance: Importance.high,
    ));
    await android?.createNotificationChannel(const AndroidNotificationChannel(
      _adhanChannel,
      'الأذان',
      description: 'صوت الأذان عند دخول وقت الصلاة',
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('adhan'),
    ));

    await android?.createNotificationChannel(const AndroidNotificationChannel(
      _iftarChannel,
      'الإفطار',
      description: 'تنبيه الإفطار في رمضان',
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('iftar'),
    ));

    // تشخيص: اطبع حالة القناة في الـ Run console
    final channels = await android?.getNotificationChannels() ?? [];
    for (final c in channels) {
      // ignore: avoid_print
      print('CHANNEL ${c.id} importance=${c.importance} playSound=${c.playSound} sound=${c.sound?.sound}');
    }

    await _plugin
        .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// جدولة إشعار دخول رمضان في الوقت المحدد (يستبدل أي إشعار قديم)
  static Future<void> scheduleRamadan(tz.TZDateTime when) async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    // لو المستخدم ما فعّلش صلاحية المنبهات الدقيقة نستخدم جدولة تقريبية
    final canExact = await android?.canScheduleExactNotifications() ?? true;

    await _plugin.cancel(_ramadanId);
    await _plugin.zonedSchedule(
      _ramadanId,
      'رمضان كريم 🌙',
      'كل عام وأنتم بخير، غداً أول أيام شهر رمضان المبارك',
      when,
      _details,
      androidScheduleMode: canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// لتجربة الصوت فوراً
  static Future<void> showNow() => _plugin.show(
    _ramadanId + 1,
    'رمضان كريم 🌙',
    'تجربة صوت التنبيه',
    _details,
  );

  // ───────────────────────── تنبيهات الصلاة ─────────────────────────

  static NotificationDetails _prayerDetails(bool adhan) => NotificationDetails(
    android: AndroidNotificationDetails(
      adhan ? _adhanChannel : _prayerChannel,
      adhan ? 'الأذان' : 'تنبيهات الصلاة',
      importance: adhan ? Importance.max : Importance.high,
      priority: Priority.high,
      playSound: true,
      audioAttributesUsage: AudioAttributesUsage.notification,
      sound: adhan ? const RawResourceAndroidNotificationSound('adhan') : null,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      sound: adhan ? 'adhan.mp3' : null,
    ),
  );

  static String _title(String prayer) => 'حان الآن موعد صلاة $prayer';

  /// الفجر: "الصلاة خير من النوم"
  static String _body(String prayer) =>
      prayer == 'الفجر' ? 'الصلاة خير من النوم' : 'حيّ على الصلاة، حيّ على الفلاح';

  static Future<void> schedulePrayer({
    required int slot, // 0..99
    required String prayer,
    required tz.TZDateTime when,
    required bool adhan,
    required bool exact,
  }) {
    return _plugin.zonedSchedule(
      _prayerBaseId + slot,
      _title(prayer),
      _body(prayer),
      when,
      _prayerDetails(adhan),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelPrayerAlerts() async {
    for (int i = 0; i < _prayerIdRange; i++) {
      await _plugin.cancel(_prayerBaseId + i);
    }
  }

  /// تجربة تنبيه الصلاة فوراً (بنفس الصوت المختار)
  static Future<void> showPrayerTest(String prayer, bool adhan) => _plugin.show(
    _prayerBaseId + _prayerIdRange - 1,
    _title(prayer),
    _body(prayer),
    _prayerDetails(adhan),
  );

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// هل صلاحية المنبهات الدقيقة مفعّلة؟ (غير أندرويد: دايماً true)
  static Future<bool> canScheduleExact() async =>
      await _android?.canScheduleExactNotifications() ?? true;

  static Future<void> requestExactAlarms() async =>
      _android?.requestExactAlarmsPermission();

  // ───────────────────────── تنبيه الإفطار (رمضان) ─────────────────────────

  static NotificationDetails _iftarDetails(bool customSound) => NotificationDetails(
    android: AndroidNotificationDetails(
      customSound ? _iftarChannel : _prayerChannel, // من غير صوت مخصص: النغمة العادية
      customSound ? 'الإفطار' : 'تنبيهات الصلاة',
      importance: customSound ? Importance.max : Importance.high,
      priority: Priority.high,
      playSound: true,
      audioAttributesUsage: AudioAttributesUsage.notification,
      sound: customSound ? const RawResourceAndroidNotificationSound('iftar') : null,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      sound: customSound ? 'iftar.mp3' : null,
    ),
  );

  static const _iftarTitle = 'حان الآن موعد الإفطار 🌙';
  static const _iftarBody = 'تقبّل الله صيامكم، اللهم لك صمت وعلى رزقك أفطرت';

  /// بنستخدم نفس نطاق أرقام تنبيهات الصلاة، عشان يتلغي ويتجدد معاها
  static Future<void> scheduleIftar({
    required int slot,
    required tz.TZDateTime when,
    required bool customSound,
    required bool exact,
  }) {
    return _plugin.zonedSchedule(
      _prayerBaseId + slot,
      _iftarTitle,
      _iftarBody,
      when,
      _iftarDetails(customSound),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> showIftarTest(bool customSound) => _plugin.show(
    _prayerBaseId + _prayerIdRange - 2,
    _iftarTitle,
    _iftarBody,
    _iftarDetails(customSound),
  );

  /// تجربة تنبيه بعد مدة: لاختبار إن التنبيه بيوصل والتطبيق مقفول
  static Future<void> scheduleTest(Duration after, bool adhan) async {
    final exact = await canScheduleExact();
    await _plugin.zonedSchedule(
      _prayerBaseId + _prayerIdRange - 3,
      _title('الظهر'),
      _body('الظهر'),
      tz.TZDateTime.now(tz.UTC).add(after),
      _prayerDetails(adhan),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}