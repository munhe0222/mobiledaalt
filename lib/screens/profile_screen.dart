// 13. Профайл дэлгэц

import 'package:flutter/material.dart';

import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/logo.dart';
import '../widgets/terms.dart';
import 'address_screen.dart';
import 'edit_profile_screen.dart';
import 'order_history_screen.dart';
import 'splash_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Гарах'),
        content: const Text('Бүртгэлээсээ гарахдаа итгэлтэй байна уу?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Болих')),
          FilledButton(
            onPressed: () {
              app.logout();
              Navigator.of(ctx).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const SplashScreen()),
                (route) => false,
              );
            },
            child: const Text('Гарах'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final user = app.currentUser;
        if (user == null) return const SizedBox();
        final lastOrder = app.orders.isEmpty ? null : app.orders.first;

        return Scaffold(
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              // ---- Толгой ----
              Container(
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 42),
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Профайл', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        ),
                        IconButton(
                          tooltip: 'Засах',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                          ),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: AppColors.primaryLight,
                          child: Text(
                            user.name.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(user.phone, style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                              Text(user.email, style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // ---- Статистик ----
              Transform.translate(
                offset: const Offset(0, -30),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: cardDecoration(),
                  child: Row(
                    children: [
                      _Stat(value: '${app.orders.length}', label: 'Захиалга'),
                      _Stat(value: mnt(app.totalSpent), label: 'Зарцуулсан'),
                      _Stat(
                          value: '${app.favoriteFoods.length}',
                          label: 'Таалагдсан'),
                    ],
                  ),
                ),
              ),
              // ---- Сүүлийн захиалга ----
              if (lastOrder != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.primaryLight,
                        child: Icon(Icons.delivery_dining, color: AppColors.primary),
                      ),
                      title: Text('Сүүлийн захиалга #${lastOrder.number}'),
                      subtitle: Text('${formatDate(lastOrder.createdAt)} · ${mnt(lastOrder.total)}'),
                      trailing: Chip(label: Text(lastOrder.status.label, style: const TextStyle(fontSize: 11))),
                      onTap: () => Navigator.push(
                          context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen())),
                    ),
                  ),
                ),
              // ---- Цэс ----
              _MenuGroup(
                title: 'Миний бүртгэл',
                children: [
                  _MenuItem(
                    icon: Icons.person_outline,
                    title: 'Хувийн мэдээлэл',
                    subtitle: 'Нэр, имэйл, нууц үг солих',
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => const EditProfileScreen())),
                  ),
                  _MenuItem(
                    icon: Icons.location_on_outlined,
                    title: 'Хүргэх хаяг',
                    subtitle: app.address == null ? 'Хаяг сонгоогүй' : app.address!.detail,
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => const AddressScreen())),
                  ),
                  _MenuItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'Захиалгын түүх',
                    subtitle: '${app.orders.length} захиалга',
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen())),
                  ),
                  _MenuItem(
                    icon: Icons.favorite_border,
                    title: 'Таалагдсан',
                    subtitle: '${app.favoriteFoods.length} хоол',
                    onTap: () => app.setTab(2),
                  ),
                ],
              ),
              _MenuGroup(
                title: 'Бусад',
                children: [
                  _MenuItem(
                    icon: Icons.description_outlined,
                    title: 'Үйлчилгээний нөхцөл',
                    subtitle: 'Захиалга, хүргэлт, төлбөрийн журам',
                    onTap: () => showTerms(context),
                  ),
                  _MenuItem(
                    icon: Icons.info_outline,
                    title: 'Аппын тухай',
                    subtitle: 'ХоолГо 1.0.0',
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'ХоолГо',
                      applicationVersion: '1.0.0',
                      applicationIcon: const LogoMark(size: 48),
                      children: const [
                        Text('Дархан хотын хоол захиалгын апп.\nБие даалтын ажил: Г.Мөнх-Эрдэнэ'),
                      ],
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.logout,
                    title: 'Гарах',
                    color: AppColors.primary,
                    onTap: () => _logout(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
        ],
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _MenuGroup({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final VoidCallback onTap;

  const _MenuItem({required this.icon, required this.title, this.subtitle, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color ?? AppColors.primary, size: 20),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
