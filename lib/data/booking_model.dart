/// One trip booking made from the Budget Calculator.
/// Saved in the Firestore "bookings" collection.
class Booking {
  static const String pending = 'Pending';
  static const String accepted = 'Accepted';
  static const String rejected = 'Rejected';

  final String id; // Firestore document id
  final String userName;
  final String placeName;
  final int days;
  final int persons;
  final double total;
  final String status; // Pending, Accepted or Rejected
  final int createdAt; // time in milliseconds (for sorting)

  const Booking({
    this.id = '',
    required this.userName,
    required this.placeName,
    required this.days,
    required this.persons,
    required this.total,
    this.status = pending,
    required this.createdAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json, {String id = ''}) {
    return Booking(
      id: id,
      userName: json['userName']?.toString() ?? '',
      placeName: json['placeName']?.toString() ?? '',
      days: int.tryParse(json['days']?.toString() ?? '') ?? 0,
      persons: int.tryParse(json['persons']?.toString() ?? '') ?? 0,
      total: double.tryParse(json['total']?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? pending,
      createdAt: int.tryParse(json['createdAt']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'placeName': placeName,
      'days': days,
      'persons': persons,
      'total': total,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
