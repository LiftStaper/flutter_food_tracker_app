import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/views/show_all_food_tracker_ui.dart';

class SplashScreenUI extends StatefulWidget {
  const SplashScreenUI({super.key});

  @override
  State<SplashScreenUI> createState() =>
      _SplashScreenUIState();
}

class _SplashScreenUIState extends State<SplashScreenUI> {
  @override
  void initState() {
    super.initState();

    // หน่วงเวลา 3 วินาที แล้วเปลี่ยนหน้า
    Future.delayed(
      Duration(seconds: 3),
      () {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ShowAllFoodTrackerUI(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // รูปโลโก้อาหาร
            Image.asset(
              'assets/images/food.png',
              width: MediaQuery.of(context).size.width * 0.45,
            ),

            SizedBox(height: 10),

            // ชื่อแอป
            Text(
              'Food Tracker',
              style: TextStyle(
                color: Colors.yellow,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            // Emoji อาหาร
            Text(
              '🍔🍟🌭🍿🍜🧁',
              style: TextStyle(fontSize: 24),
            ),

            SizedBox(height: 20),

            // แสดงการโหลด
            CircularProgressIndicator(
              color: Colors.yellow,
            ),
          ],
        ),
      ),
    );
  }
}