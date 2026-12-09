import 'package:flutter_food_tracker_app/models/food_tracker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  // สร้างตัวแทนของ Supabase
  final supabase = Supabase.instance.client;

  // 1. เมธอดอัปโหลดรูปไปยัง Bucket
  Future<String> uploadImageToSupabase(XFile imageFile) async {
    // สร้างชื่อไฟล์ใหม่เพื่อป้องกันชื่อซ้ำ
    final newFileName =
        "${DateTime.now().millisecondsSinceEpoch}_${imageFile.name}";

    // อัปโหลดรูปภาพ
    await supabase.storage.from('food_tracker_bk').uploadBinary(
          newFileName,
          await imageFile.readAsBytes(),
          fileOptions: FileOptions(
            contentType: imageFile.mimeType,
          ),
        );

    // ส่ง URL ของรูปภาพกลับไป
    return supabase.storage
        .from('food_tracker_bk')
        .getPublicUrl(newFileName);
  }

  // 2. เมธอดเพิ่มข้อมูลอาหาร
  Future<void> insertFoodData(FoodTracker food) async {
    await supabase
        .from('food_tracker_tb')
        .insert(food.toJson());
  }

  // 3. เมธอดดึงข้อมูลอาหารทั้งหมด
  Future<List<FoodTracker>> getFoodData() async {
    final response = await supabase
        .from('food_tracker_tb')
        .select('*')
        .order('created_at', ascending: false);

    return response
        .map((e) => FoodTracker.fromJson(e))
        .toList();
  }

  // 4. เมธอดแก้ไขข้อมูลอาหาร
  Future<void> updateFoodData(
    FoodTracker food,
    String id,
  ) async {
    await supabase
        .from('food_tracker_tb')
        .update(food.toJson())
        .eq('id', id);
  }

  // 5. เมธอดลบข้อมูลอาหาร
  Future<void> deleteFoodData(String id) async {
    await supabase
        .from('food_tracker_tb')
        .delete()
        .eq('id', id);
  }

  // 6. เมธอดลบรูปภาพออกจาก Storage
  Future<void> deleteImageFromSupabase(
    String imageUrl,
  ) async {
    final fileName = Uri.parse(imageUrl).pathSegments.last;

    await supabase.storage
        .from('food_tracker_bk')
        .remove([fileName]);
  }
}