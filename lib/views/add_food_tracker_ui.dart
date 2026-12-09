import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/food_tracker.dart';
import 'package:flutter_food_tracker_app/services/supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class AddFoodTrackerUI extends StatefulWidget {
  const AddFoodTrackerUI({super.key});

  @override
  State<AddFoodTrackerUI> createState() =>
      _AddFoodTrackerUIState();
}

class _AddFoodTrackerUIState extends State<AddFoodTrackerUI> {
  // สร้างตัวควบคุม TextField
  final foodNameCtrl = TextEditingController();
  final foodPriceCtrl = TextEditingController();
  final foodPersonCtrl = TextEditingController();
  final foodDateCtrl = TextEditingController();

  // สร้าง Form Key สำหรับ Validate
  final formKey = GlobalKey<FormState>();

  // ตัวแทนของ SupabaseService
  final SupabaseService supabaseService = SupabaseService();

  // ตัวแปรเก็บรูปภาพ
  XFile? foodImage;

  // ตัวแปรเก็บมื้ออาหาร
  String foodMeal = 'เช้า';

  List<String> mealList = [
    'เช้า',
    'กลางวัน',
    'เย็น',
    'ว่าง',
  ];

  bool isSaving = false;

  // เมธอดเปิดกล้อง
  Future<void> takePhoto() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          foodImage = image;
        });
      }
    } catch (e) {
      showMessage('ไม่สามารถเปิดกล้องได้: $e');
    }
  }

  // เมธอดเลือกวันที่
  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (date != null && mounted) {
      setState(() {
        foodDateCtrl.text =
            DateFormat('yyyy-MM-dd').format(date);
      });
    }
  }

  // เมธอดแสดงข้อความ
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // เมธอดบันทึกข้อมูล
  Future<void> saveFood() async {
    if (isSaving) return;

    // ตรวจสอบข้อมูลก่อนบันทึก
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    String? imageUrl;

    try {
      // ถ้ามีรูปภาพ ให้อัปโหลดไปยัง Storage
      if (foodImage != null) {
        imageUrl = await supabaseService
            .uploadImageToSupabase(foodImage!);
      }

      // สร้าง Object ของ FoodTracker
      FoodTracker food = FoodTracker(
        foodName: foodNameCtrl.text.trim(),
        foodMeal: foodMeal,
        foodPrice: double.parse(foodPriceCtrl.text),
        foodPerson: int.parse(foodPersonCtrl.text),
        foodDate: foodDateCtrl.text,
        foodImageUrl: imageUrl,
      );

      // บันทึกข้อมูลลง Database
      await supabaseService.insertFoodData(food);

      if (!mounted) return;

      showMessage('บันทึกข้อมูลเรียบร้อยแล้ว');

      Navigator.pop(context);
    } catch (e) {
      showMessage('บันทึกข้อมูลไม่สำเร็จ: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // เมธอดเคลียร์ข้อมูล
  void clearData() {
    formKey.currentState!.reset();

    setState(() {
      foodNameCtrl.clear();
      foodPriceCtrl.clear();
      foodPersonCtrl.clear();
      foodDateCtrl.clear();
      foodImage = null;
      foodMeal = 'เช้า';
    });
  }

  @override
  void dispose() {
    foodNameCtrl.dispose();
    foodPriceCtrl.dispose();
    foodPersonCtrl.dispose();
    foodDateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Food Tracker (เพิ่ม)'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(25),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ส่วนของรูปภาพอาหาร
              Center(
                child: GestureDetector(
                  onTap: isSaving ? null : takePhoto,
                  child: foodImage == null
                      ? Icon(
                          Icons.add_a_photo_outlined,
                          size: 100,
                          color: Colors.grey,
                        )
                      : FutureBuilder(
                          future: foodImage!.readAsBytes(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return CircularProgressIndicator();
                            }

                            return Image.memory(
                              snapshot.data!,
                              width: 130,
                              height: 130,
                              fit: BoxFit.cover,
                            );
                          },
                        ),
                ),
              ),

              SizedBox(height: 25),

              // กินอะไร
              Text('กินอะไร'),

              TextFormField(
                controller: foodNameCtrl,
                decoration: InputDecoration(
                  hintText: 'เช่น KFC, Pizza',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณาป้อนชื่ออาหาร';
                  }
                  return null;
                },
              ),

              SizedBox(height: 15),

              // กินมื้อไหน
              Text('กินมื้อไหน'),

              Wrap(
                spacing: 8,
                children: mealList.map((meal) {
                  return ChoiceChip(
                    label: Text(meal),
                    selected: foodMeal == meal,
                    selectedColor: Colors.green,
                    backgroundColor: Colors.grey,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: Colors.white,
                    ),
                    shape: StadiumBorder(),
                    side: BorderSide.none,
                    onSelected: isSaving
                        ? null
                        : (selected) {
                            setState(() {
                              foodMeal = meal;
                            });
                          },
                  );
                }).toList(),
              ),

              SizedBox(height: 15),

              // กินไปเท่าไหร่
              Text('กินไปเท่าไหร่'),

              TextFormField(
                controller: foodPriceCtrl,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  hintText: 'เช่น 299.50',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final price = double.tryParse(value ?? '');

                  if (price == null ||
                      !price.isFinite ||
                      price < 0) {
                    return 'กรุณาป้อนราคาให้ถูกต้อง';
                  }
                  return null;
                },
              ),

              SizedBox(height: 15),

              // กินกับกี่คน
              Text('กินกับกี่คน'),

              TextFormField(
                controller: foodPersonCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'เช่น 3',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final person = int.tryParse(value ?? '');

                  if (person == null || person < 1) {
                    return 'กรุณาป้อนจำนวนคนให้ถูกต้อง';
                  }
                  return null;
                },
              ),

              SizedBox(height: 15),

              // กินวันที่เท่าไหร่
              Text('กินวันที่เท่าไหร่'),

              TextFormField(
                controller: foodDateCtrl,
                readOnly: true,
                onTap: selectDate,
                decoration: InputDecoration(
                  hintText: 'เช่น 2026-12-09',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_month),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณาเลือกวันที่';
                  }
                  return null;
                },
              ),

              SizedBox(height: 20),

              // ปุ่มบันทึก
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveFood,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: Text(
                    isSaving ? 'กำลังบันทึก...' : 'บันทึก',
                  ),
                ),
              ),

              SizedBox(height: 10),

              // ปุ่มยกเลิก
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isSaving ? null : clearData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: Text('ยกเลิก'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}