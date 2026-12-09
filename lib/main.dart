import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/views/splash_screen_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

//-----------------------------------------------
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // เชื่อมต่อกับ Supabase
  await Supabase.initialize(
    url: 'https://wgoljirejlipouchlbem.supabase.co',
    publishableKey: 'sb_publishable_obXb7FlfwuOScl_5GgE71g_aaC8vkDP',
  );

  runApp(
    FlutterFoodTrackerApp(),
  );
}

//-----------------------------------------------
class FlutterFoodTrackerApp extends StatefulWidget {
  const FlutterFoodTrackerApp({super.key});

  @override
  State<FlutterFoodTrackerApp> createState() =>
      _FlutterFoodTrackerAppState();
}

class _FlutterFoodTrackerAppState
    extends State<FlutterFoodTrackerApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
         textTheme: Theme.of(context).textTheme.apply(
          fontFamily: GoogleFonts.kanit().fontFamily,
          fontFamilyFallback: GoogleFonts.kanit().fontFamilyFallback,
        ),

        // กำหนดสีพื้นหลัง
        scaffoldBackgroundColor: Color(0xFFFFF8FA),

        // กำหนดสีหลักของแอป
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
        ),

        // กำหนดรูปแบบ AppBar
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),

      // กำหนดหน้าแรก
      home: SplashScreenUI(),
    );
  }
}