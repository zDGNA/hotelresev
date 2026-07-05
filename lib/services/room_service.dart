import '../config/api_config.dart';
import '../../../../models/room_model.dart';
import 'api_client.dart';

class RoomService {
  RoomService._();
  static final RoomService instance = RoomService._();

  final ApiClient _client = ApiClient.instance;

  Future<List<Room>> getRooms({String? category, String? search}) async {
    final data = await _client.get(
      ApiConfig.rooms,
      withAuth: false,
      query: {
        if (category != null && category != 'Semua') 'category': category,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return (data as List)
        .map((e) => Room.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Room> getRoomDetail(int id) async {
    final data = await _client.get(
      ApiConfig.roomDetail(id.toString()),
      withAuth: false,
    );
    return Room.fromJson(data as Map<String, dynamic>);
  }

  Future<bool> checkAvailability({
    required int roomId,
    required DateTime checkIn,
    required DateTime checkOut,
  }) async {
    String fmt(DateTime d) =>
        "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
    final data = await _client.get(
      ApiConfig.roomAvailability(roomId.toString()),
      withAuth: false,
      query: {'check_in': fmt(checkIn), 'check_out': fmt(checkOut)},
    );
    return (data as Map<String, dynamic>)['is_available'] == true;
  }
}
