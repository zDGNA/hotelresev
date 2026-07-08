import '../config/api_config.dart';
import '../models/booking_model.dart';
import 'api_client.dart';

class BookingService {
  BookingService._();
  static final BookingService instance = BookingService._();

  final ApiClient _client = ApiClient.instance;

  Future<Booking> createBooking(BookingRequest request) async {
    // DEBUG: Lihat apa yang dikirim ke server
    print('=== BOOKING REQUEST ===');
    print('Endpoint: ${ApiConfig.bookings}');
    print('Body: ${request.toJson()}');

    try {
      final data = await _client.post(
        ApiConfig.bookings,
        body: request.toJson(),
      );

      // DEBUG: Lihat response dari server
      print('=== BOOKING RESPONSE ===');
      print('Data: $data');
      print('Type: ${data.runtimeType}');

      // Cek apakah data null
      if (data == null) {
        throw Exception(
          'Response data adalah null. Cek log Laravel di storage/logs/laravel.log',
        );
      }

      // Cek apakah data bukan Map
      if (data is! Map<String, dynamic>) {
        throw Exception('Response data bukan Map. Type: ${data.runtimeType}');
      }

      return Booking.fromJson(data);
    } catch (e) {
      print('=== ERROR IN createBooking ===');
      print('Error: $e');
      rethrow;
    }
  }

  /// [status] : 'active' | 'completed' | 'cancelled'
  Future<List<Booking>> getBookings({String? status}) async {
    print('=== GET BOOKINGS REQUEST ===');
    print('Endpoint: ${ApiConfig.bookings}');
    print('Status filter: $status');

    try {
      final data = await _client.get(
        ApiConfig.bookings,
        query: status != null ? {'status': status} : null,
      );

      print('=== GET BOOKINGS RESPONSE ===');
      print('Data: $data');
      print('Type: ${data.runtimeType}');

      if (data == null) {
        return [];
      }

      if (data is! List) {
        throw Exception('Response data bukan List. Type: ${data.runtimeType}');
      }

      return data
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('=== ERROR IN getBookings ===');
      print('Error: $e');
      rethrow;
    }
  }

  Future<Booking> getBookingDetail(int id) async {
    print('=== GET BOOKING DETAIL REQUEST ===');
    print('Endpoint: ${ApiConfig.bookingDetail(id.toString())}');

    try {
      final data = await _client.get(ApiConfig.bookingDetail(id.toString()));

      print('=== GET BOOKING DETAIL RESPONSE ===');
      print('Data: $data');
      print('Type: ${data.runtimeType}');

      if (data == null) {
        throw Exception('Data booking tidak ditemukan');
      }

      if (data is! Map<String, dynamic>) {
        throw Exception('Response data bukan Map. Type: ${data.runtimeType}');
      }

      return Booking.fromJson(data);
    } catch (e) {
      print('=== ERROR IN getBookingDetail ===');
      print('Error: $e');
      rethrow;
    }
  }

  Future<void> cancelBooking(int id) async {
    print('=== CANCEL BOOKING REQUEST ===');
    print('Endpoint: ${ApiConfig.bookingCancel(id.toString())}');

    try {
      await _client.post(ApiConfig.bookingCancel(id.toString()));
      print('=== CANCEL BOOKING SUCCESS ===');
    } catch (e) {
      print('=== ERROR IN cancelBooking ===');
      print('Error: $e');
      rethrow;
    }
  }
}
