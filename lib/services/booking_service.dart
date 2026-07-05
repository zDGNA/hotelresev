import '../config/api_config.dart';
import '../models/booking_model.dart';
import 'api_client.dart';

class BookingService {
  BookingService._();
  static final BookingService instance = BookingService._();

  final ApiClient _client = ApiClient.instance;

  Future<Booking> createBooking(BookingRequest request) async {
    final data = await _client.post(ApiConfig.bookings, body: request.toJson());
    return Booking.fromJson(data as Map<String, dynamic>);
  }

  /// [status] : 'active' | 'completed' | 'cancelled'
  Future<List<Booking>> getBookings({String? status}) async {
    final data = await _client.get(
      ApiConfig.bookings,
      query: status != null ? {'status': status} : null,
    );
    return (data as List)
        .map((e) => Booking.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Booking> getBookingDetail(int id) async {
    final data = await _client.get(ApiConfig.bookingDetail(id.toString()));
    return Booking.fromJson(data as Map<String, dynamic>);
  }

  Future<void> cancelBooking(int id) async {
    await _client.post(ApiConfig.bookingCancel(id.toString()));
  }
}
