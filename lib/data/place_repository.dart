import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'place_model.dart';
import 'sample_places.dart';

/// What the screens get: the places plus online/offline information.
class PlacesResult {
  final List<Place> places;
  final bool isOffline; // true = data came from the phone cache
  final int pendingCount; // changes waiting to be sent to Firebase

  const PlacesResult({
    required this.places,
    required this.isOffline,
    required this.pendingCount,
  });
}

/// A database error with a simple message for the user.
class DatabaseException implements Exception {
  final String message;
  DatabaseException(this.message);

  @override
  String toString() => message;
}

/// The ONLY class the app uses to read and change places in Firebase.
///
/// Offline: Firestore keeps a copy of the data on the phone. When there is no
/// internet, reads come from that copy and writes are saved in a queue.
/// When the internet comes back, Firestore sends the queue automatically.
class PlaceRepository {
  final FirebaseFirestore _db;

  PlaceRepository(this._db);

  static const Duration _onlineWait = Duration(seconds: 5);

  CollectionReference<Map<String, dynamic>> get _placesCollection =>
      _db.collection('places');

  // READ - a live stream: every change in Firebase updates the app at once.
  Stream<PlacesResult> watchPlaces() {
    return _placesCollection
        .orderBy('name')
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
      final places = snapshot.docs.map((doc) {
        return Place.fromJson(
          doc.data(),
          id: doc.id,
          isPending: doc.metadata.hasPendingWrites,
        );
      }).toList();

      return PlacesResult(
        places: places,
        isOffline: snapshot.metadata.isFromCache,
        pendingCount: places.where((p) => p.isPending).length,
      );
    });
  }

  // CREATE - returns true if Firebase got it, false if saved offline.
  Future<bool> addPlace(Place place) {
    return _write(_placesCollection.doc().set(place.toJson()));
  }

  // UPDATE
  Future<bool> updatePlace(Place place) {
    return _write(_placesCollection.doc(place.id).update(place.toJson()));
  }

  // DELETE
  Future<bool> deletePlace(Place place) {
    return _write(_placesCollection.doc(place.id).delete());
  }

  /// Adds the 6 starting places (Sigiriya, Ella ...) in one batch.
  Future<bool> addSamplePlaces() {
    final batch = _db.batch();
    for (final place in samplePlaces) {
      batch.set(_placesCollection.doc(), place.toJson());
    }
    return _write(batch.commit());
  }

  /// Waits a few seconds for Firebase to confirm the change.
  /// No answer = we are offline. The change is already saved on the phone
  /// and Firestore will send it later, so we just return false.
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
