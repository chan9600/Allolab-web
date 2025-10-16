import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/features/channel/email_compose.dart';
import 'package:savemom/features/channel/push_notification_compose.dart';
import 'package:savemom/features/channel/whatsapp_compose.dart';
import 'package:savemom/features/chat/chat_page.dart';
import 'package:savemom/features/users/detail/user_detail.dart';
import 'package:savemom/features/users/recently_added_users.dart';
import 'package:savemom/model/recent_user.dart';
import 'package:savemom/services/firebase.dart';

class AllCommunicationMediums extends StatefulWidget {
  final UserModel user;
  const AllCommunicationMediums({super.key, required this.user});

  @override
  State<AllCommunicationMediums> createState() =>
      _AllCommunicationMediumsState();
}

class _AllCommunicationMediumsState extends State<AllCommunicationMediums> {
  Widget selectPageView = SizedBox();

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    final PrimaryColor = getPrimaryColor(context);

    return Scaffold(
        endDrawer: Drawer(
          shape: RoundedRectangleBorder(),
          child: selectPageView,
        ),
        appBar: AppBar(
          title: Text("Communication".tr),
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(left: 16, right: 16, top: 8),
              child: Column(
                children: [
                  Builder(builder: (context) {
                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      margin: EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        splashColor: PrimaryColor,
                        onTap: width < 600
                            ? () async {
                                final cid = await OurFirebase.getConversationId(
                                    Userapi.getUserID()!, widget.user.id);

                                if (cid == null) {
                                  Get.to(() => ChatPage(
                                      conversationId: null,
                                      currentUserId: Userapi.getUserID() ?? "",
                                      otherUserId: widget.user.id,
                                      name: widget.user.name,
                                      image: widget.user.image));
                                } else {
                                  Get.to(() => ChatPage(
                                      conversationId: cid,
                                      currentUserId: Userapi.getUserID() ?? "",
                                      otherUserId: widget.user.id,
                                      name: widget.user.name,
                                      image: widget.user.image));
                                }
                              }
                            : () async {
                                final cid = await OurFirebase.getConversationId(
                                    Userapi.getUserID()!, widget.user.id);

                                if (cid == null) {
                                  Scaffold.of(context).openEndDrawer();
                                  setState(() {
                                    selectPageView = ChatPage(
                                        conversationId: null,
                                        currentUserId:
                                            Userapi.getUserID() ?? "",
                                        otherUserId: widget.user.id,
                                        name: widget.user.name,
                                        image: widget.user.image);
                                  });
                                } else {
                                  Scaffold.of(context).openEndDrawer();
                                  setState(() {
                                    selectPageView = ChatPage(
                                        conversationId: cid,
                                        currentUserId:
                                            Userapi.getUserID() ?? "",
                                        otherUserId: widget.user.id,
                                        name: widget.user.name,
                                        image: widget.user.image);
                                  });
                                }
                              },
                        child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Row(
                              children: [
                                Image.asset(
                                  width: 50,
                                  "assets/chat.png",
                                ),
                                SizedBox(
                                  width: 18,
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Chat".tr,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 22),
                                    ),
                                    SizedBox(
                                      height: 4,
                                    ),
                                    Text(
                                      "Chat with the user".tr,
                                      style: TextStyle(fontSize: 18),
                                    )
                                  ],
                                )
                              ],
                            )),
                      ),
                    );
                  }),
                ],
              ),
            ),
            Builder(builder: (context) {
              return buildTile(
                  "whatsapp.png",
                  "Whatsapp",
                  "Send to User".tr,
                  width < 600
                      ? () {
                          Get.to(() => WhatsappCompose(
                                user: widget.user,
                              ));
                        }
                      : () {
                          Scaffold.of(context).openEndDrawer();
                          setState(() {
                            selectPageView = WhatsappCompose(
                              user: widget.user,
                            );
                          });
                        },
                  context);
            }),
            Builder(builder: (context) {
              return buildTile(
                  "notification.png",
                  "Push Notification".tr,
                  "Send to User".tr,
                  width < 600
                      ? () {
                          Get.to(() => PushNotificationCompose(
                                user: widget.user,
                              ));
                        }
                      : () {
                          Scaffold.of(context).openEndDrawer();
                          setState(() {
                            selectPageView = PushNotificationCompose(
                              user: widget.user,
                            );
                          });
                        },
                  context);
            }),
            Builder(builder: (context) {
              return buildTile(
                  "mail.png",
                  "E-Mail".tr,
                  "Send to User".tr,
                  width < 600
                      ? () {
                          Get.to(() => EmailCompose(
                                user: widget.user,
                              ));
                        }
                      : () {
                          Scaffold.of(context).openEndDrawer();
                          setState(() {
                            selectPageView = EmailCompose(
                              user: widget.user,
                            );
                          });
                        },
                  context);
            }),
          ],
        ));
  }
}
