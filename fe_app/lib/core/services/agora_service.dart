import 'dart:io' show Platform;
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

class AgoraService {
  RtcEngine? _engine;
  bool _isJoined = false;
  bool _isMuted = false;

  bool get isJoined => _isJoined;
  bool get isMuted => _isMuted;

  // Callbacks
  Function(int uid, bool muted)? onUserMuteAudio;
  Function(int uid)? onUserJoined;
  Function(int uid)? onUserLeft;
  Function()? onJoinSuccess;
  Function(String error)? onError;

  Future<void> initialize(String appId) async {
    if (_engine != null) return;

    // Request microphone permission only on mobile platforms
    if (Platform.isIOS || Platform.isAndroid) {
      print('🎤 Requesting microphone permission...');
      final status = await Permission.microphone.request();
      print('🎤 Permission status: $status');
    } else {
      print('🎤 Desktop platform - using Info.plist permissions');
    }

    // Create RTC engine
    _engine = createAgoraRtcEngine();

    await _engine!.initialize(
      RtcEngineContext(
        appId: appId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),
    );

    // Register event handlers
    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          print('✅ Agora: Joined channel ${connection.channelId}');
          _isJoined = true;
          onJoinSuccess?.call();
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          print('👤 Agora: User $remoteUid joined');
          onUserJoined?.call(remoteUid);
        },
        onUserOffline:
            (
              RtcConnection connection,
              int remoteUid,
              UserOfflineReasonType reason,
            ) {
              print('👋 Agora: User $remoteUid left (reason: $reason)');
              onUserLeft?.call(remoteUid);
            },
        onUserMuteAudio: (RtcConnection connection, int remoteUid, bool muted) {
          print(
            '🔇 Agora: User $remoteUid ${muted ? "MUTED" : "UNMUTED"} their mic',
          );
          onUserMuteAudio?.call(remoteUid, muted);
        },
        onRemoteAudioStateChanged:
            (
              RtcConnection connection,
              int remoteUid,
              RemoteAudioState state,
              RemoteAudioStateReason reason,
              int elapsed,
            ) {
              print(
                '🎵 Agora: Remote audio state changed - uid: $remoteUid, state: $state, reason: $reason',
              );
            },
        onAudioVolumeIndication:
            (
              RtcConnection connection,
              List<AudioVolumeInfo> speakers,
              int speakerNumber,
              int totalVolume,
            ) {
              print(
                '🎙️ VOLUME EVENT: speakers count=$speakerNumber, totalVolume=$totalVolume',
              );
              for (var speaker in speakers) {
                print(
                  '  📊 Speaker UID=${speaker.uid}, volume=${speaker.volume}, vad=${speaker.vad}',
                );
                if (speaker.volume! > 0) {
                  if (speaker.uid == 0) {
                    print(
                      '🗣️ Agora: I am speaking with volume ${speaker.volume}',
                    );
                  } else {
                    print(
                      '🗣️ Agora: User ${speaker.uid} is speaking with volume ${speaker.volume}',
                    );
                  }
                }
              }
            },
        onActiveSpeaker: (RtcConnection connection, int uid) {
          print('🔊 Agora: Active speaker is UID $uid');
        },
        onError: (ErrorCodeType err, String msg) {
          print('❌ Agora Error: $err - $msg');
          onError?.call(msg);
        },
      ),
    );

    // Enable audio module
    await _engine!.enableAudio();
    print('🎤 Audio module enabled');

    // Note: setEnableSpeakerphone may cause issues, will be set after joining

    // Set high quality audio profile for voice chat
    await _engine!.setAudioProfile(
      profile: AudioProfileType.audioProfileMusicHighQuality,
      scenario: AudioScenarioType.audioScenarioChatroom,
    );
    print('🎵 Audio profile set to high quality');

    // Enable volume indicator to monitor speaking
    await _engine!.enableAudioVolumeIndication(
      interval: 500,
      smooth: 3,
      reportVad: true,
    );
    print('📊 Audio volume indication enabled');

    print('✅ Agora engine initialization completed');
  }

  Future<void> joinChannel({
    required String token,
    required String channelName,
    required int uid,
    bool isMuted = false,
  }) async {
    if (_engine == null) {
      throw Exception('Agora engine not initialized');
    }

    if (_isJoined) {
      print('⚠️ Already in a channel, leaving first...');
      await leaveChannel();
    }

    print('🎤 Joining channel: $channelName with UID: $uid, isMuted: $isMuted');

    // Join channel with broadcaster role so others can hear you
    await _engine!.joinChannel(
      token: token,
      channelId: channelName,
      uid: uid,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        channelProfile: ChannelProfileType.channelProfileCommunication,
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
      ),
    );

    print('📡 Join channel request sent, waiting for callback...');

    // Set initial mute state
    _isMuted = isMuted;
    await _engine!.muteLocalAudioStream(isMuted);
    print('🎤 Initial mute state set to: ${isMuted ? "MUTED" : "UNMUTED"}');

    // Enable speakerphone on mobile after joining (iOS/Android only)
    if (Platform.isIOS || Platform.isAndroid) {
      try {
        await _engine!.setEnableSpeakerphone(true);
        print('🔊 Speakerphone enabled');
      } catch (e) {
        print('⚠️ Could not enable speakerphone: $e');
      }
    }

    // Adjust playback volume to max
    await _engine!.adjustPlaybackSignalVolume(100);
    print('🔊 Playback volume set to 100%');

    // Adjust recording volume
    await _engine!.adjustRecordingSignalVolume(100);
    print('🎤 Recording volume set to 100%');
  }

  Future<void> leaveChannel() async {
    if (_engine == null || !_isJoined) return;

    await _engine!.leaveChannel();
    _isJoined = false;
    _isMuted = false;
  }

  Future<void> toggleMute() async {
    if (_engine == null || !_isJoined) {
      print(
        '⚠️ Cannot toggle mute: engine=${_engine != null}, joined=$_isJoined',
      );
      return;
    }

    _isMuted = !_isMuted;
    print(
      '🎤 Toggling local audio stream to: ${_isMuted ? "MUTED" : "UNMUTED"}',
    );
    await _engine!.muteLocalAudioStream(_isMuted);
    print('🎤 Local audio stream toggled successfully');
  }

  Future<void> setMuted(bool muted) async {
    if (_engine == null || !_isJoined) {
      print('⚠️ Cannot set mute: engine=${_engine != null}, joined=$_isJoined');
      return;
    }

    _isMuted = muted;
    print(
      '🎤 Setting local audio stream to: ${_isMuted ? "MUTED" : "UNMUTED"}',
    );
    await _engine!.muteLocalAudioStream(muted);
    print('🎤 Local audio stream set successfully');
  }

  Future<void> dispose() async {
    await leaveChannel();
    await _engine?.release();
    _engine = null;
  }
}
