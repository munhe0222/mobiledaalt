// Хоолны карт (Grid дотор) болон хоолны мөр (жагсаалт дотор)

import 'package:flutter/material.dart';

import '../models/food.dart';
import '../screens/food_detail_screen.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'common.dart';
import 'food_image.dart';

void openFood(BuildContext context, Food food) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => FoodDetailScreen(food: food)));
}

void quickAdd(BuildContext context, Food food) {
  app.addToCart(food);
  showMessage(context, '${food.name} сагсанд нэмэгдлээ');
}

class FoodCard extends StatelessWidget {
  final Food food;
  final double? width;

  const FoodCard({super.key, required this.food, this.width});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openFood(context, food),
      child: Container(
        width: width,
        decoration: cardDecoration(),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: FoodImage(image: food.image, emoji: food.emoji)),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: ListenableBuilder(
                      listenable: app,
                      builder: (context, _) {
                        final fav = app.isFavoriteFood(food.id);
                        return GestureDetector(
                          onTap: () => app.toggleFavoriteFood(food.id),
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.white,
                            child: Icon(fav ? Icons.favorite : Icons.favorite_border,
                                size: 18, color: AppColors.primary),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(food.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, height: 1.2)),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(mnt(food.price),
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                InkWell(
                  onTap: () => quickAdd(context, food),
                  child: const CircleAvatar(
                    radius: 15,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.add, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FoodTile extends StatelessWidget {
  final Food food;

  const FoodTile({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openFood(context, food),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: cardDecoration(radius: 14),
        child: Row(
          children: [
            FoodImage(image: food.image, emoji: food.emoji, width: 84, height: 70, emojiSize: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 3),
                  Text(
                    food.ingredients.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(mnt(food.price),
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            IconButton.filled(
              onPressed: () => quickAdd(context, food),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}
