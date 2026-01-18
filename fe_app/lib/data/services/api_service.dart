import '../models/api_response_models.dart';
import '../models/room_model.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/storage_service.dart';

class ApiService {
  final DioClient _dioClient;
  final StorageService _storageService;

  ApiService(this._dioClient, this._storageService);

  // ============= Authentication =============

  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        '/auth/register',
        data: {'email': email, 'password': password, 'name': name},
      );

      final authResponse = AuthResponse.fromJson(response.data);
      await _storageService.saveToken(authResponse.accessToken);
      return authResponse;
    } catch (e) {
      rethrow;
    }
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      final authResponse = AuthResponse.fromJson(response.data);
      await _storageService.saveToken(authResponse.accessToken);
      return authResponse;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dioClient.dio.get('/auth/me');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _storageService.deleteToken();
  }

  // ============= Rooms =============

  Future<List<Room>> getRooms() async {
    try {
      final response = await _dioClient.dio.get('/rooms');
      return (response.data as List)
          .map((room) => Room.fromJson(room))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Room> getRoomById(String roomId) async {
    try {
      final response = await _dioClient.dio.get('/rooms/$roomId');
      return Room.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Room> createRoom({
    required String name,
    String? description,
    required int maxParticipants,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        '/rooms',
        data: {
          'name': name,
          'description': description,
          'maxParticipants': maxParticipants,
        },
      );
      return Room.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> joinRoom(String roomId) async {
    try {
      await _dioClient.dio.post('/rooms/$roomId/join');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> leaveRoom(String roomId) async {
    try {
      await _dioClient.dio.post('/rooms/$roomId/leave');
    } catch (e) {
      rethrow;
    }
  }

  Future<List<RoomMember>> getRoomMembers(String roomId) async {
    try {
      final response = await _dioClient.dio.get('/rooms/$roomId/members');
      return (response.data as List)
          .map((member) => RoomMember.fromJson(member))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> muteUser(String roomId, String userId) async {
    try {
      await _dioClient.dio.put('/rooms/$roomId/members/$userId/mute');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> unmuteUser(String roomId, String userId) async {
    try {
      await _dioClient.dio.put('/rooms/$roomId/members/$userId/unmute');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addTopic(String roomId, String topic) async {
    try {
      await _dioClient.dio.post(
        '/rooms/$roomId/topics',
        data: {'content': topic},
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<RoomTopic>> getRoomTopics(String roomId) async {
    try {
      final response = await _dioClient.dio.get('/rooms/$roomId/topics');
      return (response.data as List)
          .map((topic) => RoomTopic.fromJson(topic))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  // ============= Agora =============

  Future<AgoraTokenResponse> getAgoraToken(String roomId) async {
    try {
      final response = await _dioClient.dio.get('/rooms/$roomId/agora-token');
      return AgoraTokenResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
