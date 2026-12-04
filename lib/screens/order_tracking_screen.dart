// 16. Захиалга хянах дэлгэц
// Захиалгын 4 шат (хүлээн авсан → бэлтгэж байна → замд → хүргэгдсэн),
// үлдсэн хугацаа, газрын зураг дээр хүргэгч ресторанаас таны хаяг руу хөдөлж явна.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/google_maps.dart';
import '../widgets/logo.dart';

class OrderTrackingScreen extends StatefulWidget {
  final Order order;

  const OrderTrackingScreen({super.key, required this.order});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  // Хоол бэлтгэдэг гал тогооны байршил (Дархан, хотын төв)
  static const LatLng _kitchen = LatLng(49.4790, 105.9580);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Секунд тутамд шинэчилж, хүргэгчийг хөдөлгөнө
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Order get order => widget.order;

  LatLng get _home => LatLng(order.lat, order.lng);

  // Хүргэгчийн одоогийн байршил: гал тогоо, гэрийн хоорондох шулуун дээр
  LatLng get _courier {
    final t = order.deliveryProgress;
    return LatLng(
      _kitchen.latitude + (_home.latitude - _kitchen.latitude) * t,
      _kitchen.longitude + (_home.longitude - _kitchen.longitude) * t,
    );
  }

  Color _color(OrderStatus s) {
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

  IconData _icon(OrderStatus s) {
    switch (s) {
      case OrderStatus.accepted:
        return Icons.receipt_long;
      case OrderStatus.preparing:
        return Icons.soup_kitchen;
      case OrderStatus.delivering:
        return Icons.delivery_dining;
      case OrderStatus.delivered:
        return Icons.home_rounded;
    }
  }

  // Шат бүр эхлэх цаг
  DateTime _stepTime(OrderStatus s) {
    const minutes = [0, Order.preparingAt, Order.deliveringAt, Order.deliveredAt];
    return order.createdAt.add(Duration(minutes: minutes[s.index])).subtract(order.skip);
  }

  @override
  Widget build(BuildContext context) {
    final status = order.status;
    final left = order.remaining;
    final color = _color(status);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        // Захиалгын шат цаг хугацаагаар автоматаар солигдоно.
        // Хамгаалалтын үед хүлээхгүйн тулд гарчиг дээр удаан дарвал дараагийн шат руу шилжинэ
        // (хэрэглэгчид харагдах товч байхгүй).
        title: GestureDetector(
          onLongPress: order.isActive ? () => app.skipOrderStep(order) : null,
          child: Text('Захиалга #${order.number}'),
        ),
      ),
      body: ListView(
        children: [
          // ---- Газрын зураг ----
          SizedBox(
            height: 280,
            child: FlutterMap(
              options: MapOptions(
                initialCameraFit: CameraFit.bounds(
                  bounds: LatLngBounds(_kitchen, _home),
                  padding: const EdgeInsets.all(60),
                  maxZoom: 16,
                ),
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
                  fallbackUrl: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'mn.hoolgo.app',
                ),
                PolylineLayer(
                  polylines: [
                    // Туулах зам (саарал), туулсан зам (улбар шар)
                    Polyline(points: [_kitchen, _home], color: const Color(0x88757575), strokeWidth: 4),
                    if (status.index >= OrderStatus.delivering.index)
                      Polyline(points: [_kitchen, _courier], color: AppColors.primary, strokeWidth: 5),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _kitchen,
                      width: 40,
                      height: 40,
                      child: const _MapPin(icon: Icons.storefront, color: AppColors.text),
                    ),
                    Marker(
                      point: _home,
                      width: 40,
                      height: 40,
                      child: const _MapPin(icon: Icons.home_rounded, color: AppColors.green),
                    ),
                    if (status == OrderStatus.delivering)
                      Marker(
                        point: _courier,
                        width: 46,
                        height: 46,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                          child: const LogoMark(size: 42),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // ---- Төлөв, үлдсэн хугацаа ----
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            padding: const EdgeInsets.all(16),
            decoration: cardDecoration(),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
                  child: Icon(_icon(status), color: color, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(status.label, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: color)),
                      const SizedBox(height: 2),
                      Text(status.description, style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                    ],
                  ),
                ),
                if (order.isActive)
                  Column(
                    children: [
                      Text('${left.inMinutes + (left.inSeconds % 60 > 0 ? 1 : 0)}',
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.primary)),
                      const Text('мин', style: TextStyle(fontSize: 12, color: AppColors.grey)),
                    ],
                  ),
              ],
            ),
          ),

          // ---- Явцын шатууд ----
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            decoration: cardDecoration(),
            child: Column(
              children: [
                for (final s in OrderStatus.values)
                  _Step(
                    icon: _icon(s),
                    title: s.label,
                    time: s.index <= status.index
                        ? '${twoDigits(_stepTime(s).hour)}:${twoDigits(_stepTime(s).minute)}'
                        : (s == OrderStatus.delivered
                            ? '~${twoDigits(_stepTime(s).hour)}:${twoDigits(_stepTime(s).minute)}'
                            : ''),
                    done: s.index < status.index || status == OrderStatus.delivered,
                    current: s == status && status != OrderStatus.delivered,
                    color: _color(s),
                    last: s == OrderStatus.delivered,
                  ),
              ],
            ),
          ),

          // ---- Хүргэгч ----
          if (status.index >= OrderStatus.delivering.index)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(12),
              decoration: cardDecoration(),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(Icons.person, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Хүргэгч: Бат-Эрдэнэ', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 2),
                        Text('Скүүтер · ⭐ 4.9', style: TextStyle(color: AppColors.grey, fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => showMessage(context, 'Хүргэгч рүү залгаж байна...'),
                    icon: const Icon(Icons.phone, color: AppColors.primary),
                  ),
                ],
              ),
            ),

          // ---- Захиалгын мэдээлэл ----
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Захиалгын мэдээлэл', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final item in order.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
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
                const Divider(height: 18),
                Row(
                  children: [
                    Expanded(child: Text('Нийт · ${order.payment}', style: const TextStyle(fontWeight: FontWeight.bold))),
                    Text(mnt(order.total),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('📍 ${order.address}', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: GoogleMapsButton(
                    label: 'Хүргэлтийн замыг Google Maps-аар харах',
                    onPressed: () => openDirectionsInGoogleMaps(
                        context, _kitchen.latitude, _kitchen.longitude, order.lat, order.lng),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _MapPin({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2.5),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6)],
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

// Явцын нэг мөр: дугуй тэмдэг + босоо зураас
class _Step extends StatelessWidget {
  final IconData icon;
  final String title;
  final String time;
  final bool done;
  final bool current;
  final Color color;
  final bool last;

  const _Step({
    required this.icon,
    required this.title,
    required this.time,
    required this.done,
    required this.current,
    required this.color,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final active = done || current;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: active ? color : const Color(0xFFEDEDED),
                  shape: BoxShape.circle,
                ),
                child: Icon(done ? Icons.check : icon, size: 17, color: active ? Colors.white : AppColors.grey),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: done ? color : const Color(0xFFE0E0E0),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 5, bottom: last ? 8 : 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: current ? FontWeight.bold : FontWeight.w500,
                        color: active ? AppColors.text : AppColors.grey,
                      ),
                    ),
                  ),
                  Text(time, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
