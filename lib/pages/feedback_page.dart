import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_theme.dart';
import '../data/countries.dart';
import '../services/feedback_service.dart';

class FeedbackPage extends StatefulWidget {
  final Country country;
  const FeedbackPage({super.key, required this.country});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  static const _cooldown = Duration(minutes: 2);
  final _msg = TextEditingController();
  final _contact = TextEditingController();
  bool sending = false;

  @override
  void dispose() {
    _msg.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _toast(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  String _reason(String res) {
    switch (res) {
      case 'forbidden':
        return 'الكلمة السرية في التطبيق مختلفة عن السكريبت';
      case 'error':
        return 'السكريبت فشل، شوف صفحة Executions';
      case 'empty':
        return 'الرسالة قصيرة';
      default:
        return res;
    }
  }

  Future<void> _send() async {
    final text = _msg.text.trim();
    if (text.length < 5) {
      _toast('اكتب وصف المشكلة (5 حروف على الأقل)');
      return;
    }

    // حماية بسيطة من الإرسال المتكرر
    final p = await SharedPreferences.getInstance();
    final last = p.getInt('feedback_last') ?? 0;
    final wait = _cooldown.inMilliseconds - (DateTime.now().millisecondsSinceEpoch - last);
    if (wait > 0) {
      _toast('استنى ${(wait / 1000).ceil()} ثانية قبل إرسال ملاحظة تانية');
      return;
    }

    setState(() => sending = true);
    final res = await FeedbackService.send(
      message: text,
      contact: _contact.text.trim().isEmpty ? null : _contact.text.trim(),
      country: '${widget.country.name} - ${widget.country.city}',
    );
    if (!mounted) return;
    setState(() => sending = false);

    if (res == 'ok') {
      await p.setInt('feedback_last', DateTime.now().millisecondsSinceEpoch);
      _msg.clear();
      if (!mounted) return;
      _toast('تم الإرسال، شكراً لك 🌙');
      Navigator.pop(context);
    } else {
      _toast('فشل الإرسال: ${_reason(res)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أرسل ملاحظة')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('اوصف المشكلة أو الاقتراح وهيوصلنا مباشرة.',
              style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 14),
          TextField(
            controller: _msg,
            maxLines: 7,
            maxLength: 1000,
            decoration: const InputDecoration(
              hintText: 'مثال: التنبيه مبيشتغلش والتطبيق مقفول...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _contact,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'إيميلك أو رقمك للرد عليك (اختياري)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: sending ? null : _send,
            icon: sending
                ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.send),
            label: Text(sending ? 'جاري الإرسال...' : 'إرسال'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          ),
        ],
      ),
    );
  }
}