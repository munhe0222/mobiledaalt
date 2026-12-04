// Хүргэх хаяг

class DeliveryAddress {
  final double lat;
  final double lng;
  final String placeName; // байршлаас олсон хаяг (гудамж, хороолол)
  final String sum;
  final String bag;
  final String building;
  final String entrance;
  final String floor;
  final String door;
  final String doorCode;

  const DeliveryAddress({
    required this.lat,
    required this.lng,
    required this.placeName,
    required this.sum,
    this.bag = '',
    required this.building,
    this.entrance = '',
    this.floor = '',
    required this.door,
    this.doorCode = '',
  });

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lng': lng,
        'placeName': placeName,
        'sum': sum,
        'bag': bag,
        'building': building,
        'entrance': entrance,
        'floor': floor,
        'door': door,
        'doorCode': doorCode,
      };

  factory DeliveryAddress.fromJson(Map<String, dynamic> j) => DeliveryAddress(
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        placeName: j['placeName'] ?? '',
        sum: j['sum'] ?? 'Дархан сум',
        bag: j['bag'] ?? '',
        building: j['building'] ?? '',
        entrance: j['entrance'] ?? '',
        floor: j['floor'] ?? '',
        door: j['door'] ?? '',
        doorCode: j['doorCode'] ?? '',
      );

  // Жишээ: Дархан сум, 14-р баг, 15-р байр, 2-р орц, 5 давхар, 34 тоот
  String get detail {
    final parts = <String>[sum];
    if (bag.isNotEmpty) parts.add(bag);
    parts.add('$building-р байр');
    if (entrance.isNotEmpty) parts.add('$entrance-р орц');
    if (floor.isNotEmpty) parts.add('$floor давхар');
    parts.add('$door тоот');
    if (doorCode.isNotEmpty) parts.add('код $doorCode');
    return parts.join(', ');
  }
}
