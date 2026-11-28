import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/room_list_screen.dart';

void main() {
  testWidgets('empty form shows 4 errors', (WidgetTester tester) async {
    await tester.pumpWidget(const HotelApp());

    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Choose a check-in date'), findsOneWidget);
    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  testWidgets('short name shows length error', (WidgetTester tester) async {
    await tester.pumpWidget(const HotelApp());

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Al');
    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);
  });

  testWidgets('valid form opens the room list', (WidgetTester tester) async {
    await tester.pumpWidget(const HotelApp());

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Izzat');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone number'), '0123456789');

    await tester.tap(find.text('Choose check-in date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Rooms for Izzat'), findsOneWidget);
    expect(find.text('Standard Room'), findsOneWidget);
  });

  testWidgets('tapping a room shows a snack bar', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RoomListScreen(guestName: 'Izzat')),
    );

    await tester.tap(find.text('Deluxe Room'));
    await tester.pump();

    expect(find.text('Deluxe Room selected'), findsOneWidget);
  });
}