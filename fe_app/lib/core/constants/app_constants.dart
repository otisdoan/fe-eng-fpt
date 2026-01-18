class AppConstants {
  // App Info
  static const String appName = 'Speaking Room';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'theme_mode';

  // Room Constants
  static const int maxRoomMembers = 10;
  static const int minRoomNameLength = 3;
  static const int maxRoomNameLength = 50;

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Socket Events
  static const String socketRoomJoin = 'room:join';
  static const String socketRoomLeave = 'room:leave';
  static const String socketRoomMemberList = 'room:member-list';
  static const String socketRoomUserJoined = 'room:user-joined';
  static const String socketRoomUserLeft = 'room:user-left';
  static const String socketMonitorMuteUser = 'monitor:mute-user';
  static const String socketMonitorUnmuteUser = 'monitor:unmute-user';
  static const String socketMemberMicStatus = 'member:mic-status';
  static const String socketRoomTopicChanged = 'room:topic-changed';

  // Error Messages
  static const String networkError =
      'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unauthorizedError = 'Unauthorized. Please login again.';
  static const String unknownError = 'An unknown error occurred.';
}
