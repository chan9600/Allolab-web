import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/requests/chatApi.dart';
import 'package:savemom/components/custom_app_bar.dart';
import 'package:savemom/features/chat/chat_page.dart';

class ConversationsPage extends StatefulWidget {
  final String? id;

  const ConversationsPage({Key? key, required this.id}) : super(key: key);

  @override
  State<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends State<ConversationsPage> {
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  int? selectUser;
  PageStorageBucket storageBucket = PageStorageBucket();
  Widget selectPageView = SizedBox();
  bool isMobile = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.id;
    var width = MediaQuery.of(context).size.width;

    if (userId == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 60, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                "User Not Logged In".tr,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: Text("Go Back".tr),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      // backgroundColor: Colors.grey[50],
      appBar: width < 600 ? CustomAppBar("Chat".tr, context) : null,
      body: Row(
        children: [
          Expanded(
            child: Container(
              width: 400,
              child: Column(
                children: [
                  // Search Bar with enhanced design
                  Container(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search conversations...'.tr,
                          // hintStyle: TextStyle(color: Colors.grey[400]),
                          prefixIcon: Icon(Icons.search),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close,
                                      color: Colors.grey),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                        ),
                        onChanged: (val) {
                          setState(() {
                            searchQuery = val.toLowerCase();
                          });
                        },
                      ),
                    ),
                  ),

                  // Conversations List
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('conversations')
                          .where('participants', arrayContains: userId)
                          .orderBy('updatedAt', descending: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(
                                    color: Colors.blue[400]),
                                const SizedBox(height: 16),
                                Text(
                                  "Loading conversations...".tr,
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          );
                        }

                        final conversations = snapshot.data!.docs;

                        if (conversations.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.chat_bubble_outline,
                                    size: 80, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text(
                                  "No conversations yet".tr,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Start a new conversation".tr,
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          // padding: const EdgeInsets.only(top: 8),
                          itemCount: conversations.length,
                          itemBuilder: (context, index) {
                            final convo = conversations[index];
                            final participants =
                                List<String>.from(convo['participants']);
                            final otherUserId =
                                participants.firstWhere((id) => id != userId);
                            final lastMessage =
                                convo['lastMessage'] ?? 'No messages yet';
                            final timestamp = convo['lastMessageTimestamp'] !=
                                    null
                                ? formatTimestamp(convo['lastMessageTimestamp'])
                                : null;
                            // final timestamp = null;

                            return FutureBuilder(
                              future: Chatapi.getUser(otherUserId),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting&&isMobile==true) {
                                  return _buildShimmerLoadingTile();
                                }

                                if (!snapshot.hasData || snapshot.hasError) {
                                  return const SizedBox();
                                }

                                final data = snapshot.data;
                                final userName = data?.item?["name"] ?? "User";
                                final userImage = data?.item?["image"];

                                if (searchQuery.isNotEmpty &&
                                    !userName
                                        .toLowerCase()
                                        .contains(searchQuery)) {
                                  return const SizedBox();
                                }

                                // Check if message is read
                                // final readBy = convo['readBy'] != null
                                //     ? List<String>.from(convo['readBy'])
                                //     : [];
                                // final isUnread = !readBy.contains(userId);
                                final isUnread = false;

                                return Card(
                                  elevation: 0,
                                  color:selectUser==index?Colors.grey[200]:
                                      isUnread ? Colors.blue[50] : Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap:width<600? () {
                                      Get.to(() => ChatPage(
                                            name: data?.item?["name"] ?? "User",
                                            image: data?.item?["image"],
                                            conversationId: convo.id,
                                            currentUserId: userId,
                                            otherUserId: otherUserId,
                                          ));
                                    }:(){
                                      setState(() {
                                        selectPageView=ChatPage(
                                            name: data?.item?["name"] ?? "User",
                                            image: data?.item?["image"],
                                            conversationId: convo.id,
                                            currentUserId: userId,
                                            otherUserId: otherUserId,
                                          );
                                          isMobile=false;
                                          selectUser=index;
                                      });
                                    },
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        radius: 28,
                                        backgroundColor: Colors.grey[200],
                                        backgroundImage: userImage != null
                                            ? NetworkImage(userImage)
                                            : null,
                                        child: userImage == null ||
                                                userImage!.isEmpty
                                            ? Text(
                                                "${userName[0].toUpperCase()}"
                                                    .tr,
                                                style: TextStyle(
                                                    color: Colors.blueGrey[800],
                                                    fontWeight:
                                                        FontWeight.bold))
                                            : null,
                                      ),
                                      title: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              "${userName}".tr,
                                              style: TextStyle(
                                                fontWeight: isUnread
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontSize: 16,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          if (timestamp != null)
                                            Text(
                                              timestamp.tr,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                        ],
                                      ),
                                      subtitle: Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                "${lastMessage}".tr,
                                                style: TextStyle(
                                                  color: isUnread
                                                      ? Colors.black87
                                                      : Colors.grey[600],
                                                  fontSize: 14,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (isUnread)
                                              Container(
                                                margin: const EdgeInsets.only(
                                                    left: 8),
                                                width: 10,
                                                height: 10,
                                                decoration: BoxDecoration(
                                                  color: Colors.blue,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          isMobile
              ? SizedBox()
              : Expanded(
                  child: SizedBox(
                  child:
                      PageStorage(bucket: storageBucket, child: selectPageView),
                ))
        ],
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     // Start new conversation
      //     ScaffoldMessenger.of(context).showSnackBar(
      //       const SnackBar(content: Text('New conversation feature coming soon')),
      //     );
      //   },
      //   backgroundColor: Colors.blue[600],
      //   child: const Icon(Icons.chat, color: Colors.white),
      // ),
    );
  }

  // Shimmer loading effect for conversations
  Widget _buildShimmerLoadingTile() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: ListTile(
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: Colors.grey[300],
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 120,
                  height: 18,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 8),
                Container(
                  width: 200,
                  height: 14,
                  color: Colors.grey[200],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String formatTimestamp(String timestamp) {
  final dateTime = DateTime.parse(timestamp);
  final now = DateTime.now();
  final difference = now.difference(dateTime);

  // Today - show time only
  if (difference.inDays == 0) {
    return DateFormat('h:mm a').format(dateTime.toLocal());
  }
  // Yesterday
  else if (difference.inDays == 1) {
    return 'Yesterday, ${DateFormat('h:mm a').format(dateTime.toLocal())}';
  }
  // Within the last week
  else if (difference.inDays < 7) {
    return DateFormat('E, h:mm a')
        .format(dateTime.toLocal()); // Day of week + time
  }
  // More than a week
  else {
    return DateFormat('MMM d, h:mm a')
        .format(dateTime.toLocal()); // Month + day + time
  }
}
