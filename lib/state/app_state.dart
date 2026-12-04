// Аппын бүх төлөвийг (хэрэглэгч, сагс, таалагдсан, захиалга, хаяг) нэг дор хадгална.
// ChangeNotifier ашиглаж байгаа тул өөрчлөгдөх бүрт ListenableBuilder-ууд дахин зурагдана.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/foods.dart';
import '../models/cart_item.dart';
import '../models/delivery_address.dart';
import '../models/food.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../services/location_service.dart';

class AppState extends ChangeNotifier {
  // Туршилтын бүртгэл (хамгаалалтын үед шууд нэвтрэхэд)
  final List<AppUser> _users = [
    AppUser(name: 'Мөнх-Эрдэнэ', phone: '99112233', email: 'munkherdene@gmail.com', password: '123456'),
  ];

  AppUser? currentUser;
  final List<CartItem> cart = [];
  final Set<int> favoriteFoods = {};
  final List<String> recentSearches = [];
  final List<Order> orders = [];
  DeliveryAddress? address;

  // Доод цэсний идэвхтэй таб (0 нүүр, 1 хайх, 2 таалагдсан, 3 сагс, 4 профайл)
  int tabIndex = 0;

  void setTab(int index) {
    tabIndex = index;
    notifyListeners();
  }

  // ---------- Төхөөрөмж дээр хадгалах ----------
  // Бүртгэл, нэвтэрсэн хэрэглэгч, хаягийг хадгалдаг тул апп (хуудас) дахин
  // нээхэд устахгүй.

  static const _kUsers = 'users';
  static const _kCurrent = 'current_user';
  static const _kAddress = 'address';

  SharedPreferences? _prefs;

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final saved = _prefs!.getString(_kUsers);
      if (saved != null) {
        for (final j in jsonDecode(saved) as List) {
          final u = AppUser.fromJson(Map<String, dynamic>.from(j));
          if (_findByPhone(u.phone) == null) _users.add(u);
        }
      }
      final phone = _prefs!.getString(_kCurrent);
      if (phone != null) currentUser = _findByPhone(phone);
      if (currentUser != null) _loadUserData(currentUser!);
      final addr = _prefs!.getString(_kAddress);
      if (addr != null) address = DeliveryAddress.fromJson(Map<String, dynamic>.from(jsonDecode(addr)));
    } catch (_) {
      // Хадгалсан өгөгдөл эвдэрсэн бол үл тооно
    }
  }

  void _saveUsers() {
    _prefs?.setString(_kUsers, jsonEncode(_users.map((u) => u.toJson()).toList()));
    final u = currentUser;
    if (u == null) {
      _prefs?.remove(_kCurrent);
    } else {
      _prefs?.setString(_kCurrent, u.phone);
    }
  }

  // Хэрэглэгч бүрийн сагс, таалагдсан хоол, хайлт, захиалгыг тусад нь хадгална
  String _dataKey(AppUser u) => 'data_${u.phone}';

  void _saveUserData() {
    final u = currentUser;
    if (u == null || _prefs == null) return;
    _prefs!.setString(
      _dataKey(u),
      jsonEncode({
        'cart': cart.map((i) => i.toJson()).toList(),
        'favorites': favoriteFoods.toList(),
        'searches': recentSearches,
        'orders': orders.map((o) => o.toJson()).toList(),
      }),
    );
  }

  void _clearUserData() {
    cart.clear();
    favoriteFoods.clear();
    recentSearches.clear();
    orders.clear();
  }

  // Хадгалсан хоолны id-аас хоолыг олно (цэснээс хасагдсан бол null)
  Food? _food(Object? id) {
    for (final f in foods) {
      if (f.id == id) return f;
    }
    return null;
  }

  void _loadUserData(AppUser u) {
    _clearUserData();
    try {
      final saved = _prefs?.getString(_dataKey(u));
      if (saved == null) return;
      final data = Map<String, dynamic>.from(jsonDecode(saved));
      for (final j in (data['cart'] ?? []) as List) {
        final f = _food(j['food']);
        if (f != null) cart.add(CartItem(food: f, quantity: j['qty'] ?? 1, selected: j['sel'] ?? true));
      }
      for (final id in (data['favorites'] ?? []) as List) {
        favoriteFoods.add(id as int);
      }
      for (final s in (data['searches'] ?? []) as List) {
        recentSearches.add(s.toString());
      }
      for (final j in (data['orders'] ?? []) as List) {
        final items = <CartItem>[];
        for (final i in (j['items'] ?? []) as List) {
          final f = _food(i['food']);
          if (f != null) items.add(CartItem(food: f, quantity: i['qty'] ?? 1));
        }
        orders.add(Order(
          number: j['number'],
          createdAt: DateTime.parse(j['createdAt']),
          items: items,
          deliveryFee: j['deliveryFee'] ?? LocationService.deliveryFee,
          address: j['address'] ?? '',
          lat: (j['lat'] as num?)?.toDouble() ?? LocationService.centerLat,
          lng: (j['lng'] as num?)?.toDouble() ?? LocationService.centerLng,
          phone: j['phone'] ?? '',
          note: j['note'] ?? '',
          payment: j['payment'] ?? '',
          skip: Duration(seconds: j['skip'] ?? 0),
        ));
      }
    } catch (_) {
      // Хадгалсан өгөгдөл эвдэрсэн бол хоосноор эхэлнэ
    }
  }

  // Төлөв өөрчлөгдөх бүрт (сагс, захиалга, таалагдсан...) автоматаар хадгална
  @override
  void notifyListeners() {
    _saveUserData();
    super.notifyListeners();
  }

  // ---------- Бүртгэл, нэвтрэх ----------

  AppUser? _findByPhone(String phone) {
    for (final u in _users) {
      if (u.phone == phone) return u;
    }
    return null;
  }

  bool phoneTaken(String phone) => _findByPhone(phone.trim()) != null;

  bool emailTaken(String email) {
    final e = email.trim().toLowerCase();
    return _users.any((u) => u.email.toLowerCase() == e);
  }

  // Амжилттай бол null, алдаатай бол алдааны текст буцаана.
  // Нэг утас, нэг имэйлээр зөвхөн нэг удаа бүртгүүлнэ.
  String? register(String name, String phone, String email, String password) {
    if (phoneTaken(phone)) {
      return 'Энэ утасны дугаар бүртгэлтэй байна. Нэвтэрч орно уу.';
    }
    if (emailTaken(email)) {
      return 'Энэ имэйл бүртгэлтэй байна. Нэвтэрч орно уу.';
    }
    final user = AppUser(name: name, phone: phone, email: email.trim(), password: password);
    _users.add(user);
    currentUser = user;
    _clearUserData();
    _saveUsers();
    notifyListeners();
    return null;
  }

  String? login(String phoneOrEmail, String password) {
    final key = phoneOrEmail.trim().toLowerCase();
    for (final u in _users) {
      if ((u.phone == key || u.email.toLowerCase() == key) && u.password == password) {
        currentUser = u;
        tabIndex = 0;
        _loadUserData(u);
        _saveUsers();
        notifyListeners();
        return null;
      }
    }
    if (!_users.any((u) => u.phone == key || u.email.toLowerCase() == key)) {
      return 'Энэ утас (имэйл)-аар бүртгэл олдсонгүй. Эхлээд бүртгүүлнэ үү.';
    }
    return 'Нууц үг буруу байна';
  }

  void logout() {
    _saveUserData();
    currentUser = null;
    _clearUserData();
    tabIndex = 0;
    _saveUsers();
    notifyListeners();
  }

  String? updateProfile(String name, String email, String oldPassword, String newPassword) {
    final user = currentUser;
    if (user == null) return 'Нэвтрээгүй байна';
    if (newPassword.isNotEmpty) {
      if (oldPassword != user.password) return 'Одоогийн нууц үг буруу байна';
      if (newPassword.length < 6) return 'Шинэ нууц үг 6-аас дээш тэмдэгттэй байна';
      user.password = newPassword;
    }
    if (email.trim().toLowerCase() != user.email.toLowerCase() && emailTaken(email)) {
      return 'Энэ имэйлийг өөр хэрэглэгч ашиглаж байна';
    }
    user.name = name;
    user.email = email.trim();
    _saveUsers();
    notifyListeners();
    return null;
  }

  // ---------- Хоол ----------

  Food foodById(int id) => foods.firstWhere((f) => f.id == id);

  List<Food> foodsIn(FoodCategory category) => foods.where((f) => f.category == category).toList();

  // Өмнө захиалсан хоолнууд (давхардалгүй, сүүлд захиалсан нь эхэнд)
  List<Food> get orderedBefore {
    final list = <Food>[];
    for (final o in orders) {
      for (final item in o.items) {
        if (!list.any((f) => f.id == item.food.id)) list.add(item.food);
      }
    }
    return list;
  }

  // ---------- Таалагдсан ----------

  bool isFavoriteFood(int id) => favoriteFoods.contains(id);

  void toggleFavoriteFood(int id) {
    if (!favoriteFoods.remove(id)) favoriteFoods.add(id);
    notifyListeners();
  }

  // ---------- Хайлт ----------

  void addSearch(String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    recentSearches.remove(t);
    recentSearches.insert(0, t);
    if (recentSearches.length > 8) recentSearches.removeLast();
    notifyListeners();
  }

  void removeSearch(String text) {
    recentSearches.remove(text);
    notifyListeners();
  }

  void clearSearches() {
    recentSearches.clear();
    notifyListeners();
  }

  // ---------- Сагс ----------

  int get cartCount {
    int count = 0;
    for (final item in cart) {
      count += item.quantity;
    }
    return count;
  }

  List<CartItem> get selectedItems => cart.where((i) => i.selected).toList();

  int get selectedCount {
    int count = 0;
    for (final item in selectedItems) {
      count += item.quantity;
    }
    return count;
  }

  int get selectedTotal {
    int sum = 0;
    for (final item in selectedItems) {
      sum += item.total;
    }
    return sum;
  }

  bool get allSelected => cart.isNotEmpty && cart.every((i) => i.selected);

  void addToCart(Food food, {int quantity = 1}) {
    for (final item in cart) {
      if (item.food.id == food.id) {
        item.quantity += quantity;
        item.selected = true;
        notifyListeners();
        return;
      }
    }
    cart.add(CartItem(food: food, quantity: quantity));
    notifyListeners();
  }

  void changeQuantity(CartItem item, int delta) {
    item.quantity += delta;
    if (item.quantity <= 0) cart.remove(item);
    notifyListeners();
  }

  void removeFromCart(CartItem item) {
    cart.remove(item);
    notifyListeners();
  }

  void toggleSelected(CartItem item) {
    item.selected = !item.selected;
    notifyListeners();
  }

  void selectAll(bool value) {
    for (final item in cart) {
      item.selected = value;
    }
    notifyListeners();
  }

  // ---------- Хаяг, хүргэлт ----------

  void setAddress(DeliveryAddress value) {
    address = value;
    _prefs?.setString(_kAddress, jsonEncode(value.toJson()));
    notifyListeners();
  }

  int get deliveryFee {
    final a = address;
    if (a == null) return LocationService.feeForKm(0);
    return LocationService.feeForKm(LocationService.distanceFromCenterKm(a.lat, a.lng));
  }

  // ---------- Захиалга ----------

  Order placeOrder({required String phone, required String note, required String payment}) {
    final items = <CartItem>[];
    for (final item in selectedItems) {
      items.add(CartItem(food: item.food, quantity: item.quantity));
    }
    final order = Order(
      number: 1001 + orders.length,
      createdAt: DateTime.now(),
      items: items,
      deliveryFee: deliveryFee,
      address: '${address!.placeName}, ${address!.detail}',
      lat: address!.lat,
      lng: address!.lng,
      phone: phone,
      note: note,
      payment: payment,
    );
    orders.insert(0, order);
    cart.removeWhere((i) => i.selected);
    notifyListeners();
    return order;
  }

  // Хүргэгдээгүй хамгийн сүүлийн захиалга
  Order? get activeOrder {
    for (final o in orders) {
      if (o.isActive) return o;
    }
    return null;
  }

  // Туршилтад: захиалгыг дараагийн шат руу шилжүүлнэ
  void skipOrderStep(Order order) {
    order.skipToNextStep();
    notifyListeners();
  }

  void reorder(Order order) {
    for (final item in cart) {
      item.selected = false;
    }
    for (final item in order.items) {
      addToCart(item.food, quantity: item.quantity);
    }
    tabIndex = 3;
    notifyListeners();
  }

  int get totalSpent {
    int sum = 0;
    for (final o in orders) {
      sum += o.total;
    }
    return sum;
  }
}

// Бүх дэлгэц энэ нэг объектыг ашиглана
final AppState app = AppState();
