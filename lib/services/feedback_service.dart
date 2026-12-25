import 'dart:convert';
import 'dart:io' show Platform;

import 'package:http/http.dart' as http;

/// بيبعت ملاحظة المستخدم لسكريبت Google اللي بيحولها لإيميلك.
/// الإيميل نفسه مش موجود هنا ولا في أي مكان في التطبيق.
class FeedbackService {
  // رابط الـ Web app (بينتهي بـ /exec) بعد ما تعمل Deploy
  static const _url = 'https://script.google.com/macros/s/AKfycbxvuRJCDxmvNO44ebQ27YgnT6nJkfwLZ9I-3hOgUyGNaJB_uy1r_ai_aF7cisMtHM0w/exec';

  // لازم يكون نفس SECRET في Code.gs حرف بحرف
  static const _key = 'Ahmed_Mawaqit/2026/002';

  /// بيرجّع رد السكريبت: ok / forbidden / empty / error
  /// أو كود يوضح سبب الفشل: http-404 / no-location / html-response / exception: ...
  static Future<String> send({
    required String message,
    String? contact,
    required String country,
  }) async {
    final client = http.Client();
    try {
      var r = await client
          .post(
        Uri.parse(_url),
        // text/plain عشان نتفادى مشاكل الـ preflight مع Apps Script
        headers: {'Content-Type': 'text/plain;charset=utf-8'},
        body: jsonEncode({
          'key': _key,
          'message': message,
          'contact': contact,
          'country': country,
          'platform': Platform.operatingSystem,
        }),
      )
          .timeout(const Duration(seconds: 20));

      // Apps Script بيرد بتحويل (302) بعد التنفيذ، لازم نتبعه عشان نقرا الرد الحقيقي
      if ({301, 302, 303, 307, 308}.contains(r.statusCode)) {
        final loc = r.headers['location'];
        if (loc == null) return 'no-location';
        r = await client.get(Uri.parse(loc)).timeout(const Duration(seconds: 20));
      }

      if (r.statusCode != 200) return 'http-${r.statusCode}';
      final body = r.body.trim();
      return body.length > 40 ? 'html-response' : body;
    } catch (e) {
      return 'exception: $e';
    } finally {
      client.close();
    }
  }
}