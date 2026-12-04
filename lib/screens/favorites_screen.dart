// 8. Таалагдсан дэлгэц: «Таалагдсан» ба «Өмнө захиалсан» гэсэн 2 таб

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/food_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) => Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: const Text('Миний хоол'),
            bottom: TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xFFF3D0D0),
              indicatorColor: Colors.white,
              tabs: [
                Tab(text: 'Таалагдсан (${app.favoriteFoods.length})'),
                Tab(text: 'Өмнө захиалсан (${app.orderedBefore.length})'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _favorites(context),
              _ordered(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _favorites(BuildContext context) {
    if (app.favoriteFoods.isEmpty) {
      return EmptyState(
        icon: Icons.favorite_border,
        title: 'Таалагдсан хоол алга',
        message: 'Хоолны ❤️ дээр дарж энд хадгалаарай',
        buttonText: 'Хоол үзэх',
        onPressed: () => app.setTab(0),
      );
    }
    final list = app.favoriteFoods.map(app.foodById).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text('Зүүн тийш гүйлгэж хасна', style: TextStyle(color: AppColors.grey, fontSize: 12)),
        ),
        for (final f in list)
          Dismissible(
            key: ValueKey('fav-food-${f.id}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.delete_outline, color: Colors.white),
            ),
            onDismissed: (_) {
              app.toggleFavoriteFood(f.id);
              showMessage(context, '${f.name} таалагдсанаас хасагдлаа');
            },
            child: FoodTile(food: f),
          ),
      ],
    );
  }

  Widget _ordered(BuildContext context) {
    final list = app.orderedBefore;
    if (list.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Захиалга хийгээгүй байна',
        message: 'Захиалсан хоол тань энд харагдана',
        buttonText: 'Хоол сонгох',
        onPressed: () => app.setTab(0),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [for (final f in list) FoodTile(food: f)],
    );
  }
}
