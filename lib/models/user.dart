// Хэрэглэгчийн загвар

class AppUser {
  String name;
  final String phone;
  String email;
  String password;

  AppUser({
    required this.name,
    required this.phone,
    required this.email,
    required this.password,
  });

  // Төхөөрөмж дээр хадгалахын тулд JSON болгоно
  Map<String, dynamic> toJson() => {'name': name, 'phone': phone, 'email': email, 'password': password};

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        name: j['name'] ?? '',
        phone: j['phone'] ?? '',
        email: j['email'] ?? '',
        password: j['password'] ?? '',
      );
}
