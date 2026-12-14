import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/services/firestore_service.dart';

const reserveLabel = 'Reserve';
const checkInLabel = 'Choose check-in date';

// Messages given in the acceptance criteria.
const phoneInvalidError = 'Use 10 or 11 digits, numbers only';
const nameTooShortError = 'Name must have at least 3 characters';

class FakeReservationService implements ReservationService {
  @override
  Future<void> saveReservation({
    String? hotelId,
    required String guestName,
    required String phone,
    required DateTime checkInDate,
    required int numberOfGuests,
    required String roomType,
    required bool breakfast,
  }) async {
    // Simulate a successful reservation.
  }
}

Finder get nameField => find.byType(TextFormField).at(0);
Finder get phoneField => find.byType(TextFormField).at(1);
Finder get policyCheckbox => find.byType(Checkbox);
Finder get reserveButton => find.text(reserveLabel);

FormFieldState<String> fieldState(WidgetTester tester, Finder field) =>
    tester.state<FormFieldState<String>>(field);

/// The date and policy errors are plain Text widgets styled with
/// TextStyle(color: error, fontSize: 12) in BookingFormPage, so they can be
/// found without knowing the wording that validators.dart returns.
Finder customErrorTexts(WidgetTester tester) {
  final errorColor = Theme.of(tester.element(find.byType(BookingFormPage)))
      .colorScheme
      .error;
  final style = TextStyle(color: errorColor, fontSize: 12);
  return find.byWidgetPredicate((w) => w is Text && w.style == style);
}

Future<void> pumpForm(
  WidgetTester tester, {
  ReservationService? reservationService,
}) async {
  await tester.pumpWidget(
    MaterialApp(home: BookingFormPage(reservationService: reservationService)),
  );
  await tester.pumpAndSettle();
}

Future<void> tapReserve(WidgetTester tester) async {
  await tester.ensureVisible(reserveButton);
  await tester.pumpAndSettle();
  await tester.tap(reserveButton);
  await tester.pumpAndSettle();
}

Future<void> pickCheckInDate(WidgetTester tester) async {
  await tester.ensureVisible(find.text(checkInLabel));
  await tester.pumpAndSettle();
  await tester.tap(find.text(checkInLabel));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Future<void> acceptPolicy(WidgetTester tester) async {
  await tester.ensureVisible(policyCheckbox);
  await tester.pumpAndSettle();
  await tester.tap(policyCheckbox);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'AC1: tapping Reserve with every field empty shows errors for name, '
    'phone, check-in date, and policy',
    (tester) async {
      await pumpForm(tester, reservationService: FakeReservationService());

      await tapReserve(tester);

      expect(fieldState(tester, nameField).hasError, isTrue);
      expect(fieldState(tester, phoneField).hasError, isTrue);
      // Check-in date error and policy error (two custom error texts).
      expect(customErrorTexts(tester), findsNWidgets(2));
    },
  );

  testWidgets(
    'AC2: a phone number with fewer than 10 digits shows the digits message',
    (tester) async {
      await pumpForm(tester);

      await tester.enterText(phoneField, '012345678'); // 9 digits
      await tapReserve(tester);

      expect(find.text(phoneInvalidError), findsOneWidget);
    },
  );

  testWidgets(
    'AC3: a name with fewer than 3 characters shows the name length message',
    (tester) async {
      await pumpForm(tester);

      await tester.enterText(nameField, 'Al');
      await tapReserve(tester);

      expect(find.text(nameTooShortError), findsOneWidget);
    },
  );

  testWidgets(
    'AC4: valid name, phone, check-in date, and accepted policy opens '
    'the Choose Your Room screen',
    (tester) async {
      await pumpForm(tester, reservationService: FakeReservationService());

      await tester.enterText(nameField, 'Alice Tan');
      await tester.enterText(phoneField, '0123456789');
      await pickCheckInDate(tester);
      await acceptPolicy(tester);
      await tapReserve(tester);

      expect(find.byType(RoomListPage), findsOneWidget);
    },
  );

  testWidgets(
    'AC5: typing a valid name clears the error under the name field',
    (tester) async {
      await pumpForm(tester);

      await tester.enterText(nameField, 'Al');
      await tapReserve(tester);
      expect(find.text(nameTooShortError), findsOneWidget);

      await tester.enterText(nameField, 'Alice');
      await tester.pumpAndSettle();

      expect(find.text(nameTooShortError), findsNothing);
      expect(fieldState(tester, nameField).hasError, isFalse);
    },
  );
}
