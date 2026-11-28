import 'package:flutter/material.dart';

import 'booking_form_screen.dart';

void main() => runApp(const HotelApp());

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    // VISUAL CHANGE 1: colour theme (teal seed colour + warm background)
    return MaterialApp(
      title: 'Hotel Reservation',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        scaffoldBackgroundColor: const Color(0xFFF1F8F6),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Color.fromARGB(255, 206, 203, 187),
          foregroundColor: Colors.white,
        ),
      ),
      home: const BookingFormScreen(),
    );
  }
}
