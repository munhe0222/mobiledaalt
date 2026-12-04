// 12. Захиалга амжилттай болсон дэлгэц

import 'package:flutter/material.dart';

import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'order_tracking_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final Order order;

  const OrderSuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final eta = order.eta;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        // Дэлгэц намхан үед доошоо гүйлгэнэ (overflow гарахгүй)
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 48),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const Spacer(),
                    // Тэмдэг томорч гарч ирэх хөдөлгөөн
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (context, v, child) => Transform.scale(scale: v, child: child),
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: const BoxDecoration(color: Color(0xFFDFF3E3), shape: BoxShape.circle),
                        child: const Icon(Icons.check_rounded, size: 80, color: AppColors.green),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Захиалга амжилттай!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Захиалгын дугаар #${order.number}', style: const TextStyle(color: AppColors.grey)),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: cardDecoration(),
                      child: Column(
                        children: [
                          _row(Icons.schedule, 'Хүргэгдэх хугацаа',
                              '~${twoDigits(eta.hour)}:${twoDigits(eta.minute)} (${Order.deliveredAt} мин)'),
                          _row(Icons.location_on_outlined, 'Хаяг', order.address),
                          _row(Icons.account_balance_wallet_outlined, 'Төлбөр', order.payment),
                          _row(Icons.receipt_long_outlined, 'Нийт дүн', mnt(order.total)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pushReplacement(
                            context, MaterialPageRoute(builder: (_) => OrderTrackingScreen(order: order))),
                        child: const Text('Захиалгаа хянах'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () {
                          app.setTab(0);
                          Navigator.pop(context);
                        },
                        child: const Text('Нүүр хуудас руу буцах'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 10),
          SizedBox(width: 110, child: Text(label, style: const TextStyle(color: AppColors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
