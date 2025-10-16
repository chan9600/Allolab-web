import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/liveStreamApi.dart';
import 'package:savemom/features/live/create_live.dart';
import 'package:savemom/features/live/live_stream_page.dart';

class BroadcasterLiveStreamsPage extends StatefulWidget {
  const BroadcasterLiveStreamsPage({Key? key}) : super(key: key);

  @override
  State<BroadcasterLiveStreamsPage> createState() => _BroadcasterLiveStreamsPageState();
}

class _BroadcasterLiveStreamsPageState extends State<BroadcasterLiveStreamsPage>
    with TickerProviderStateMixin {
  List<LiveStreamItem> streams = [];
  bool isLoading = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    fetchBroadcasterStreams();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  final statusOrder = {
  'live': 0,
  'scheduled': 1,
  'completed': 2,
};

  Future<void> fetchBroadcasterStreams() async {
    try {
      // Replace with your actual API call for broadcaster's streams
      final response = await Liveapi.allLiveStreams();
      if (response.success) {
        final List items = response.items;
        setState(() {
          streams = items.map((json) => LiveStreamItem.fromJson(json)).toList();
          streams.sort((a, b) {
  final aOrder = statusOrder[a.status] ?? 999;
  final bOrder = statusOrder[b.status] ?? 999;
  return aOrder.compareTo(bOrder);
});
          isLoading = false;
        });
        _animationController.forward();
      } else {
        throw Exception("Failed to load live streams");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Error: $e");
    }
  }

  Future<void> _refreshStreams() async {
    setState(() {
      isLoading = true;
    });
    await fetchBroadcasterStreams();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'live':
        return Colors.red;
      case 'scheduled':
        return Colors.blue;
      case 'ended':
        return Colors.grey;
      case 'paused':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'live':
        return Icons.radio_button_checked;
      case 'scheduled':
        return Icons.schedule;
      case 'ended':
        return Icons.stop_circle;
      case 'paused':
        return Icons.pause_circle;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getStatusColor(status),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getStatusIcon(status),
            size: 14,
            color: _getStatusColor(status),
          ),
          const SizedBox(width: 6),
          Text(
            status.toUpperCase().tr,
            style: TextStyle(
              color: _getStatusColor(status),
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(LiveStreamItem stream) {
    String buttonText;
    IconData buttonIcon;
    Color buttonColor;
    VoidCallback? onPressed;

    switch (stream.status.toLowerCase()) {
      case 'scheduled':
        buttonText = 'Start Live';
        buttonIcon = Icons.play_arrow;
        buttonColor = getPrimaryColor(context);
        onPressed = () => _startLiveStream(stream);
        break;
      case 'live':
        buttonText = 'Resume';
        buttonIcon = Icons.videocam;
        buttonColor = Colors.red;
        onPressed = () => _resumeLiveStream(stream);
        break;
      case 'paused':
        buttonText = 'Resume';
        buttonIcon = Icons.play_arrow;
        buttonColor = Colors.orange;
        onPressed = () => _resumeLiveStream(stream);
        break;
      case 'completed':
        buttonText = 'Ended';
        buttonIcon = Icons.stop;
        buttonColor = Colors.grey;
        onPressed = null;
        break;
      default:
        buttonText = 'View';
        buttonIcon = Icons.visibility;
        buttonColor = Colors.blue;
        onPressed = () => _viewStream(stream);
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(buttonIcon, size: 18),
        label: Text(
          buttonText.tr,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: onPressed != null ? buttonColor : Colors.grey.shade300,
          foregroundColor: onPressed != null ? Colors.white : Colors.grey.shade600,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: onPressed != null ? 2 : 0,
        ),
      ),
    );
  }

  Widget _buildStreamCard(LiveStreamItem stream, int index) {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - _fadeAnimation.value)),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              margin: EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: 16,
                top: index == 0 ? 16 : 0,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: Colors.grey.shade100,
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with title and status
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stream.title.tr,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildStatusChip(stream.status),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Description
                    Text(
                      stream.description.tr,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Stream details
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          // Start time row
                          Row(
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 16,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Start Time:".tr,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _formatDateTime(stream.startTime),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 12),
                          
                          // Created at row
                          Row(
                            children: [
                              Icon(
                                Icons.add_circle_outline,
                                size: 16,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Created:".tr,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _formatDateTime(stream.createdAt),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 12),
                          
                          // Chat status row
                          Row(
                            children: [
                              Icon(
                                stream.chatStatus ? Icons.chat : Icons.chat_bubble_outline,
                                size: 16,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Chat:".tr,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: stream.chatStatus
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  stream.chatStatus ? "Enabled".tr : "Disabled".tr,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: stream.chatStatus ? Colors.green : Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Action button
                    _buildActionButton(stream),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final DateTime dateTime = DateTime.parse(dateTimeString);
      return DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);
    } catch (e) {
      return dateTimeString;
    }
  }

  void _startLiveStream(LiveStreamItem stream) {
    // Implement start live stream functionality
    print("Starting live stream: ${stream.id}");
    // Navigate to live streaming interface
    Get.to(() => LiveStreamPage(streamData: stream));
  }

  void _resumeLiveStream(LiveStreamItem stream) {
    // Implement resume live stream functionality
    print("Resuming live stream: ${stream.id}");
    // Navigate to live streaming interface
    Get.to(() => LiveStreamPage(streamData: stream));
  }

  void _viewStream(LiveStreamItem stream) {
    // Implement view stream functionality
    print("Viewing stream: ${stream.id}");
    Get.to(() => LiveStreamPage(streamData: stream));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Get.to(() => LiveStreamCreatePage());
          await fetchBroadcasterStreams();
        },
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label:  Text(
          "Create Stream".tr,
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: Row(
          children: [
            Icon(
              Icons.broadcast_on_personal,
              size: 28,
            ),
            SizedBox(width: 12),
            Text(
              "My Live Streams".tr,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: _refreshStreams,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: "Refresh",
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.grey.shade200,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshStreams,
        color: Colors.blue.shade600,
        child: isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Loading your streams...".tr,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            : streams.isEmpty
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Center(
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.7,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.videocam_off_outlined,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              "No Live Streams Yet".tr,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Create your first live stream to get started".tr,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () async {
                                await Get.to(() => LiveStreamCreatePage());
                                await fetchBroadcasterStreams();
                              },
                              icon: const Icon(Icons.add),
                              label:  Text("Create Stream".tr),
                              style: ElevatedButton.styleFrom(
                            
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 100),
                    itemCount: streams.length,
                    itemBuilder: (context, index) => _buildStreamCard(streams[index], index),
                  ),
      ),
    );
  }
}

class LiveStreamItem {
  final String id;
  final String ownerID;
  final String title;
  final String description;
  final String? slug;
  final bool chatStatus;
  final String status;
  final String startTime;
  final String? endTime;
  final String createdAt;
  final bool enabled;
  final String? ownerName;
  final String? ownerImage;


  LiveStreamItem({
    required this.id,
    required this.ownerID,
    required this.title,
    required this.description,
    this.slug,
    required this.chatStatus,
    required this.status,
    required this.startTime,
    this.endTime,
    required this.createdAt,
    required this.enabled,
    required this.ownerImage,
    required this.ownerName
  });

  factory LiveStreamItem.fromJson(Map<String, dynamic> json) {
    return LiveStreamItem(
      id: json['id'],
      ownerID: json['ownerID'],
      title: json['title'],
      description: json['description'],
      slug: json['slug'],
      chatStatus: json['chatStatus'],
      status: json['status'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      createdAt: json['createdAt'],
      enabled: json['enabled'],
      ownerName:json["owner"]["name"],
      ownerImage:json["owner"]["image"]

    );
  }
}