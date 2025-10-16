import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/liveStreamApi.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'dart:async';

import 'package:savemom/features/live/all_live_stream.dart';
import 'package:savemom/features/live/live_chat.dart';
import 'package:savemom/features/main_screen.dart';

const appId = "5c70387f393e4798816f624c1c62865e";


class ChatMessage {
  final String id;
  final String userId;
  final String userName;
  final String message;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.userId,
    required this.userName,
    required this.message,
    required this.timestamp,
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      message: data['message'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'message': message,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}

class LiveStreamPage extends StatefulWidget {
  final LiveStreamItem streamData;
  final String currentUserId = Userapi.getUserID() ?? "";
  final String currentUserName = Get.find<MainController>().name.text;

   LiveStreamPage({
    Key? key,
    required this.streamData,

  }) : super(key: key);

  @override
  State<LiveStreamPage> createState() => _LiveStreamPageState();
}

class _LiveStreamPageState extends State<LiveStreamPage> {
  late RtcEngine _engine;
  bool _localUserJoined = false;
  bool _isOwner = false;
  bool _muted = false;
  bool _cameraOff = false;
  bool _showChat = false;
  int _viewerCount = 0;
  Set<int> _remoteUids = {};

  // Chat related
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();


  String? _token;
  int? _broadcasterUid;
  // Function to get token - replace with your actual token generation logic


  @override
  void initState() {
    super.initState();
    print("User ID : ${widget.currentUserId} ${widget.streamData.ownerID}");
    _isOwner = widget.currentUserId == widget.streamData.ownerID;

    initAgora();
  }

  Future<void> initAgora() async {
    try {
      
      final req = await Liveapi.getAgoraToken(widget.streamData.id);

      if(req.success){
        _token = req.id;
      }else{
        Get.back();

        showToast("Authentication Failed".tr, false);
      }
      
      if (_isOwner) {
        await [Permission.microphone, Permission.camera].request();
      }

      _engine = createAgoraRtcEngine();
      await _engine.initialize(const RtcEngineContext(
        appId: appId,
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
      ));

_engine.registerEventHandler(
  RtcEngineEventHandler(
    onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
      debugPrint('User ${connection.localUid} joined channel');
      setState(() {
        _localUserJoined = true;
        if (_isOwner) {
          _broadcasterUid = connection.localUid;
        }
      });
    },
    onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
      debugPrint("Remote user $remoteUid joined");
      setState(() {
        _remoteUids.add(remoteUid);
        // If we don't have a broadcaster UID yet and this is the first remote user,
        // it's likely the broadcaster
        if (_broadcasterUid == null && !_isOwner) {
          _broadcasterUid = remoteUid;
        }
        _viewerCount = _remoteUids.length;
      });
    },
    onUserOffline: (RtcConnection connection, int remoteUid,
        UserOfflineReasonType reason) {
      debugPrint("Remote user $remoteUid left channel");
      setState(() {
        _remoteUids.remove(remoteUid);
        if (_broadcasterUid == remoteUid) {
          _broadcasterUid = null;
        }
        _viewerCount = _remoteUids.length;
      });
    },
  ),
);
      if (_isOwner) {
        await _engine.enableVideo();
        await _engine.startPreview();
        await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

        await Liveapi.changeStreamStatus(widget.streamData.id,"live");
      } else {
        await _engine.setClientRole(role: ClientRoleType.clientRoleAudience);
      }

      await _engine.joinChannel(
        token: _token!,
        channelId: widget.streamData.id,
        uid: 0,
        options: const ChannelMediaOptions(),
      );
    } catch (e) {
      debugPrint('Error initializing Agora: $e');
      // Handle error - maybe show error dialog or navigate back
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to initialize stream: $e'.tr)),
      );
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _chatScrollController.dispose();
    _dispose();
    super.dispose();
  }

  Future<void> _dispose() async {
    await _engine.leaveChannel();
    await _engine.release();
  }



Widget _buildStreamView() {
  if (_isOwner) {
    // Broadcaster view - show their own camera
    return _localUserJoined && !_cameraOff
        ? AgoraVideoView(
            controller: VideoViewController(
              rtcEngine: _engine,
              canvas: const VideoCanvas(uid: 0),
            ),
          )
        : Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
  } else {
    // Viewer view - show broadcaster's feed
    if (_localUserJoined) {
      // For viewers, we need to show the broadcaster's video
      // If there are remote users, the first one should be the broadcaster
      if (_remoteUids.isNotEmpty) {
        return AgoraVideoView(
          controller: VideoViewController.remote(
            rtcEngine: _engine,
            canvas: VideoCanvas(uid: _remoteUids.first),
            connection: RtcConnection(channelId: widget.streamData.id),
          ),
        );
      } else {
        // If no remote users detected yet, try to show broadcaster with uid 0
        return AgoraVideoView(
          controller: VideoViewController.remote(
            rtcEngine: _engine,
            canvas: const VideoCanvas(uid: 0),
            connection: RtcConnection(channelId: widget.streamData.id),
          ),
        );
      }
    } else {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.live_tv, color: Colors.white, size: 60),
              SizedBox(height: 16),
              Text(
                'Connecting to stream...'.tr,
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),
        ),
      );
    }
  }
}
AppBar buildStreamAppBar(BuildContext context) {
  return AppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    leading: GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        margin: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.arrow_back, color: Colors.white, size: 20),
      ),
    ),
    titleSpacing: 0,
    title: Row(
      children: [

      ],
    ),
    actions: [
      Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 4),
            Text(
              'LIVE'.tr,
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      SizedBox(width: 8),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.visibility, color: Colors.white, size: 12),
            SizedBox(width: 4),
            Text(
              '$_viewerCount',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
      SizedBox(width: 8),
    ],
  );
}

  Widget _buildBroadcasterControls() {
    if (!_isOwner) return SizedBox.shrink();

    return Positioned(
      bottom: 20,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          LiveChatBottomSheet(streamId: widget.streamData.id),

          SizedBox(width: 16),


          _buildControlButton(
            onPressed: _onToggleMute,
            icon: _muted ? Icons.mic_off : Icons.mic,
            isActive: !_muted,
          ),
          SizedBox(width: 16),
          _buildControlButton(
            onPressed: _onToggleCamera,
            icon: _cameraOff ? Icons.videocam_off : Icons.videocam,
            isActive: !_cameraOff,
          ),
          SizedBox(width: 16),
          _buildControlButton(
            onPressed: _onSwitchCamera,
            icon: Icons.switch_camera,
            isActive: true,
          ),
          SizedBox(width: 16),
          GestureDetector(
            onTap: _onEndStream,
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(Icons.call_end, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required VoidCallback onPressed,
    required IconData icon,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.white.withOpacity(0.3),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.black : Colors.white,
          size: 20,
        ),
      ),
    );
  }

  void _onToggleMute() {
    setState(() => _muted = !_muted);
    _engine.muteLocalAudioStream(_muted);
  }

  void _onToggleCamera() {
    setState(() => _cameraOff = !_cameraOff);
    _engine.muteLocalVideoStream(_cameraOff);
  }

  void _onSwitchCamera() {
    _engine.switchCamera();
  }

  void _onEndStream() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('End Stream'.tr),
        content: Text('Are you sure you want to end this live stream?'.tr),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () async {
              await Liveapi.changeStreamStatus(widget.streamData.id, "completed");
              Navigator.pop(context);
              _dispose();
              Get.offAll(()=>MainScreen());
            },
            child: Text('End Stream'.tr, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildStreamAppBar(context),
      backgroundColor: Colors.black,
      body: Stack(
        children: [

          _buildStreamView(),
          
          // Broadcaster controls (only for owner)
          _buildBroadcasterControls(),

        ],
      ),
    );
  }
}