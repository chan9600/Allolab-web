import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:get/instance_manager.dart';
import 'package:get/route_manager.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:savemom/api/requests/chatApi.dart';
import 'dart:io';

import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/services/firebase.dart';

class ChatPage extends StatefulWidget {
  final String? conversationId;
  final String currentUserId;
  final String otherUserId;
  final String name;
  final String? image;

  const ChatPage({
    Key? key,
    required this.conversationId,
    required this.currentUserId,
    required this.otherUserId,
    required this.name,
    required this.image,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  String? conversationId;
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  bool _isComposing = false;

  @override
  void initState() {
    super.initState();
    conversationId = widget.conversationId;
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> sendMessage({String? imageUrl}) async {
    final text = messageController.text.trim();
    final String messageType = imageUrl != null ? 'image' : 'text';
    
    // Return if trying to send empty text message
    if (text.isEmpty && messageType == 'text') return;

    final now = DateTime.now().toUtc();

    // If new chat, create conversation
    if (conversationId == null) {
      final convoDoc = await FirebaseFirestore.instance.collection('conversations').add({
        'participants': [widget.currentUserId, widget.otherUserId],
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'lastMessage': messageType == 'image' ? '📷 Image' : text,
        'lastMessageTimestamp': now.toIso8601String(),
      });
      conversationId = convoDoc.id;
    }

    final msgRef = FirebaseFirestore.instance
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc();

    // Create message data based on message type
    final messageData = {
      'senderId': widget.currentUserId,
      'timestamp': now.toIso8601String(),
      'readBy': [widget.currentUserId],
      'type': messageType,
    };
    
    // Add either text or fileUrl depending on message type
    if (messageType == 'text') {
      messageData['text'] = text;
    } else {
      messageData['fileUrl'] = imageUrl as dynamic;
      // We can also add text caption if needed
      if (text.isNotEmpty) {
        messageData['text'] = text;
      }
    }

    await msgRef.set(messageData);

    // Update conversation metadata
    await FirebaseFirestore.instance.collection('conversations').doc(conversationId).update({
      'lastMessage': messageType == 'image' ? '📷 Image' : text,
      'lastMessageTimestamp': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
    });


    final name = Get.find<MainController>().name.text;
    final image = Get.find<MainController>().image;


    Chatapi.trigger( messageType == 'image' ? '📷 Image' : text, widget.otherUserId,name, image );


    messageController.clear();
    setState(() {
      _isComposing = false;
    });
    
    // Small delay to ensure new message is rendered before scrolling
    Future.delayed(Duration(milliseconds: 100), () {
      scrollToBottom();
    });
  }
  
  Future<void> uploadImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 1800,
      maxHeight: 1800,
      imageQuality: 85,
    );
    
    if (pickedFile == null) return;
    
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(),
      ),
    );
    
    try {
      // Upload to Firebase Storage
      final file = File(pickedFile.path);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${widget.currentUserId}.jpg';
      final storageRef = FirebaseStorage.instance.ref().child('chat_images/$fileName');
      
      final uploadTask = storageRef.putFile(file);
      final snapshot = await uploadTask.whenComplete(() {});
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      // Close loading dialog
      Navigator.of(context).pop();
      
      // Send message with image
      await sendMessage(imageUrl: downloadUrl);
    } catch (e) {
      // Close loading dialog
      Navigator.of(context).pop();
      
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload image: $e'.tr)),
      );
    }
  }
  
  void showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Share Media'.tr,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentOption(
                  icon: Icons.camera_alt,
                  label: 'Camera'.tr,
                  onTap: () {
                    Navigator.pop(context);
                    uploadImage(ImageSource.camera);
                  },
                  color: Colors.blue,
                ),
                _buildAttachmentOption(
                  icon: Icons.photo_library,
                  label: 'Gallery'.tr,
                  onTap: () {
                    Navigator.pop(context);
                    uploadImage(ImageSource.gallery);
                  },
                  color: Colors.purple,
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
  
  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),
          SizedBox(height: 8),
          Text(
            label.tr,
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void scrollToBottom() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void markMessagesAsRead(List<DocumentSnapshot> docs) {
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final readBy = List<String>.from(data['readBy'] ?? []);
      if (!readBy.contains(widget.currentUserId)) {
        doc.reference.update({
          'readBy': FieldValue.arrayUnion([widget.currentUserId])
        });
      }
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
      return DateFormat('E, h:mm a').format(dateTime.toLocal()); // Day of week + time
    }
    // More than a week
    else {
      return DateFormat('MMM d, h:mm a').format(dateTime.toLocal()); // Month + day + time
    }
  }

  @override
  Widget build(BuildContext context) {

    final primaryColor = Theme.of(context).primaryColor;

    if (conversationId == null) {
      return buildChatUI(messages: [], primaryColor: primaryColor);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .orderBy('timestamp')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: buildAppBar(),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        final docs = snapshot.data?.docs ?? [];
        if (docs.isNotEmpty) {
          markMessagesAsRead(docs);
          // Scroll to bottom when new messages arrive
          WidgetsBinding.instance.addPostFrameCallback((_) => scrollToBottom());
        }

        return buildChatUI(messages: docs, primaryColor:primaryColor);
      },
    );
  }

  PreferredSizeWidget buildAppBar() {
    return AppBar(
      elevation: 1,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      title: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey[200],
            backgroundImage: widget.image != null && widget.image!.isNotEmpty
                ? CachedNetworkImageProvider(widget.image!)
                : null,
            child: widget.image == null || widget.image!.isEmpty
                ? Text(widget.name[0].toUpperCase(), 
                    style: TextStyle(color: Colors.blueGrey[800], fontWeight: FontWeight.bold))
                : null,
          ),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.name.tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              // StreamBuilder<DocumentSnapshot>(
              //   stream: FirebaseFirestore.instance
              //       .collection('users')
              //       .doc(widget.otherUserId)
              //       .snapshots(),
              //   builder: (context, snapshot) {
              //     final isOnline = snapshot.data?.get('isOnline') ?? false;
              //     return Text(
              //       isOnline ? 'Online' : 'Offline',
              //       style: TextStyle(
              //         fontSize: 12,
              //         color: isOnline ? Colors.green : Colors.grey,
              //       ),
              //     );
              //   },
              // ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.video_call),
          onPressed: () async {
          await Permission.microphone.request();
          await Permission.camera.request();

          
          if (await Permission.camera.isGranted &&
          await Permission.microphone.isGranted
              ) {
                print("Call Triggered");
                await OurFirebase.createCall(widget.otherUserId,"Patient");
              }


          },
        ),
        // IconButton(
        //   icon: Icon(Icons.more_vert),
        //   onPressed: () {
        //     // Implement more options menu
        //   },
        // ),
      ],
    );
  }

  Widget buildChatUI({required List<DocumentSnapshot> messages, required Color primaryColor}) {
    return Scaffold(
      appBar: buildAppBar(),
      body: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          image: DecorationImage(
            image: AssetImage('assets/chat_background.png'),
            opacity: 0.2,
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: messages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No messages yet\nStart a conversation with ${widget.name}'.tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final data = messages[index].data() as Map<String, dynamic>;
                        final isMine = data['senderId'] == widget.currentUserId;
                        final timeStamp = data['timestamp'] as String;
                        final formattedTime = formatTimestamp(timeStamp);
                        
                        // Group messages by sender
                        final isFirstInGroup = index == 0 || 
                            messages[index - 1].get('senderId') != data['senderId'];
                        final isLastInGroup = index == messages.length - 1 || 
                            messages[index + 1].get('senderId') != data['senderId'];

                        return Column(
                          crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                          children: [
                            if (isFirstInGroup && !isMine)
                              Padding(
                                padding: const EdgeInsets.only(left: 12, bottom: 4, top: 12),
                                child: Text(
                                  widget.name.tr, 
                                  style: TextStyle(
                                    fontSize: 12, 
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[700],
                                  )
                                ),
                              ),


                                                          if (isFirstInGroup && isMine)
                              Padding(
                                padding: const EdgeInsets.only(left: 12, bottom: 4, top: 12),
                                child: Text(
                                  Get.find<MainController>().name.text.tr, 
                                  style: TextStyle(
                                    fontSize: 12, 
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[700],
                                  )
                                ),
                              ),
                            Row(
                              mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (!isMine && isFirstInGroup)
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: Colors.grey[200],
                                    backgroundImage: widget.image != null && widget.image!.isNotEmpty
                                        ? CachedNetworkImageProvider(widget.image!)
                                        : null,
                                    child: widget.image == null || widget.image!.isEmpty
                                        ? Text(widget.name[0].toUpperCase().tr, style: TextStyle(fontSize: 12))
                                        : null,
                                  ),
                                if (!isMine && !isFirstInGroup) 
                                  SizedBox(width: 28),
                                  
                                Container(
                                  constraints: BoxConstraints(
                                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                                  ),
                                  margin: EdgeInsets.only(
                                    left: !isMine ? 8 : 0,
                                    right: isMine ? 0 : 8,
                                    top: 2,
                                    bottom: 2,
                                  ),
                                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isMine ? primaryColor : Colors.white,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(isFirstInGroup && !isMine ? 4 : 16),
                                      topRight: Radius.circular(isFirstInGroup && isMine ? 4 : 16),
                                      bottomLeft: Radius.circular(isLastInGroup && !isMine ? 16 : 4),
                                      bottomRight: Radius.circular(isLastInGroup && isMine ? 16 : 4),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 3,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (data['type'] == 'image')
                                        GestureDetector(
                                          onTap: () {
                                            // View image in full screen
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => Scaffold(
                                                  backgroundColor: Colors.black,
                                                  appBar: AppBar(
                                                    backgroundColor: Colors.black,
                                                    iconTheme: IconThemeData(color: Colors.white),
                                                  ),
                                                  body: Center(
                                                    child: InteractiveViewer(
                                                      panEnabled: true,
                                                      minScale: 0.5,
                                                      maxScale: 4,
                                                      child: CachedNetworkImage(
                                                        imageUrl: data['fileUrl'],
                                                        placeholder: (context, url) => Center(
                                                          child: CircularProgressIndicator(),
                                                        ),
                                                        errorWidget: (context, url, error) => Icon(Icons.error),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Container(
                                              constraints: BoxConstraints(
                                                maxWidth: MediaQuery.of(context).size.width * 0.6,
                                                maxHeight: 200,
                                              ),
                                              child: CachedNetworkImage(
                                                imageUrl: data['fileUrl'],
                                                placeholder: (context, url) => Container(
                                                  height: 150,
                                                  width: 150,
                                                  child: Center(
                                                    child: CircularProgressIndicator(),
                                                  ),
                                                ),
                                                errorWidget: (context, url, error) => Container(
                                                  height: 150,
                                                  width: 150,
                                                  color: Colors.grey[300],
                                                  child: Icon(Icons.error, color: Colors.red),
                                                ),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (data['text'] != null && data['text'] != '')
                                        Container(
                                          margin: data['type'] == 'image' ? EdgeInsets.only(top: 8) : EdgeInsets.zero,
                                          child: Text(
                                            data['text'],
                                            style: TextStyle(
                                              color: isMine ? Colors.white : Colors.black87,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                      SizedBox(height: 2),
                                      Text(
                                        formattedTime,
                                        style: TextStyle(
                                          color: isMine ? Colors.white70 : Colors.grey[600],
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              
                              ],
                            ),
                            if (isLastInGroup) SizedBox(height: 8),
                          ],
                        );
                      },
                    ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 3,
                    offset: Offset(0, -1),
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: SafeArea(
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.attach_file),
                      color: Colors.grey[700],
                      onPressed: showAttachmentOptions,
                    ),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: TextField(
                          controller: messageController,
                          onChanged: (text) {
                            // setState(() {
                            //   _isComposing = text.trim().isNotEmpty;
                            // });
                          },
                          decoration: InputDecoration(
                            hintText: 'Message'.tr,
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                          maxLines: null,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                      ),
                    ),

                    IconButton(onPressed: () async {
                      await sendMessage();
                    }, icon: Icon(Icons.send))
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}