import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'booking_model.dart';
import 'place_repository.dart' show DatabaseException;

/// Reads and changes bookings in the Firestore "bookings" collection.
class BookingRepository {
  final FirebaseFirestore _db;

  BookingRepository(this._db);

  static const Duration _onlineWait = Duration(seconds: 5);

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection('bookings');

  /// ADMIN: every booking, newest first (live).
  Stream<List<Booking>> watchAllBookings() {
    return _bookings.snapshots().map(_toSortedList);
  }

  /// USER: only this user's bookings, newest first (live).
  Stream<List<Booking>> watchUserBookings(String userName) {
    return _bookings
        .where('userName', isEqualTo: userName)
        .snapshots()
        .map(_toSortedList);
  }

  // CREATE - returns true if Firebase got it, false if saved offline.
  Future<bool> addBooking(Booking booking) {
    return _write(_bookings.doc().set(booking.toJson()));
  }

  // UPDATE - admin accepts or rejects.
  Future<bool> updateStatus(Booking booking, String status) {
    return _write(_bookings.doc(booking.id).update({'status': status}));
  }

  // DELETE - user cancels.
  Future<bool> deleteBooking(Booking booking) {
    return _write(_bookings.doc(booking.id).delete());
  }

  List<Booking> _toSortedList(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final list = snapshot.docs
        .map((doc) => Booking.fromJson(doc.data(), id: doc.id))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// Same idea as PlaceRepository: no answer in 5 seconds = offline,
  /// the change is saved on the phone and Firestore sends it later.
  Future<bool> _write(Future<void> task) async {
    try {
      await task.timeout(_onlineWait);
      return true;
    } on TimeoutException {
      return false;
    } on FirebaseException catch (error) {
      throw DatabaseException(error.message ?? 'Database error. Try again.');
    }
  }
}
