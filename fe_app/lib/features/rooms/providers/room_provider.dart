import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/services/api_service.dart';
import '../../../data/models/room_model.dart';
import '../../../core/providers/core_providers.dart';

// Rooms List Provider
final roomsProvider = FutureProvider<List<Room>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  return await apiService.getRooms();
});

// Single Room Provider
final roomProvider = FutureProvider.family<Room, String>((ref, roomId) async {
  final apiService = ref.watch(apiServiceProvider);
  return await apiService.getRoomById(roomId);
});

// Room Members Provider
final roomMembersProvider = FutureProvider.family<List<RoomMember>, String>((
  ref,
  roomId,
) async {
  final apiService = ref.watch(apiServiceProvider);
  return await apiService.getRoomMembers(roomId);
});

// Room Topics Provider
final roomTopicsProvider = FutureProvider.family<List<RoomTopic>, String>((
  ref,
  roomId,
) async {
  final apiService = ref.watch(apiServiceProvider);
  return await apiService.getRoomTopics(roomId);
});

// Room Actions Controller
class RoomActionsController {
  final ApiService _apiService;
  final Ref _ref;

  RoomActionsController(this._apiService, this._ref);

  Future<Room> createRoom({
    required String name,
    String? description,
    required int maxParticipants,
  }) async {
    final room = await _apiService.createRoom(
      name: name,
      description: description,
      maxParticipants: maxParticipants,
    );
    _ref.invalidate(roomsProvider);
    return room;
  }

  Future<bool> joinRoom(String roomId) async {
    try {
      await _apiService.joinRoom(roomId);
      _ref.invalidate(roomProvider(roomId));
      _ref.invalidate(roomMembersProvider(roomId));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> leaveRoom(String roomId) async {
    try {
      await _apiService.leaveRoom(roomId);
      _ref.invalidate(roomProvider(roomId));
      _ref.invalidate(roomMembersProvider(roomId));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleMute(
    String roomId,
    String userId,
    bool currentMuted,
  ) async {
    try {
      if (currentMuted) {
        await _apiService.unmuteUser(roomId, userId);
      } else {
        await _apiService.muteUser(roomId, userId);
      }
      _ref.invalidate(roomMembersProvider(roomId));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> addTopic(String roomId, String topic) async {
    try {
      await _apiService.addTopic(roomId, topic);
      _ref.invalidate(roomTopicsProvider(roomId));
      return true;
    } catch (e) {
      return false;
    }
  }
}

final roomActionsControllerProvider = Provider<RoomActionsController>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return RoomActionsController(apiService, ref);
});
