// 5. Нүүр дэлгэц: ангилал дээр дарахад доорх хоолнууд шууд солигдоно

import 'dart:async';

import 'package:flutter/material.dart';

import '../data/foods.dart';
import '../models/food.dart';
import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/food_card.dart';
import '../widgets/food_image.dart';
import '../widgets/logo.dart';
import 'address_screen.dart';
import 'order_tracking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FoodCategory? _category; // null бол бүгд
  final _bannerController = PageController(viewportFraction: 0.92);
  int _bannerIndex = 0;
  Timer? _timer;

  // Баннерт цэсний бодит хоолнуудыг харуулна
  late final List<Food> _banners = [
    foods.firstWhere((f) => f.category == FoodCategory.sharing),
    foods.firstWhere((f) => f.category == FoodCategory.setMeal),
    foods.firstWhere((f) => f.name == 'Аягатай хуушуур'),
  ];

  @override
  void initState() {
    super.initState();
    // Баннерыг 4 секунд тутамд автоматаар гүйлгэнэ
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_bannerController.hasClients) return;
      final next = (_bannerIndex + 1) % _banners.length;
      _bannerController.animateToPage(next, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final list = foods.where((f) => _category == null || f.category == _category).toList();

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              toolbarHeight: 64,
              titleSpacing: 16,
              title: const HoolGoLogo(size: 40, showSlogan: true),
              actions: [
                IconButton(
                  tooltip: 'Сагс',
                  onPressed: () => app.setTab(3),
                  icon: Badge(
                    isLabelVisible: app.cartCount > 0,
                    label: Text('${app.cartCount}'),
                    child: const Icon(Icons.shopping_bag_outlined, color: AppColors.text),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AddressScreen()),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: AppColors.primary, size: 19),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              app.address == null ? 'Хүргэх хаяг' : app.address!.placeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down, size: 20),
                        ],
                      ),
                    ),
                    // Идэвхтэй захиалга байвал хянах товчлол
                    if (app.activeOrder != null) ...[
                      const SizedBox(height: 12),
                      _ActiveOrderCard(order: app.activeOrder!),
                    ],
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => app.setTab(1),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE9E5E1)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.search, color: AppColors.grey),
                            SizedBox(width: 8),
                            Text('Хоол хайх...', style: TextStyle(color: AppColors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ---- Баннер (бодит хоолны зурагтай) ----
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 150,
                    child: PageView.builder(
                      controller: _bannerController,
                      itemCount: _banners.length,
                      onPageChanged: (i) => setState(() => _bannerIndex = i),
                      itemBuilder: (context, i) => _BannerCard(food: _banners[i]),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_banners.length, (i) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _bannerIndex ? 18 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == _bannerIndex ? AppColors.primary : const Color(0xFFD0D0D0),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            // ---- Ангилал: дарахад доорх жагсаалт шууд солигдоно ----
            SliverPersistentHeader(
              pinned: true,
              delegate: _CategoryBar(
                selected: _category,
                onSelect: (c) => setState(() => _category = c),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: Text(
                  '${_category == null ? 'Бүх хоол' : _category!.label} · ${list.length} хоол',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // ---- Хоолнууд ----
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.74,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => FoodCard(key: ValueKey(list[i].id), food: list[i]),
                  childCount: list.length,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(
                  'Хүргэлт зөвхөн Дархан сумд · таны хаягаар ${mnt(app.deliveryFee)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.grey),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Нүүрэн дээрх идэвхтэй захиалгын карт
class _ActiveOrderCard extends StatelessWidget {
  final Order order;

  const _ActiveOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final status = order.status;
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderTrackingScreen(order: order))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const LogoMark(size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Захиалга #${order.number} · ${status.label}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('~${order.remaining.inMinutes + 1} минутын дараа хүргэгдэнэ',
                        style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              const Text('Хянах ›', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

// Баннер: хоолны бодит зураг дээр нэр, үнэ
class _BannerCard extends StatelessWidget {
  final Food food;

  const _BannerCard({required this.food});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openFood(context, food),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'ОНЦЛОХ · ${food.category.label.toUpperCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    food.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17, height: 1.15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${mnt(food.price)}  ·  Захиалах ›',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.primaryDark, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 116,
              height: 112,
              child: FoodImage(image: food.image, emoji: food.emoji, radius: 8, emojiSize: 44),
            ),
          ],
        ),
      ),
    );
  }
}

// Гүйлгэхэд дээр наалдаж үлддэг ангиллын мөр
class _CategoryBar extends SliverPersistentHeaderDelegate {
  final FoodCategory? selected;
  final ValueChanged<FoodCategory?> onSelect;

  _CategoryBar({required this.selected, required this.onSelect});

  @override
  double get minExtent => 60;

  @override
  double get maxExtent => 60;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final items = <FoodCategory?>[null, ...FoodCategory.values];
    return Container(
      color: AppColors.background,
      alignment: Alignment.center,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        children: [
          for (final c in items)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(c == null ? '🍽️ Бүгд' : '${c.emoji} ${c.label}'),
                selected: c == selected,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: c == selected ? Colors.white : AppColors.text,
                  fontWeight: c == selected ? FontWeight.bold : FontWeight.normal,
                ),
                showCheckmark: false,
                onSelected: (_) => onSelect(c),
              ),
            ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _CategoryBar oldDelegate) => oldDelegate.selected != selected;
}
