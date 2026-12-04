// Сагсны нэг мөр

import 'food.dart';

class CartItem {
  final Food food;
  int quantity;
  bool selected; // захиалахаар сонгосон эсэх

  CartItem({required this.food, this.quantity = 1, this.selected = true});

  int get total => food.price * quantity;

  // Хоолыг id-аар нь хадгална (хоолны мэдээлэл data/foods.dart-д байгаа)
  Map<String, dynamic> toJson() => {'food': food.id, 'qty': quantity, 'sel': selected};
}
