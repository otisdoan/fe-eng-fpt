class ApiConstants {
  // Base URL - adb reverse makes localhost work on physical devices
  static const String baseUrl = 'http://localhost:3000';

  // API Endpoints
  static const String authEndpoint = '/api/auth';
  static const String roomsEndpoint = '/api/rooms';
  static const String usersEndpoint = '/api/users';
  static const String agoraEndpoint = '/api/agora';

  // Auth
  static const String loginPath = '$authEndpoint/login';
  static const String registerPath = '$authEndpoint/register';
  static const String mePath = '$authEndpoint/me';

  // Rooms
  static const String createRoomPath = roomsEndpoint;
  static String roomDetailPath(String id) => '$roomsEndpoint/$id';
  static String joinRoomPath(String id) => '$roomsEndpoint/$id/join';
  static String leaveRoomPath(String id) => '$roomsEndpoint/$id/leave';
  static String roomMembersPath(String id) => '$roomsEndpoint/$id/members';

  // Agora
  static const String agoraTokenPath = '$agoraEndpoint/token';

  // Headers
  static const String contentType = 'application/json';
  static const String authHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer';
}
