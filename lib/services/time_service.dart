import 'dart:convert';
import 'dart:io' show HttpDate;

import 'package:http/http.dart' as http;

/// مصدر الوقت الموثوق: بيجيب الوقت من الإنترنت ويحسب الفرق عن ساعة الجهاز،
/// فيفضل التطبيق صح حتى لو ساعة الموبايل مضبوطة غلط.
class TimeService {
  static const _url = 'https://timeapi.io/api/v1/time/current/utc';

  /// الفرق = وقت السيرفر - وقت الجهاز
  static Duration offset = Duration.zero;
  static bool synced = false;

  /// الوقت الحالي (UTC) المصحّح
  static DateTime nowUtc() => DateTime.now().toUtc().add(offset);

  /// بيرجّع true لو المزامنة نجحت. لو فشلت بنفضل على آخر قيمة معروفة (أو ساعة الجهاز).
  static Future<bool> sync() async {
    try {
      final sw = Stopwatch()..start();
      final r = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 8));
      sw.stop();
      if (r.statusCode != 200) return false;

      // الأول من الـ JSON، ولو الرد مش JSON (صفحة HTML مثلاً) نقرأ هيدر Date
      final server = _fromJson(r.body) ?? _fromDateHeader(r);
      if (server == null) return false;

      final receivedAt = DateTime.now().toUtc();
      // وقت السيرفر اتولّد تقريباً في نص زمن الرحلة، فنضيف نصه
      offset = server.add(sw.elapsed ~/ 2).difference(receivedAt);
      synced = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  static DateTime? _fromJson(String body) {
    try {
      final map = jsonDecode(body) as Map<String, dynamic>;
      var s = map['utc_time'] as String?;
      if (s == null) return null;
      // السيرفر بيرجّع 7 أرقام للكسور، ودارت بتقبل 6 بس
      s = s.replaceFirstMapped(RegExp(r'(\.\d{6})\d+'), (m) => m[1]!);
      return DateTime.parse(s).toUtc();
    } catch (_) {
      return null;
    }
  }

  static DateTime? _fromDateHeader(http.Response r) {
    final d = r.headers['date'];
    if (d == null) return null;
    try {
      return HttpDate.parse(d).toUtc();
    } catch (_) {
      return null;
    }
  }
}
