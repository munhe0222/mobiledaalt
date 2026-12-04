// 11. Хүргэх хаяг сонгох дэлгэц (газрын зураг + GPS)
// Хүргэлт зөвхөн Дархан сумын нутаг дэвсгэрт хийгдэнэ.

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/delivery_address.dart';
import '../services/location_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/google_maps.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  static const LatLng _center = LatLng(LocationService.centerLat, LocationService.centerLng);

  final _mapController = MapController();
  final _bag = TextEditingController();
  final _building = TextEditingController();
  final _entrance = TextEditingController();
  final _floor = TextEditingController();
  final _door = TextEditingController();
  final _code = TextEditingController();

  LatLng? _point;
  double? _accuracy;
  String _placeName = '';
  String _status = '';
  String _sum = LocationService.sums.first;
  bool _locating = false;
  bool _satellite = false;

  @override
  void initState() {
    super.initState();
    final a = app.address;
    if (a != null) {
      // Өмнө хадгалсан хаягийг бөглөнө
      _point = LatLng(a.lat, a.lng);
      _placeName = a.placeName;
      _sum = a.sum;
      _bag.text = a.bag;
      _building.text = a.building;
      _entrance.text = a.entrance;
      _floor.text = a.floor;
      _door.text = a.door;
      _code.text = a.doorCode;
      _status = 'Хадгалсан хаяг';
    } else {
      // Анх нээхэд байршлыг автоматаар тодорхойлно
      WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
    }
  }

  @override
  void dispose() {
    _bag.dispose();
    _building.dispose();
    _entrance.dispose();
    _floor.dispose();
    _door.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _status = 'Байршил тодорхойлж байна...';
    });
    final result = await LocationService.getCurrentLocation();
    if (!mounted) return;
    if (!result.ok) {
      setState(() {
        _locating = false;
        _status = result.error!;
      });
      return;
    }
    if (!LocationService.insideAimag(result.lat!, result.lng!)) {
      setState(() {
        _locating = false;
        _status = 'Таны байршил Дархан сумаас гадна байна. Газрын зураг дээр хүргэх газраа сонгоно уу.';
      });
      return;
    }
    _accuracy = result.accuracy;
    _setPoint(LatLng(result.lat!, result.lng!), 'GPS');
    _mapController.move(_point!, 17);
    if ((result.accuracy ?? 0) > 50 && mounted) {
      showMessage(context, 'Байршлын нарийвчлал ±${result.accuracy!.round()} м. Газрын зураг дээр яг байраа дарж засна уу.');
    }
    setState(() => _locating = false);
  }

  // Газрын зураг дээр дарах эсвэл GPS-ээр олсон цэгийг тохируулна
  Future<void> _setPoint(LatLng p, String source) async {
    if (!LocationService.insideAimag(p.latitude, p.longitude)) {
      showMessage(context, 'Уучлаарай, Дархан сумаас гадна хүргэхгүй');
      return;
    }
    if (source != 'GPS') _accuracy = null;
    setState(() {
      _point = p;
      _placeName = 'Хаяг хайж байна...';
      _status = source == 'GPS'
          ? '📡 GPS-ээр тодорхойлсон${_accuracy == null ? '' : ' · ±${_accuracy!.round()} м'}'
          : '👆 Газрын зураг дээр сонгосон';
    });
    final name = await LocationService.addressFromLatLng(p.latitude, p.longitude);
    if (!mounted) return;
    setState(() => _placeName = name);
  }

  void _save() {
    if (_point == null) {
      showMessage(context, 'Газрын зураг дээр байршлаа сонгоно уу');
      return;
    }
    if (_building.text.trim().isEmpty || _door.text.trim().isEmpty) {
      showMessage(context, 'Байр болон тоотоо бичнэ үү');
      return;
    }
    app.setAddress(DeliveryAddress(
      lat: _point!.latitude,
      lng: _point!.longitude,
      placeName: _placeName,
      sum: _sum,
      bag: _bag.text.trim(),
      building: _building.text.trim(),
      entrance: _entrance.text.trim(),
      floor: _floor.text.trim(),
      door: _door.text.trim(),
      doorCode: _code.text.trim(),
    ));
    showMessage(context, 'Хүргэх хаяг хадгалагдлаа');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = _point;
    final km = p == null ? null : LocationService.distanceFromCenterKm(p.latitude, p.longitude);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Хүргэх хаяг'),
        actions: [
          IconButton(
            tooltip: _satellite ? 'Энгийн зураг' : 'Хиймэл дагуул',
            onPressed: () => setState(() => _satellite = !_satellite),
            icon: Icon(_satellite ? Icons.map_outlined : Icons.satellite_alt_outlined),
          ),
        ],
      ),
      body: ListView(
        children: [
          // ---- Газрын зураг ----
          SizedBox(
            height: 320,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: p ?? _center,
                    initialZoom: p == null ? 13 : 16,
                    minZoom: 11,
                    maxZoom: 18,
                    cameraConstraint: CameraConstraint.contain(
                      bounds: LatLngBounds(
                        const LatLng(LocationService.minLat, LocationService.minLng),
                        const LatLng(LocationService.maxLat, LocationService.maxLng),
                      ),
                    ),
                    onTap: (tapPosition, point) => _setPoint(point, 'tap'),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: _satellite
                          ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                          : 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
                      fallbackUrl: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'mn.hoolgo.app',
                    ),
                    // GPS-ийн нарийвчлалын хүрээ
                    CircleLayer(
                      circles: [
                        if (p != null && _accuracy != null)
                          CircleMarker(
                            point: p,
                            radius: _accuracy!,
                            useRadiusInMeter: true,
                            color: const Color(0x261E88E5),
                            borderColor: const Color(0xFF1E88E5),
                            borderStrokeWidth: 1,
                          ),
                      ],
                    ),
                    // Сумын хил
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: const [
                            LatLng(LocationService.minLat, LocationService.minLng),
                            LatLng(LocationService.minLat, LocationService.maxLng),
                            LatLng(LocationService.maxLat, LocationService.maxLng),
                            LatLng(LocationService.maxLat, LocationService.minLng),
                            LatLng(LocationService.minLat, LocationService.minLng),
                          ],
                          color: AppColors.primary,
                          strokeWidth: 2,
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        // Миний сонгосон цэг
                        if (p != null)
                          Marker(
                            point: p,
                            width: 50,
                            height: 50,
                            alignment: Alignment.topCenter,
                            child: const Icon(Icons.location_on, size: 50, color: AppColors.primary),
                          ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: FloatingActionButton.small(
                    heroTag: 'locate',
                    backgroundColor: Colors.white,
                    onPressed: _locating ? null : _locate,
                    child: _locating
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.my_location, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          // ---- Хүргэлтийн бүсийн тайлбар ----
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              spacing: 14,
              children: [
                _Legend(color: AppColors.primary, text: 'Дархан сумын хил · хаана ч хүргэлт 3,000₮'),
              ],
            ),
          ),
          // ---- Сонгосон байршил ----
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(radius: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Сонгосон байршил', style: TextStyle(fontSize: 12, color: AppColors.grey)),
                const SizedBox(height: 4),
                Text(_placeName.isEmpty ? 'Газрын зураг дээр дарж сонгоно уу' : _placeName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                if (_status.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(_status, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                ],
                if (p != null) ...[
                  const SizedBox(height: 2),
                  Text('${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}',
                      style: const TextStyle(fontSize: 11, color: AppColors.grey)),
                ],
                // GPS нарийвчлал муу үед засах зааварчилгаа
                if (_accuracy != null && _accuracy! > 50) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4E0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.touch_app_outlined, size: 18, color: AppColors.orange),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'GPS нарийвчлал бага байна. Хиймэл дагуулын зураг руу шилжиж, байрныхаа дээр дарж яг байрлалаа сонгоно уу.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (p != null) ...[
                  const SizedBox(height: 8),
                  GoogleMapsButton(
                    label: 'Google Maps дээр шалгах',
                    onPressed: () => openInGoogleMaps(context, p.latitude, p.longitude),
                  ),
                ],
                if (km != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '🛵 Хүргэлтийн төлбөр ${mnt(LocationService.deliveryFee)}',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
          // ---- Хаягийн дэлгэрэнгүй ----
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(radius: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Хаягийн дэлгэрэнгүй', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                // Хүргэлт зөвхөн Дархан сумд тул сумыг өөрчлөхгүй
                const InputDecorator(
                  decoration: InputDecoration(labelText: 'Сум', border: OutlineInputBorder(), isDense: true),
                  child: Text('Дархан сум (Дархан-Уул аймаг)'),
                ),
                const SizedBox(height: 10),
                _field(_bag, 'Баг, хороолол', 'Жишээ: 14-р баг, Шинэ Дархан'),
                Row(children: [
                  Expanded(child: _field(_building, 'Байр *', '15')),
                  const SizedBox(width: 10),
                  Expanded(child: _field(_entrance, 'Орц', '2')),
                ]),
                Row(children: [
                  Expanded(child: _field(_floor, 'Давхар', '5')),
                  const SizedBox(width: 10),
                  Expanded(child: _field(_door, 'Тоот *', '34')),
                ]),
                _field(_code, 'Орцны код (заавал биш)', '1234#'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: SizedBox(
              height: 52,
              child: FilledButton(onPressed: _save, child: const Text('Хаяг хадгалах')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;

  const _Legend({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
