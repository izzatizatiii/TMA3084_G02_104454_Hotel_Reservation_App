import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/pages/map_page.dart';

Future<void> pumpMapPage(
  WidgetTester tester,
  Stream<List<Map<String, dynamic>>> hotelStream,
) async {
  await tester.pumpWidget(MaterialApp(home: MapPage(hotelStream: hotelStream)));
  await tester.pump();
}

void main() {
  testWidgets('shows an empty state when there are no hotels', (tester) async {
    await pumpMapPage(tester, Stream.value([]));

    expect(find.text('No hotels available at the moment.'), findsOneWidget);
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(find.byTooltip('Locate me'), findsOneWidget);
  });

  testWidgets('shows hotel markers when hotel data is available', (
    tester,
  ) async {
    await pumpMapPage(
      tester,
      Stream.value([
        {
          'hotelName': 'Bintulu Hotel',
          'latitude': 3.201049,
          'longitude': 113.0468177,
        },
      ]),
    );

    expect(find.text('Bintulu Hotel'), findsOneWidget);
    expect(find.byIcon(Icons.location_on), findsOneWidget);
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(find.byTooltip('Locate me'), findsOneWidget);
    expect(find.text('No hotels available at the moment.'), findsNothing);
  });

  testWidgets('shows a loading indicator before hotel data arrives', (
    tester,
  ) async {
    await pumpMapPage(
      tester,
      Stream<List<Map<String, dynamic>>>.multi((controller) {}),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('shows an error message when the hotel stream fails', (
    tester,
  ) async {
    await pumpMapPage(
      tester,
      Stream<List<Map<String, dynamic>>>.error(
        StateError('Firestore unavailable'),
      ),
    );

    expect(find.text('Unable to load hotel locations.'), findsOneWidget);
  });
}
