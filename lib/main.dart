import 'package:flutter/material.dart';
import 'package:hotel_management_system/Authentication/Login/screens/login_screen.dart';
import 'Splash/splash_screen.dart';
void main() {
  runApp(const HotelAgentApp());
}

class HotelAgentApp extends StatelessWidget {
  const HotelAgentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Agent Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
