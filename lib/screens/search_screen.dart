// 7. Хайлтын дэлгэц

import 'package:flutter/material.dart';

import '../data/foods.dart';
import '../models/food.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/food_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  final List<String> _popular = const ['Цуйван', 'Хуушуур', 'Иж бүрдэл', 'Гуляш', 'Хавирга', 'Шөл', 'Хуурга', 'Бууз'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String text) {
    _controller.text = text;
    _controller.selection = TextSelection.collapsed(offset: text.length);
    setState(() => _query = text);
    app.addSearch(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Хайлт'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: app.addSearch,
              decoration: InputDecoration(
                hintText: 'Хоол, орц хайх...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => _query.trim().isEmpty ? _suggestions() : _results(),
      ),
    );
  }

  // Хайлт хийгээгүй үед: сүүлд хайсан, түгээмэл хайлт
  Widget _suggestions() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        SectionHeader(
          title: 'Сүүлд хайсан',
          actionText: app.recentSearches.isEmpty ? null : 'Бүгдийг устгах',
          onAction: app.clearSearches,
        ),
        if (app.recentSearches.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Хайлтын түүх хоосон байна', style: TextStyle(color: AppColors.grey)),
          ),
        for (final s in app.recentSearches)
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(s),
            trailing: IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: () => app.removeSearch(s),
            ),
            onTap: () => _search(s),
          ),
        const SectionHeader(title: 'Түгээмэл хайлт'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _popular
                .map((p) => ActionChip(
                      avatar: const Icon(Icons.trending_up, size: 18, color: AppColors.primary),
                      label: Text(p),
                      onPressed: () => _search(p),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _results() {
    final q = _query.trim().toLowerCase();
    final foundFoods = foods
        .where((f) =>
            f.name.toLowerCase().contains(q) ||
            f.category.label.toLowerCase().contains(q) ||
            f.ingredients.any((i) => i.toLowerCase().contains(q)))
        .toList();

    if (foundFoods.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'Олдсонгүй',
        message: '"$_query" гэсэн хоол олдсонгүй.\nӨөр үгээр хайж үзнэ үү.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        if (foundFoods.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text('Хоол (${foundFoods.length})',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
          for (final f in foundFoods) FoodTile(food: f),
        ],
      ],
    );
  }
}
