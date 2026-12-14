import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class ReservationService {
  Future<void> saveReservation({
    String? hotelId,
    required String guestName,
    required String phone,
    required DateTime checkInDate,
    required int numberOfGuests,
    required String roomType,
    required bool breakfast,
  });
}

class FirestoreService implements ReservationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please log in before making a reservation.');
    }

    await _firestore.collection('reservations').add({
      'userId': user.uid,
      'hotelId': hotelId,
      'guestName': guestName,
      'phone': phone,
      'checkInDate': Timestamp.fromDate(checkInDate),
      'numberOfGuests': numberOfGuests,
      'roomType': roomType,
      'breakfast': breakfast,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getMyReservations() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return _firestore
        .collection('reservations')
        .where('userId', isEqualTo: user.uid)
        .snapshots();
  }
}
