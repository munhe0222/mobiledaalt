// Захиалгын загвар

import 'cart_item.dart';

// Захиалгын 4 шат
enum OrderStatus { accepted, preparing, delivering, delivered }

extension OrderStatusName on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.accepted:
        return 'Хүлээн авсан';
      case OrderStatus.preparing:
        return 'Бэлтгэж байна';
      case OrderStatus.delivering:
        return 'Замд явж байна';
      case OrderStatus.delivered:
        return 'Хүргэгдсэн';
    }
  }

  String get description {
    switch (this) {
      case OrderStatus.accepted:
        return 'Ресторан таны захиалгыг хүлээн авлаа';
      case OrderStatus.preparing:
        return 'Тогооч хоолыг тань бэлтгэж байна';
      case OrderStatus.delivering:
        return 'Хүргэгч таны хаяг руу явж байна';
      case OrderStatus.delivered:
        return 'Хоол хүргэгдлээ. Сайхан хооллоорой!';
    }
  }
}

class Order {
  // Шат бүр эхлэх хугацаа (захиалснаас хойш, минутаар)
  static const int preparingAt = 1;
  static const int deliveringAt = 8;
  static const int deliveredAt = 25;

  final int number;
  final DateTime createdAt;
  final List<CartItem> items;
  final int deliveryFee;
  final String address;
  final double lat; // хүргэх цэг
  final double lng;
  final String phone;
  final String note;
  final String payment;

  // Туршилтын (хамгаалалтын) үед явцыг урагшлуулах хугацаа
  Duration skip;

  Order({
    required this.number,
    required this.createdAt,
    required this.items,
    required this.deliveryFee,
    required this.address,
    required this.lat,
    required this.lng,
    required this.phone,
    required this.note,
    required this.payment,
    this.skip = Duration.zero,
  });

  int get foodTotal {
    int sum = 0;
    for (final item in items) {
      sum += item.total;
    }
    return sum;
  }

  int get total => foodTotal + deliveryFee;

  // Захиалснаас хойш өнгөрсөн хугацаа
  Duration get elapsed => DateTime.now().difference(createdAt) + skip;

  DateTime get eta => createdAt.add(const Duration(minutes: deliveredAt));

  // Хүргэгдэхэд үлдсэн хугацаа
  Duration get remaining {
    final left = const Duration(minutes: deliveredAt) - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  // Өнгөрсөн хугацаанаас хамаарч төлөв өөрчлөгдөнө
  OrderStatus get status {
    final minutes = elapsed.inSeconds / 60;
    if (minutes < preparingAt) return OrderStatus.accepted;
    if (minutes < deliveringAt) return OrderStatus.preparing;
    if (minutes < deliveredAt) return OrderStatus.delivering;
    return OrderStatus.delivered;
  }

  bool get isActive => status != OrderStatus.delivered;

  // Хүргэгч замын хэдэн хувийг туулсан (0..1)
  double get deliveryProgress {
    final s = elapsed.inSeconds / 60;
    if (s <= deliveringAt) return 0;
    if (s >= deliveredAt) return 1;
    return (s - deliveringAt) / (deliveredAt - deliveringAt);
  }

  // Дараагийн шат руу шууд шилжүүлэх (туршилтад)
  void skipToNextStep() {
    final minutes = elapsed.inSeconds / 60;
    final next = [preparingAt, deliveringAt, deliveredAt].firstWhere((m) => m > minutes, orElse: () => deliveredAt);
    skip += Duration(seconds: ((next - minutes) * 60).ceil());
  }

  Map<String, dynamic> toJson() => {
        'number': number,
        'createdAt': createdAt.toIso8601String(),
        'items': items.map((i) => i.toJson()).toList(),
        'deliveryFee': deliveryFee,
        'address': address,
        'lat': lat,
        'lng': lng,
        'phone': phone,
        'note': note,
        'payment': payment,
        'skip': skip.inSeconds,
      };
}
