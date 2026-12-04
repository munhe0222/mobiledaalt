// QPay / SocialPay төлбөрийн QR код.
// Захиалга баталгаажуулах үед нэхэмжлэлийн QR кодыг харуулж, хэрэглэгч банкны
// аппаараа уншуулна. "Төлбөр шалгах" дарахад гүйлгээг шалгана.
// Тайлбар: Бодит QPay холболт нь мерчант гэрээ, API түлхүүр шаарддаг тул
// энд гүйлгээг шалгах хэсгийг жишээ (симуляц) байдлаар хийсэн.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';

// Төлбөр амжилттай бол true буцаана
Future<bool> showQrPayment(BuildContext context, {required String method, required int amount}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _QrPaymentDialog(method: method, amount: amount),
  );
  return result ?? false;
}

class _QrPaymentDialog extends StatefulWidget {
  final String method;
  final int amount;

  const _QrPaymentDialog({required this.method, required this.amount});

  @override
  State<_QrPaymentDialog> createState() => _QrPaymentDialogState();
}

class _QrPaymentDialogState extends State<_QrPaymentDialog> {
  static const int _validSeconds = 300; // QR 5 минут хүчинтэй

  late final String _invoice = 'HG${DateTime.now().millisecondsSinceEpoch % 100000000}';
  int _left = _validSeconds;
  bool _checking = false;
  bool _paid = false;
  Timer? _timer;

  // QR кодонд нэхэмжлэлийн мэдээллийг бичнэ
  String get _qrData =>
      'HOOLGO|${widget.method.toUpperCase()}|INVOICE=$_invoice|AMOUNT=${widget.amount}|CURRENCY=MNT|MERCHANT=HoolGo Darkhan';

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left > 0) setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    setState(() => _checking = true);
    // Банкнаас гүйлгээ шалгаж буй мэт хүлээнэ
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() {
      _checking = false;
      _paid = true;
    });
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final expired = _left <= 0;
    final mm = (_left ~/ 60).toString();
    final ss = (_left % 60).toString().padLeft(2, '0');

    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      titlePadding: const EdgeInsets.fromLTRB(20, 18, 8, 0),
      title: Row(
        children: [
          const Icon(Icons.qr_code_2, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(child: Text('${widget.method}-ээр төлөх', style: const TextStyle(fontSize: 18))),
          IconButton(
            onPressed: _checking ? null : () => Navigator.pop(context, false),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(mnt(widget.amount),
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.primary)),
            Text('Нэхэмжлэл №$_invoice', style: const TextStyle(color: AppColors.grey, fontSize: 12)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE9E5E1)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SizedBox(
                width: 220,
                height: 220,
                child: _paid
                    ? const Center(child: Icon(Icons.check_circle, color: AppColors.green, size: 110))
                    : Opacity(
                        opacity: expired ? 0.15 : 1,
                        child: QrImageView(
                          data: _qrData,
                          size: 220,
                          backgroundColor: Colors.white,
                          errorCorrectionLevel: QrErrorCorrectLevel.M,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _paid
                  ? 'Төлбөр амжилттай төлөгдлөө'
                  : expired
                      ? 'QR кодын хугацаа дууслаа'
                      : 'Банкны аппаа нээж QR кодыг уншуулна уу',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _paid ? AppColors.green : (expired ? AppColors.primary : AppColors.text),
              ),
            ),
            if (!_paid && !expired) ...[
              const SizedBox(height: 4),
              Text('Хүчинтэй хугацаа $mm:$ss', style: const TextStyle(color: AppColors.grey, fontSize: 12)),
            ],
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      actions: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: _paid || _checking
                ? null
                : expired
                    ? () => setState(() => _left = _validSeconds)
                    : _check,
            child: _checking
                ? const SizedBox(
                    width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(expired ? 'Шинэ QR авах' : 'Төлбөр шалгах'),
          ),
        ),
      ],
    );
  }
}
