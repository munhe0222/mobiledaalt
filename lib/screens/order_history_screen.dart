// 14. Захиалгын түүх

import 'package:flutter/material.dart';

import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'order_tracking_screen.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Захиалгын түүх'),
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          if (app.orders.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Захиалга алга',
              message: 'Та одоогоор захиалга хийгээгүй байна.',
              buttonText: 'Хоол сонгох',
              onPressed: () {
                app.setTab(0);
                Navigator.popUntil(context, (r) => r.isFirst);
              },
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: app.orders.length,
            itemBuilder: (context, i) => _OrderCard(order: app.orders[i]),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;

  const _OrderCard({required this.order});

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.accepted:
        return const Color(0xFF8E24AA);
      case OrderStatus.preparing:
        return AppColors.orange;
      case OrderStatus.delivering:
        return const Color(0xFF1E88E5);
      case OrderStatus.delivered:
        return AppColors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = order.status;
    final step = status.index; // 0..3
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('#${order.number}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor(status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(status.label, style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('${formatDate(order.createdAt)} · ${order.payment}',
              style: const TextStyle(color: AppColors.grey, fontSize: 12)),
          const SizedBox(height: 12),
          // Захиалгын явц
          Row(
            children: [
              for (int i = 0; i < 4; i++) ...[
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i <= step ? _statusColor(status) : const Color(0xFFE6E6E6),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                if (i < 3) const SizedBox(width: 4),
              ],
            ],
          ),
          const SizedBox(height: 4),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Хүлээн авсан', style: TextStyle(fontSize: 10, color: AppColors.grey)),
              Text('Бэлтгэж байна', style: TextStyle(fontSize: 10, color: AppColors.grey)),
              Text('Замд', style: TextStyle(fontSize: 10, color: AppColors.grey)),
              Text('Хүргэгдсэн', style: TextStyle(fontSize: 10, color: AppColors.grey)),
            ],
          ),
          const Divider(height: 24),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Text(item.food.emoji),
                  const SizedBox(width: 6),
                  Expanded(child: Text('${item.food.name} × ${item.quantity}')),
                  Text(mnt(item.total)),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                const Expanded(child: Text('Хүргэлт', style: TextStyle(color: AppColors.grey))),
                Text(mnt(order.deliveryFee), style: const TextStyle(color: AppColors.grey)),
              ],
            ),
          ),
          const Divider(height: 20),
          Row(
            children: [
              const Expanded(child: Text('Нийт', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
              Text(mnt(order.total),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 8),
          Text('📍 ${order.address}', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
          if (order.note.isNotEmpty)
            Text('📝 ${order.note}', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
          const SizedBox(height: 10),
          if (order.isActive) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => OrderTrackingScreen(order: order))),
                icon: const Icon(Icons.delivery_dining),
                label: const Text('Захиалга хянах'),
              ),
            ),
            const SizedBox(height: 6),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                app.reorder(order);
                showMessage(context, 'Хоолнууд сагсанд нэмэгдлээ');
                Navigator.popUntil(context, (r) => r.isFirst);
              },
              icon: const Icon(Icons.replay),
              label: const Text('Дахин захиалах'),
            ),
          ),
        ],
      ),
    );
  }
}
