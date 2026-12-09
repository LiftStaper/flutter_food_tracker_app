import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/food_tracker.dart';
import 'package:flutter_food_tracker_app/services/supabase_service.dart';
import 'package:flutter_food_tracker_app/views/add_food_tracker_ui.dart';
import 'package:flutter_food_tracker_app/views/update_delete_food_tracker_ui.dart';

class ShowAllFoodTrackerUI extends StatefulWidget {
  const ShowAllFoodTrackerUI({super.key});

  @override
  State<ShowAllFoodTrackerUI> createState() =>
      _ShowAllFoodTrackerUIState();
}

class _ShowAllFoodTrackerUIState
    extends State<ShowAllFoodTrackerUI> {
  // สร้างตัวแทนของ SupabaseService
  final SupabaseService supabaseService = SupabaseService();

  // สร้างตัวแปรเก็บข้อมูลอาหาร
  List<FoodTracker> foodList = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getAllFood();
  }

  // เมธอดดึงข้อมูลอาหารทั้งหมด
  Future<void> getAllFood() async {
    try {
      final data = await supabaseService.getFoodData();

      if (!mounted) return;

      setState(() {
        foodList = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('เกิดข้อผิดพลาด: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ส่วนของ AppBar
      appBar: AppBar(
        title: Text('Food Tracker'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      // ส่วนของ Body
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            // รูปโลโก้อาหาร
            Image.asset(
              'assets/images/food.png',
              width: MediaQuery.of(context).size.width * 0.35,
            ),

            SizedBox(height: 15),

            // แสดงรายการอาหารทั้งหมด
            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: Colors.red,
                      ),
                    )
                  : ListView.builder(
                      itemCount: foodList.length,
                      itemBuilder: (context, index) {
                        final food = foodList[index];

                        return Card(
                          color: Colors.green.shade50,
                          elevation: 0,
                          child: ListTile(
                            // รูปอาหาร
                            leading: SizedBox(
                              width: 55,
                              height: 55,
                              child: food.foodImageUrl != null &&
                                      food.foodImageUrl!.isNotEmpty
                                  ? Image.network(
                                      food.foodImageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Icon(Icons.fastfood);
                                      },
                                    )
                                  : Icon(
                                      Icons.fastfood,
                                      size: 40,
                                      color: Colors.grey,
                                    ),
                            ),

                            // ชื่ออาหาร
                            title: Text(
                              'กิน: ${food.foodName ?? ""}',
                            ),

                            // วันที่และมื้ออาหาร
                            subtitle: Text(
                              'วันที่: ${food.foodDate ?? ""} '
                              'มื้อ: ${food.foodMeal ?? ""}',
                            ),

                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.red,
                            ),

                            // เปิดหน้าแก้ไขและลบ
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      UpdateDeleteFoodTrackerUI(
                                    foodShow: food,
                                  ),
                                ),
                              );

                              // โหลดข้อมูลใหม่
                              getAllFood();
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // ปุ่มเพิ่มข้อมูล
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        child: Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddFoodTrackerUI(),
            ),
          );

          // โหลดข้อมูลใหม่
          getAllFood();
        },
      ),

      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
    );
  }
}