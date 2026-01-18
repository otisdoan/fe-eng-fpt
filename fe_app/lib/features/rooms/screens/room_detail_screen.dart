import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/room_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../data/models/room_model.dart';
import '../../../core/providers/core_providers.dart';
import 'package:go_router/go_router.dart';

class RoomDetailScreen extends ConsumerStatefulWidget {
  final String roomId;

  const RoomDetailScreen({super.key, required this.roomId});

  @override
  ConsumerState<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends ConsumerState<RoomDetailScreen> {
  String _newTopic = '';
  bool _isInVoiceChannel = false;
  bool _isLoadingVoice = false;

  @override
  void dispose() {
    _leaveVoiceChannel();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  @override
  void initState() {
    super.initState();
    // Auto-join room when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _joinRoom();
    });
  }

  Future<void> _joinRoom() async {
    final controller = ref.read(roomActionsControllerProvider);
    final result = await controller.joinRoom(widget.roomId);

    if (!mounted) return;

    if (!result) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to join room'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _leaveRoom() async {
    final controller = ref.read(roomActionsControllerProvider);
    final result = await controller.leaveRoom(widget.roomId);

    if (!mounted) return;

    if (result) {
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to leave room'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _toggleMute(String userId, bool currentMuted) async {
    final controller = ref.read(roomActionsControllerProvider);
    final result = await controller.toggleMute(
      widget.roomId,
      userId,
      currentMuted,
    );

    if (!mounted) return;

    if (!result) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to toggle mute'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _joinVoiceChannel() async {
    setState(() => _isLoadingVoice = true);

    try {
      print('🎤 Starting to join voice channel...');
      final apiService = ref.read(apiServiceProvider);
      final agoraService = ref.read(agoraServiceProvider);

      // Get Agora token from backend
      print('🎤 Fetching Agora token from backend...');
      final tokenResponse = await apiService.getAgoraToken(widget.roomId);
      print(
        '🎤 Token received: appId=${tokenResponse.appId}, channel=${tokenResponse.channelName}, isMuted=${tokenResponse.isMuted}',
      );

      // Initialize Agora engine if not already done
      print('🎤 Initializing Agora engine...');
      await agoraService.initialize(tokenResponse.appId);
      print('🎤 Agora engine initialized');

      // Generate UID from user ID (hash to positive int)
      final userId = ref.read(authProvider).user?.id ?? '';
      final uid = userId.hashCode.abs() % 2147483647; // Max signed 32-bit int
      print('🎤 Generated UID: $uid from userId: $userId');

      // Join voice channel
      print('🎤 Joining voice channel: ${tokenResponse.channelName}');
      await agoraService.joinChannel(
        token: tokenResponse.token,
        channelName: tokenResponse.channelName,
        uid: uid,
        isMuted: tokenResponse.isMuted,
      );

      print('🎤 Successfully joined voice channel!');

      setState(() {
        _isInVoiceChannel = true;
        _isLoadingVoice = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Joined voice channel'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ Failed to join voice channel: $e');
      setState(() => _isLoadingVoice = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to join voice: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _leaveVoiceChannel() async {
    if (!_isInVoiceChannel) return;

    try {
      final agoraService = ref.read(agoraServiceProvider);
      await agoraService.leaveChannel();

      setState(() => _isInVoiceChannel = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Left voice channel'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to leave voice: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleMyMute() async {
    if (!_isInVoiceChannel) return;

    try {
      final agoraService = ref.read(agoraServiceProvider);
      final wasMuted = agoraService.isMuted;

      print('🎤 Toggling mute: $wasMuted -> ${!wasMuted}');
      await agoraService.toggleMute();
      print('🎤 Mute toggled successfully. Now muted: ${agoraService.isMuted}');

      setState(() {});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              agoraService.isMuted ? 'Microphone muted' : 'Microphone unmuted',
            ),
            backgroundColor: agoraService.isMuted
                ? Colors.orange
                : Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ Failed to toggle mute: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to toggle mute: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addTopic() async {
    if (_newTopic.trim().isEmpty) return;

    final controller = ref.read(roomActionsControllerProvider);
    final result = await controller.addTopic(widget.roomId, _newTopic.trim());

    if (!mounted) return;

    if (result) {
      setState(() {
        _newTopic = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Topic added successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to add topic'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showAddTopicDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Topic'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter topic',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            _newTopic = value;
          },
          onSubmitted: (_) {
            Navigator.of(context).pop();
            _addTopic();
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _addTopic();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roomAsync = ref.watch(roomProvider(widget.roomId));
    final membersAsync = ref.watch(roomMembersProvider(widget.roomId));
    final topicsAsync = ref.watch(roomTopicsProvider(widget.roomId));
    final currentUser = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: roomAsync.when(
          data: (room) => Text(room.name),
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('Error'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: _leaveRoom,
          ),
        ],
      ),
      body: roomAsync.when(
        data: (room) {
          final isMonitor =
              membersAsync.value?.any(
                (m) =>
                    m.userId == currentUser?.id && m.role == MemberRole.monitor,
              ) ??
              false;

          return Column(
            children: [
              // Room info section
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue.shade50,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (room.description != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        room.description!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.people,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${room.currentMemberCount}/${room.maxMembers} participants',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: room.status == RoomStatus.open
                                ? Colors.green
                                : Colors.grey,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            room.status
                                .toString()
                                .split('.')
                                .last
                                .toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (isMonitor) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'MONITOR',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Voice controls
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (!_isInVoiceChannel)
                      ElevatedButton.icon(
                        onPressed: _isLoadingVoice ? null : _joinVoiceChannel,
                        icon: _isLoadingVoice
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.phone),
                        label: const Text('Join Voice'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    if (_isInVoiceChannel) ...[
                      ElevatedButton.icon(
                        onPressed: _leaveVoiceChannel,
                        icon: const Icon(Icons.call_end),
                        label: const Text('Leave Voice'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Consumer(
                        builder: (context, ref, child) {
                          final agoraService = ref.watch(agoraServiceProvider);
                          final isMuted = agoraService.isMuted;

                          return ElevatedButton.icon(
                            onPressed: _toggleMyMute,
                            icon: Icon(isMuted ? Icons.mic_off : Icons.mic),
                            label: Text(isMuted ? 'Unmute' : 'Mute'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isMuted
                                  ? Colors.orange
                                  : Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),

              // Members section
              Expanded(
                flex: 2,
                child: membersAsync.when(
                  data: (members) {
                    if (members.isEmpty) {
                      return const Center(
                        child: Text('No members in this room'),
                      );
                    }

                    return ListView.builder(
                      itemCount: members.length,
                      itemBuilder: (context, index) {
                        final member = members[index];
                        final canControlMute =
                            isMonitor && member.userId != currentUser?.id;

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: member.role == MemberRole.monitor
                                ? Colors.orange
                                : Colors.blue,
                            child: Icon(
                              member.role == MemberRole.monitor
                                  ? Icons.star
                                  : Icons.person,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            member.user?.name ?? 'Unknown',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            member.role == MemberRole.monitor
                                ? 'Monitor'
                                : 'Member',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                member.isMuted ? Icons.mic_off : Icons.mic,
                                color: member.isMuted
                                    ? Colors.red
                                    : Colors.green,
                              ),
                              if (canControlMute) ...[
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: Icon(
                                    member.isMuted
                                        ? Icons.volume_up
                                        : Icons.volume_off,
                                    color: member.isMuted
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                  onPressed: () => _toggleMute(
                                    member.userId,
                                    member.isMuted,
                                  ),
                                  tooltip: member.isMuted ? 'Unmute' : 'Mute',
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) =>
                      Center(child: Text('Error loading members: $error')),
                ),
              ),

              const Divider(height: 1),

              // Topics section
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      color: Colors.grey.shade100,
                      child: Row(
                        children: [
                          Text(
                            'Topics',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          if (isMonitor)
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: _showAddTopicDialog,
                              tooltip: 'Add topic',
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: topicsAsync.when(
                        data: (topics) {
                          if (topics.isEmpty) {
                            return const Center(child: Text('No topics yet'));
                          }

                          return ListView.builder(
                            itemCount: topics.length,
                            itemBuilder: (context, index) {
                              final topic = topics[index];
                              return ListTile(
                                leading: const Icon(Icons.topic),
                                title: Text(topic.topic),
                                subtitle: Text(
                                  'Created ${_formatDate(topic.createdAt)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, _) =>
                            Center(child: Text('Error loading topics: $error')),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading room: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(roomProvider(widget.roomId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
