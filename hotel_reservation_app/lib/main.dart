import 'package:flutter/material.dart';

import 'booking_form_screen.dart';

void main() => runApp(const HotelApp());

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Hotel Reservation',
      home: BookingFormScreen(),
    );
  }
}
