import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:savemom/api/requests/NotificationApi.dart';
import 'dart:convert';

import 'package:savemom/api/response.dart';
import 'package:savemom/utils/date_time.dart';




class NotificationPage extends StatefulWidget {
  @override
  _NotificationPageState createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  // Primary theme color

  final Color secondaryColor = Color(0xFFE8F8F5); // Light teal for background accents




  String _formatTimeOfDay(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  String _getDateHeader(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today, ${DateFormat('MMMM d').format(date)}';
    } else if (date.year == now.year && 
        date.month == now.month && 
        date.day == now.day - 1) {
      return 'Yesterday, ${DateFormat('MMMM d').format(date)}';
    } else {
      return DateFormat('MMMM d').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {

      final Color primaryColor = Theme.of(context).primaryColor; // Teal

      
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Notifications".tr),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // // Custom app bar
            // Container(
            //   padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            //   color: Colors.white,
            //   child: Row(
            //     children: [
            //       InkWell(
            //         onTap: () => Navigator.pop(context),
            //         child: Container(
            //           padding: EdgeInsets.all(8),
            //           decoration: BoxDecoration(
            //             color: Colors.grey[100],
            //             borderRadius: BorderRadius.circular(12),
            //           ),
            //           child: Icon(Icons.arrow_back_ios_new, size: 20),
            //         ),
            //       ),
            //       Expanded(
            //         child: Center(
            //           child: Text(
            //             'Notifications'.tr,
            //             style: TextStyle(
            //               fontSize: 18,
            //               fontWeight: FontWeight.bold,
            //             ),
            //           ),
            //         ),
            //       ),
            //       SizedBox(width: 40), // Balance for the back button
            //     ],
            //   ),
            // ),
            // Divider(height: 1, thickness: 1, color: Colors.grey[200]),
            
            // Notifications list
            Expanded(
              child: FutureBuilder<APIResponse>(
                future: Notificationapi.getNotifications(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                      ),
                    );
                  } else if (snapshot.hasError || snapshot.data?.success==false) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 60, color: Colors.red),
                          SizedBox(height: 16),
                          Text(
                            'Failed to load notifications'.tr,
                            style: TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {});
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            ),
                            child: Text('Retry'.tr),
                          ),
                        ],
                      ),
                    );
                  } else if (!snapshot.hasData || snapshot.data?.items!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_off_outlined, size: 60, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No notifications yet'.tr,
                            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                          ),
                        ],
                      ),
                    );
                  } else {
                    // Group notifications by date
                    Map<String, List<NotificationResponse>> groupedNotifications = {};

                    List<NotificationResponse> ls = [];

                    for (var item in snapshot.data?.items){

                      ls.add(NotificationResponse.fromJson(item));

                    }

                    
                    for (var notification in ls) {
                      String dateHeader = _getDateHeader(notification.createdAt);
                      if (!groupedNotifications.containsKey(dateHeader)) {
                        groupedNotifications[dateHeader] = [];
                      }
                      groupedNotifications[dateHeader]!.add(notification);
                    }
                    
                    return ListView.builder(
                      padding: EdgeInsets.only(top: 8),
                      itemCount: groupedNotifications.keys.length,
                      itemBuilder: (context, index) {
                        String dateHeader = groupedNotifications.keys.elementAt(index);
                        List<NotificationResponse> dayNotifications = groupedNotifications[dateHeader]!;
                        
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Text(
                                dateHeader.tr,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                            ...dayNotifications.map((notification) {
                              return Dismissible(
                                key: Key(notification.createdAt.toString() + notification.title),
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: EdgeInsets.only(right: 20),
                                  color: Colors.red,
                                  child: Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                direction: DismissDirection.endToStart,
                                onDismissed: (direction) async {
                                  
                                  final req = await Notificationapi.deleteNotification(notification.id);

                                  if(req.success){

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Notification deleted'.tr),
                                      backgroundColor: primaryColor,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      // action: SnackBarAction(
                                      //   label: 'UNDO'.tr,
                                      //   textColor: Colors.white,
                                      //   onPressed: () {
                                      //     // Implement undo functionality
                                      //     setState(() {});
                                      //   },
                                      // ),
                                    ),
                                  );

                                  }


                                },
                                child: Container(
                                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 10,
                                        offset: Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: ListTile(
                                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    leading: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: secondaryColor,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Icons.notifications_active,
                                          color: primaryColor,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      notification.title.tr,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: EdgeInsets.only(top: 4),
                                      child: Text(
                                        notification.message.tr,
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          _formatTimeOfDay(notification.createdAt),
                                          style: TextStyle(
                                            color: Colors.grey[500],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ],
                        );
                      },
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}



class NotificationResponse {
  final int id;
  final String title;
  final String message;
  final DateTime createdAt;

  NotificationResponse({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      id:json["id"],
      title: json['title'],
      message: json['message'],
      createdAt: formatDateTime(json['createdAt'])

    );
  }
}