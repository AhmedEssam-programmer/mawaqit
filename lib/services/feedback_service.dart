import 'dart:convert';
import 'dart:io' show Platform;

import 'package:http/http.dart' as http;

/// بيبعت ملاحظة المستخدم لسكريبت Google اللي بيحولها لإيميلك.
/// الإيميل نفسه مش موجود هنا ولا في أي مكان في التطبيق.
class FeedbackService {
  static const _url = 'https://script.google.com/macros/s/AKfycbxvuRJCDxmvNO44ebQ27YgnT6nJkfwLZ9I-3hOgUyGNaJB_uy1r_ai_aF7cisMtHM0w/exec';
  static const _key = 'qwrdsmmkm234564757Q###@#'; //نفس-الكلمة-السرية-اللي-في-السكريبت

  static Future<bool> send({
    required String message,
    String? contact,
    required String country,
  }) async {
    try {
      final r = await http
          .post(
        Uri.parse(_url),
        // text/plain عشان نتفادى مشاكل الـ CORS/preflight مع Apps Script
        headers: {'Content-Type': 'text/plain;charset=utf-8'},
        body: jsonEncode({
          'key': _key,
          'message': message,
          'contact': contact,
          'country': country,
          'platform': Platform.operatingSystem,
        }),
      )
          .timeout(const Duration(seconds: 15));
      // Apps Script بيرد أحياناً بـ 302 بعد ما ينفذ، وده نجاح
      return r.statusCode == 200 || r.statusCode == 302;
    } catch (_) {
      return false;
    }
  }
}