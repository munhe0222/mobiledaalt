// 6. Хоолны дэлгэрэнгүй дэлгэц

import 'package:flutter/material.dart';

import '../models/food.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/food_card.dart';
import '../widgets/food_image.dart';

class FoodDetailScreen extends StatefulWidget {
  final Food food;

  const FoodDetailScreen({super.key, required this.food});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    final similar = app.foodsIn(food.category).where((f) => f.id != food.id).take(6).toList();

    return Scaffold(
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 300,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              actions: [
                IconButton(
                  onPressed: () => app.toggleFavoriteFood(food.id),
                  icon: Icon(app.isFavoriteFood(food.id) ? Icons.favorite : Icons.favorite_border),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: FoodImage(image: food.image, emoji: food.emoji, radius: 0, emojiSize: 120),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('${food.category.emoji} ${food.category.label}',
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(food.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        Text(mnt(food.price),
                            style: const TextStyle(fontSize: 22, color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (food.description.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(food.description, style: const TextStyle(height: 1.5)),
                    ],
                    const SizedBox(height: 20),
                    const Text('Орц', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: food.ingredients
                          .map((i) => Chip(
                                avatar: const Icon(Icons.check_circle, size: 18, color: AppColors.primary),
                                label: Text(i),
                                backgroundColor: Colors.white,
                              ))
                          .toList(),
                    ),
                    if (similar.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text('${food.category.label} - бусад',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ],
                ),
              ),
            ),
            if (similar.isNotEmpty)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: similar.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => FoodCard(food: similar[i], width: 160),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 8)],
          ),
          child: Row(
            children: [
              QuantityStepper(
                value: _quantity,
                size: 36,
                onMinus: () {
                  if (_quantity > 1) setState(() => _quantity--);
                },
                onPlus: () => setState(() => _quantity++),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () {
                      app.addToCart(food, quantity: _quantity);
                      showMessage(context, '${food.name} × $_quantity сагсанд нэмэгдлээ');
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: Text('Сагслах · ${mnt(food.price * _quantity)}'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
