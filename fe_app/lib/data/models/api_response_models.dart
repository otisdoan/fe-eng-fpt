import 'user_model.dart';

class AuthResponse {
  final String accessToken;
  final User user;

  AuthResponse({required this.accessToken, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] as String,
      user: User.fromJson(json['user']),
    );
  }
}

class AgoraTokenResponse {
  final String token;
  final String appId;
  final String channelName;
  final int uid;
  final String role;
  final bool isMuted;

  AgoraTokenResponse({
    required this.token,
    required this.appId,
    required this.channelName,
    required this.uid,
    required this.role,
    required this.isMuted,
  });

  factory AgoraTokenResponse.fromJson(Map<String, dynamic> json) {
    return AgoraTokenResponse(
      token: json['token'] as String,
      appId: json['appId'] as String,
      channelName: json['channelName'] as String,
      uid: json['uid'] as int,
      role: json['role'] as String,
      isMuted: json['isMuted'] as bool,
    );
  }
}
