// Хоолны загвар (model)

enum FoodCategory { sharing, soup, mongolian, setMeal }

extension FoodCategoryName on FoodCategory {
  String get label {
    switch (this) {
      case FoodCategory.sharing:
        return 'Дундын хоол';
      case FoodCategory.soup:
        return 'Шөл';
      case FoodCategory.mongolian:
        return 'Үндсэн хоол';
      case FoodCategory.setMeal:
        return 'Иж бүрдэл';
    }
  }

  String get emoji {
    switch (this) {
      case FoodCategory.sharing:
        return '🍖';
      case FoodCategory.soup:
        return '🍲';
      case FoodCategory.mongolian:
        return '🍛';
      case FoodCategory.setMeal:
        return '🍱';
    }
  }
}

class Food {
  final int id;
  final String name;
  final FoodCategory category;
  final int price; // төгрөгөөр (цэсэн дээрх үнэ)
  final String emoji; // зураг ачаалагдахгүй үед харуулах дүрс
  final String image; // хоолны бодит зураг (assets/images/...)
  final String description;
  final List<String> ingredients; // цэсэн дээр бичигдсэн орц

  const Food({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.emoji,
    required this.image,
    required this.description,
    required this.ingredients,
  });
}
