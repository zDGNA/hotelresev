import 'room_model.dart';

enum BookingStatus { pending, confirmed, completed, cancelled }

BookingStatus bookingStatusFromString(String value) {
  switch (value) {
    case 'confirmed':
      return BookingStatus.confirmed;
    case 'completed':
      return BookingStatus.completed;
    case 'cancelled':
      return BookingStatus.cancelled;
    case 'pending':
    default:
      return BookingStatus.pending;
  }
}

extension BookingStatusX on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'Menunggu Konfirmasi';
      case BookingStatus.confirmed:
        return 'Terkonfirmasi';
      case BookingStatus.completed:
        return 'Selesai';
      case BookingStatus.cancelled:
        return 'Dibatalkan';
    }
  }
}

/// Ringkasan kamar yang ditempelkan pada object booking (bukan Room penuh),
/// karena API booking hanya mengembalikan sebagian field room untuk efisiensi.
class BookingRoomSummary {
  final int id;
  final String name;
  final String imageUrl;
  final double price;

  BookingRoomSummary({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
  });

  factory BookingRoomSummary.fromJson(Map<String, dynamic> json) {
    return BookingRoomSummary(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
    );
  }
}

class Booking {
  final int id;
  final String bookingCode;
  final BookingRoomSummary room;
  final DateTime checkIn;
  final DateTime checkOut;
  final int nights;
  final int guests;
  final double totalPrice;
  final BookingStatus status;
  final String paymentStatus;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.bookingCode,
    required this.room,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.guests,
    required this.totalPrice,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      bookingCode: json['booking_code']?.toString() ?? '',
      room: BookingRoomSummary.fromJson(
        json['room'] as Map<String, dynamic>? ?? {},
      ),
      checkIn:
          DateTime.tryParse(json['check_in']?.toString() ?? '') ??
          DateTime.now(),
      checkOut:
          DateTime.tryParse(json['check_out']?.toString() ?? '') ??
          DateTime.now(),
      nights: json['nights'] is int
          ? json['nights']
          : int.tryParse(json['nights']?.toString() ?? '1') ?? 1,
      guests: json['guests'] is int
          ? json['guests']
          : int.tryParse(json['guests']?.toString() ?? '1') ?? 1,
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0,
      status: bookingStatusFromString(json['status']?.toString() ?? 'pending'),
      paymentStatus: json['payment_status']?.toString() ?? 'unpaid',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

/// Payload dikirim Flutter saat membuat booking baru (POST /bookings).
class BookingRequest {
  final int roomId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final String? notes;

  BookingRequest({
    required this.roomId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    String fmt(DateTime d) =>
        "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
    return {
      'room_id': roomId,
      'check_in': fmt(checkIn),
      'check_out': fmt(checkOut),
      'guests': guests,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }
}
