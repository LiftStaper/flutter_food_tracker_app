class FoodTracker {
  // สร้างตัวแปรให้ล้อกับชื่อคอลัมน์ใน Table ของ Supabase
  String? id;
  String? foodDate;
  String? foodMeal;
  String? foodName;
  double? foodPrice;
  int? foodPerson;
  String? foodImageUrl;

  // สร้าง Constructor
  FoodTracker({
    this.id,
    this.foodDate,
    this.foodMeal,
    this.foodName,
    this.foodPrice,
    this.foodPerson,
    this.foodImageUrl,
  });

  // แปลงข้อมูลจาก Supabase เพื่อมาใช้ใน Flutter
  // From JSON
  factory FoodTracker.fromJson(Map<String, dynamic> json) {
    return FoodTracker(
      id: json['id'] as String?,
      foodDate: json['foodDate'] as String?,
      foodMeal: json['foodMeal'] as String?,
      foodName: json['foodName'] as String?,
      foodPrice: (json['foodPrice'] as num?)?.toDouble(),
      foodPerson: json['foodPerson'] as int?,
      foodImageUrl: json['foodImageUrl'] as String?,
    );
  }

  // แปลงข้อมูลจาก Flutter เพื่อส่งไปเก็บใน Supabase
  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'foodDate': foodDate,
      'foodMeal': foodMeal,
      'foodName': foodName,
      'foodPrice': foodPrice,
      'foodPerson': foodPerson,
      'foodImageUrl': foodImageUrl,
    };
  }
}