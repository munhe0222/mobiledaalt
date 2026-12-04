// Байршилтай холбоотой бүх ажлыг энд хийнэ:
// GPS-ээр байршил авах, координатыг хаяг болгох, зай болон хүргэлтийн үнэ бодох.

import 'dart:async';
import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class LocationResult {
  final double? lat;
  final double? lng;
  final double? accuracy; // метрээр
  final String? error;

  const LocationResult({this.lat, this.lng, this.accuracy, this.error});

  bool get ok => error == null;
}

class LocationService {
  // Дархан сумын хил (ойролцоогоор). Хүргэлт зөвхөн Дархан сумын дотор.
  static const double minLat = 49.40;
  static const double maxLat = 49.58;
  static const double minLng = 105.82;
  static const double maxLng = 106.08;

  // Дархан хотын төв
  static const double centerLat = 49.4867;
  static const double centerLng = 105.9450;

  static const List<String> sums = ['Дархан сум'];

  static bool insideAimag(double lat, double lng) {
    return lat >= minLat && lat <= maxLat && lng >= minLng && lng <= maxLng;
  }

  static double distanceFromCenterKm(double lat, double lng) {
    return Geolocator.distanceBetween(centerLat, centerLng, lat, lng) / 1000;
  }

  // Хүргэлтийн үнэ: Дархан сумын хаана ч хүргэсэн ижил 3,000₮
  static const int deliveryFee = 3000;

  static int feeForKm(double km) => deliveryFee;

  // Утасны GPS-ээр одоогийн байршил авах
  static Future<LocationResult> getCurrentLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const LocationResult(error: 'Утасныхаа байршил (GPS)-ийг асаана уу');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult(error: 'Байршил ашиглах зөвшөөрөл өгөөгүй байна');
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(error: 'Байршлын зөвшөөрлийг тохиргооноос нээнэ үү');
      }

      // GPS анх асахдаа нарийвчлал муу байдаг тул хэдэн секундийн турш
      // байршлыг дахин дахин уншиж, хамгийн нарийвчлалтайг нь авна.
      final best = await _bestPosition();
      if (best == null) {
        return const LocationResult(error: 'Байршил тодорхойлоход хугацаа хэтэрлээ. Газрын зураг дээр сонгоно уу');
      }
      return LocationResult(lat: best.latitude, lng: best.longitude, accuracy: best.accuracy);
    } on TimeoutException {
      return const LocationResult(error: 'Байршил тодорхойлоход хугацаа хэтэрлээ. Газрын зураг дээр сонгоно уу');
    } catch (e) {
      return const LocationResult(error: 'Байршил олдсонгүй. Газрын зураг дээр сонгоно уу');
    }
  }

  // Хамгийн ихдээ 12 секунд байршил цуглуулна. ±20 м-ээс нарийн байршил олдвол шууд зогсоно.
  static Future<Position?> _bestPosition() async {
    Position? best;
    final done = Completer<void>();
    late final StreamSubscription<Position> sub;
    sub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.best, distanceFilter: 0),
    ).listen(
      (p) {
        if (best == null || p.accuracy < best!.accuracy) best = p;
        if (p.accuracy <= 20 && !done.isCompleted) done.complete();
      },
      onError: (_) {
        if (!done.isCompleted) done.complete();
      },
    );
    await done.future.timeout(const Duration(seconds: 12), onTimeout: () {});
    await sub.cancel();

    // Урсгалаас юу ч ирээгүй бол нэг удаа шууд асууна
    if (best == null) {
      try {
        best = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.best, timeLimit: Duration(seconds: 10)),
        );
      } catch (_) {}
    }
    return best;
  }

  // Координатыг хаяг болгох: эхлээд OpenStreetMap (монгол нэрээр, байр/гудамжны
  // түвшинд), олдохгүй бол Esri.
  static Future<String> addressFromLatLng(double lat, double lng) async {
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=jsonv2&zoom=18'
          '&addressdetails=1&namedetails=1&accept-language=mn&lat=$lat&lon=$lng');
      final res = await http.get(url).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        final a = (data['address'] ?? {}) as Map;
        final parts = <String>[];
        void add(Object? v) {
          final t = (v ?? '').toString().trim();
          if (t.isNotEmpty && !parts.contains(t)) parts.add(t);
        }

        // Хороолол, гудамж, байрны дугаар, байгууллагын нэр
        add(a['suburb'] ?? a['quarter'] ?? a['neighbourhood'] ?? a['residential']);
        add(a['road']);
        if (a['house_number'] != null) add('${a['house_number']}-р байр');
        add(data['name'] ?? a['amenity'] ?? a['shop'] ?? a['building']);
        if (parts.isNotEmpty) return parts.join(', ');
      }
    } catch (_) {}

    try {
      final url = Uri.parse(
          'https://geocode.arcgis.com/arcgis/rest/services/World/GeocodeServer/reverseGeocode?f=json&location=$lng,$lat');
      final res = await http.get(url).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        final a = data['address'];
        if (a != null) {
          final parts = <String>[];
          for (final key in ['Neighborhood', 'Address', 'PlaceName']) {
            final v = (a[key] ?? '').toString();
            if (v.isNotEmpty && !parts.contains(v)) parts.add(v);
          }
          if (parts.isNotEmpty) return parts.join(', ');
        }
      }
    } catch (_) {}

    return 'Сонгосон байршил (${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)})';
  }
}
