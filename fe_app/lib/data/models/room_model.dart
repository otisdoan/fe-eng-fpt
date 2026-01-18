import 'user_model.dart';

enum RoomStatus { open, closed }

enum MemberRole { monitor, member }

class Room {
  final String id;
  final String name;
  final String? description;
  final RoomStatus status;
  final int maxMembers;
  final String monitorId;
  final String agoraChannelName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User? monitor;
  final List<RoomMember>? members;
  final List<RoomTopic>? topics;

  Room({
    required this.id,
    required this.name,
    this.description,
    required this.status,
    required this.maxMembers,
    required this.monitorId,
    required this.agoraChannelName,
    required this.createdAt,
    required this.updatedAt,
    this.monitor,
    this.members,
    this.topics,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      status: json['status'] == 'open' ? RoomStatus.open : RoomStatus.closed,
      maxMembers: json['maxMembers'] as int,
      monitorId: json['monitorId'] as String,
      agoraChannelName: json['agoraChannelName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      monitor: json['monitor'] != null ? User.fromJson(json['monitor']) : null,
      members: json['members'] != null
          ? (json['members'] as List)
                .map((m) => RoomMember.fromJson(m))
                .toList()
          : null,
      topics: json['topics'] != null
          ? (json['topics'] as List).map((t) => RoomTopic.fromJson(t)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'status': status == RoomStatus.open ? 'open' : 'closed',
      'maxMembers': maxMembers,
      'monitorId': monitorId,
      'agoraChannelName': agoraChannelName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  int get currentMemberCount => members?.length ?? 0;
  bool get isFull => currentMemberCount >= maxMembers;
}

class RoomMember {
  final String id;
  final String roomId;
  final String userId;
  final MemberRole role;
  final bool isMuted;
  final DateTime joinedAt;
  final User? user;

  RoomMember({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.role,
    required this.isMuted,
    required this.joinedAt,
    this.user,
  });

  factory RoomMember.fromJson(Map<String, dynamic> json) {
    return RoomMember(
      id: json['id'] as String,
      roomId: json['roomId'] as String,
      userId: json['userId'] as String,
      role: json['role'] == 'monitor' ? MemberRole.monitor : MemberRole.member,
      isMuted: json['isMuted'] as bool,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomId': roomId,
      'userId': userId,
      'role': role == MemberRole.monitor ? 'monitor' : 'member',
      'isMuted': isMuted,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  RoomMember copyWith({
    String? id,
    String? roomId,
    String? userId,
    MemberRole? role,
    bool? isMuted,
    DateTime? joinedAt,
    User? user,
  }) {
    return RoomMember(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      isMuted: isMuted ?? this.isMuted,
      joinedAt: joinedAt ?? this.joinedAt,
      user: user ?? this.user,
    );
  }
}

class RoomTopic {
  final String id;
  final String roomId;
  final String topic;
  final String createdBy;
  final DateTime createdAt;

  RoomTopic({
    required this.id,
    required this.roomId,
    required this.topic,
    required this.createdBy,
    required this.createdAt,
  });

  factory RoomTopic.fromJson(Map<String, dynamic> json) {
    return RoomTopic(
      id: json['id'] as String,
      roomId: json['roomId'] as String,
      topic: json['topic'] as String,
      createdBy: json['createdBy'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomId': roomId,
      'topic': topic,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
