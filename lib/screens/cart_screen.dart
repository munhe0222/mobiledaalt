// 9. Сагсны дэлгэц

import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/food.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/food_card.dart';
import '../widgets/food_image.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: Text('Миний сагс (${app.cartCount})'),
            actions: [
              if (app.cart.isNotEmpty)
                TextButton(
                  onPressed: () => _confirmClear(context),
                  child: const Text('Цэвэрлэх', style: TextStyle(color: Colors.white)),
                ),
            ],
          ),
          body: app.cart.isEmpty
              ? EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Өлсөж байна уу?',
                  message: 'Таны сагсанд одоогоор хоол алга байна.',
                  buttonText: 'Хоол сонгох',
                  onPressed: () => app.setTab(0),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final item in app.cart) _CartRow(item: item),
                  ],
                ),
          bottomNavigationBar: app.cart.isEmpty ? null : _bottomBar(context),
        );
      },
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Сагс цэвэрлэх'),
        content: const Text('Сагсан дахь бүх хоолыг устгах уу?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Болих')),
          FilledButton(
            onPressed: () {
              final items = List<CartItem>.from(app.cart);
              for (final i in items) {
                app.removeFromCart(i);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Устгах'),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 8)],
        ),
        child: Row(
          children: [
            Checkbox(value: app.allSelected, onChanged: (v) => app.selectAll(v ?? false)),
            const Text('Бүгд'),
            const Spacer(),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('Нийт', style: TextStyle(fontSize: 12, color: AppColors.grey)),
                Text(mnt(app.selectedTotal),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ],
            ),
            const SizedBox(width: 12),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: app.selectedCount == 0
                  ? null
                  : () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const CheckoutScreen())),
              child: Text('Захиалах (${app.selectedCount})'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartItem item;

  const _CartRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final food = item.food;
    return Dismissible(
      key: ValueKey('cart-${food.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) {
        app.removeFromCart(item);
        showMessage(context, '${food.name} сагснаас хасагдлаа');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(4, 10, 10, 10),
        decoration: cardDecoration(radius: 14),
        child: Row(
          children: [
            Checkbox(value: item.selected, onChanged: (_) => app.toggleSelected(item)),
            GestureDetector(
              onTap: () => openFood(context, food),
              child: FoodImage(image: food.image, emoji: food.emoji, width: 76, height: 64, emojiSize: 30),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(food.category.label, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(mnt(item.total),
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ),
                      QuantityStepper(
                        value: item.quantity,
                        size: 28,
                        onMinus: () => app.changeQuantity(item, -1),
                        onPlus: () => app.changeQuantity(item, 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
