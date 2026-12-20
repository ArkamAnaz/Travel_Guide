/// One travel place. Same fields as a document in the Firestore "places"
/// collection.
class Place {
  final String id; // Firestore document id
  final String name;
  final String location;
  final String imageUrl;
  final double ticketPrice;
  final String description;
  final String bestTime;

  /// true = saved on the phone but not yet sent to Firebase (offline).
  final bool isPending;

  const Place({
    this.id = '',
    required this.name,
    required this.location,
    required this.imageUrl,
    required this.ticketPrice,
    required this.description,
    required this.bestTime,
    this.isPending = false,
  });

  /// Map (JSON from Firestore) -> Place object
  factory Place.fromJson(
    Map<String, dynamic> json, {
    String id = '',
    bool isPending = false,
  }) {
    return Place(
      id: id,
      name: json['name']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      ticketPrice:
          double.tryParse(json['ticketPrice']?.toString() ?? '') ?? 0,
      description: json['description']?.toString() ?? '',
      bestTime: json['bestTime']?.toString() ?? '',
      isPending: isPending,
    );
  }

  /// Place object -> Map to save in Firestore (the id is the document name,
  /// so it is not saved inside the document).
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'location': location,
      'imageUrl': imageUrl,
      'ticketPrice': ticketPrice,
      'description': description,
      'bestTime': bestTime,
    };
  }

  /// Makes a copy with some values changed (used by the Edit form).
  Place copyWith({
    String? name,
    String? location,
    String? imageUrl,
    double? ticketPrice,
    String? description,
    String? bestTime,
  }) {
    return Place(
      id: id,
      name: name ?? this.name,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      description: description ?? this.description,
      bestTime: bestTime ?? this.bestTime,
      isPending: isPending,
    );
  }
}
