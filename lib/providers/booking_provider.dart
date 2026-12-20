import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/booking_model.dart';
import '../data/booking_repository.dart';
import 'app_providers.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(FirebaseFirestore.instance);
});

/// ADMIN: all bookings (live).
final allBookingsProvider = StreamProvider<List<Booking>>((ref) {
  return ref.watch(bookingRepositoryProvider).watchAllBookings();
});

/// USER: bookings of the logged-in user (live).
final myBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final session = ref.watch(sessionProvider);
  final name = switch (session) {
    AsyncData(:final value) => value?.name,
    _ => null,
  };
  if (name == null) return Stream.value(<Booking>[]);
  return ref.watch(bookingRepositoryProvider).watchUserBookings(name);
});
