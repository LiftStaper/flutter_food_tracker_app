import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/food_tracker.dart';
import 'package:flutter_food_tracker_app/services/supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class UpdateDeleteFoodTrackerUI extends StatefulWidget {
  // ตัวแปรรับข้อมูลจากหน้าแสดงรายการอาหาร
  final FoodTracker foodShow;

  const UpdateDeleteFoodTrackerUI({
    super.key,
    required this.foodShow,
  });

  @override
  State<UpdateDeleteFoodTrackerUI> createState() =>
      _UpdateDeleteFoodTrackerUIState();
}

class _UpdateDeleteFoodTrackerUIState
    extends State<UpdateDeleteFoodTrackerUI> {
  // สร้างตัวควบคุม TextField
  final foodNameCtrl = TextEditingController();
  final foodPriceCtrl = TextEditingController();
  final foodPersonCtrl = TextEditingController();
  final foodDateCtrl = TextEditingController();

  final formKey = GlobalKey<FormState>();

  final SupabaseService supabaseService = SupabaseService();

  // ตัวแปรเก็บรูปภาพใหม่
  XFile? foodImage;

  // ตัวแปรเก็บ URL รูปภาพเดิม
  String? oldImageUrl;

  String foodMeal = 'เช้า';

  List<String> mealList = [
    'เช้า',
    'กลางวัน',
    'เย็น',
    'ว่าง',
  ];

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    // นำข้อมูลเดิมมาแสดงใน TextField
    foodNameCtrl.text = widget.foodShow.foodName ?? '';

    foodPriceCtrl.text =
        widget.foodShow.foodPrice?.toString() ?? '';

    foodPersonCtrl.text =
        widget.foodShow.foodPerson?.toString() ?? '';

    foodDateCtrl.text = widget.foodShow.foodDate ?? '';

    foodMeal = widget.foodShow.foodMeal ?? 'เช้า';

    oldImageUrl = widget.foodShow.foodImageUrl;
  }

  // เมธอดเปิดกล้องถ่ายรูปใหม่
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
      initialDate:
          DateTime.tryParse(foodDateCtrl.text) ??
              DateTime.now(),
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

  // เมธอดบันทึกแก้ไขข้อมูล
  Future<void> updateFood() async {
    if (isSaving) return;

    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // ถ้าไม่มีรูปใหม่ให้ใช้รูปเดิม
      String? imageUrl = oldImageUrl;

      // ถ้ามีรูปใหม่ให้อัปโหลดรูปใหม่
      if (foodImage != null) {
        imageUrl = await supabaseService
            .uploadImageToSupabase(foodImage!);
      }

      // สร้าง Object สำหรับแก้ไขข้อมูล
      FoodTracker food = FoodTracker(
        foodName: foodNameCtrl.text.trim(),
        foodMeal: foodMeal,
        foodPrice: double.parse(foodPriceCtrl.text),
        foodPerson: int.parse(foodPersonCtrl.text),
        foodDate: foodDateCtrl.text,
        foodImageUrl: imageUrl,
      );

      // แก้ไขข้อมูลใน Database
      await supabaseService.updateFoodData(
        food,
        widget.foodShow.id!,
      );

      // ลบรูปเดิมเมื่อเปลี่ยนเป็นรูปใหม่
      bool imageDeleteFailed = false;

      if (foodImage != null &&
          oldImageUrl != null &&
          oldImageUrl!.isNotEmpty) {
        try {
          await supabaseService.deleteImageFromSupabase(
            oldImageUrl!,
          );
        } catch (e) {
          imageDeleteFailed = true;
        }
      }

      if (!mounted) return;

      showMessage(
        imageDeleteFailed
            ? 'แก้ไขข้อมูลแล้ว แต่ลบรูปเดิมไม่สำเร็จ'
            : 'แก้ไขข้อมูลเรียบร้อยแล้ว',
      );

      Navigator.pop(context);
    } catch (e) {
      showMessage('แก้ไขข้อมูลไม่สำเร็จ: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // เมธอดลบข้อมูล
  Future<void> deleteFood() async {
    if (isSaving) return;

    // แสดง Dialog ยืนยันการลบ
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('ยืนยันการลบ'),
          content: Text('ต้องการลบข้อมูลอาหารนี้หรือไม่?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: Text('ยกเลิก'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: Text(
                'ลบข้อมูล',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    setState(() {
      isSaving = true;
    });

    try {
      // ลบข้อมูลออกจาก Database
      await supabaseService.deleteFoodData(
        widget.foodShow.id!,
      );

      // ลบรูปภาพออกจาก Storage
      bool imageDeleteFailed = false;

      if (oldImageUrl != null &&
          oldImageUrl!.isNotEmpty) {
        try {
          await supabaseService.deleteImageFromSupabase(
            oldImageUrl!,
          );
        } catch (e) {
          imageDeleteFailed = true;
        }
      }

      if (!mounted) return;

      showMessage(
        imageDeleteFailed
            ? 'ลบข้อมูลแล้ว แต่ลบรูปภาพไม่สำเร็จ'
            : 'ลบข้อมูลเรียบร้อยแล้ว',
      );

      Navigator.pop(context);
    } catch (e) {
      showMessage('ลบข้อมูลไม่สำเร็จ: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // เมธอดแสดงรูปภาพ
  Widget showFoodImage() {
    // ถ้ามีรูปที่ถ่ายใหม่
    if (foodImage != null) {
      return FutureBuilder(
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
      );
    }

    // ถ้ามีรูปภาพเดิม
    if (oldImageUrl != null &&
        oldImageUrl!.isNotEmpty) {
      return Image.network(
        oldImageUrl!,
        width: 130,
        height: 130,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.add_a_photo_outlined,
            size: 100,
            color: Colors.grey,
          );
        },
      );
    }

    // ถ้าไม่มีรูปภาพ
    return Icon(
      Icons.add_a_photo_outlined,
      size: 100,
      color: Colors.grey,
    );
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
        title: Text('Food Tracker (แก้ไข/ลบ)'),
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
              // แสดงรูปอาหาร
              Center(
                child: GestureDetector(
                  onTap: isSaving ? null : takePhoto,
                  child: showFoodImage(),
                ),
              ),

              SizedBox(height: 25),

              // กินอะไร
              Text('กินอะไร'),

              TextFormField(
                controller: foodNameCtrl,
                decoration: InputDecoration(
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

              // ปุ่มบันทึกแก้ไข
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isSaving ? null : updateFood,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: Text(
                    isSaving
                        ? 'กำลังดำเนินการ...'
                        : 'บันทึกแก้ไข',
                  ),
                ),
              ),

              SizedBox(height: 10),

              // ปุ่มลบข้อมูล
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isSaving ? null : deleteFood,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: Text('ลบข้อมูล'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}