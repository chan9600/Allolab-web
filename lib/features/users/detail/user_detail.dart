import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/controllers/globla_user_controller.dart';

import 'package:savemom/features/notifications/all_communication_medium.dart';
import 'package:savemom/features/user/Report/ReportListPage.dart';
import 'package:savemom/features/user/appointment/appointment_list.dart';
import 'package:savemom/features/user/baby_monitoring/baby_monitoring.dart';
import 'package:savemom/features/user/checkup/checkupList.dart';
import 'package:savemom/features/user/pregnancy_monitoring/pregnancy_monitoring.dart';
import 'package:savemom/features/user/selfscreening/list_self_screening.dart';
import 'package:savemom/features/user/user_lab_requests/user_lab_request.dart';
import 'package:savemom/features/users/update_user.dart';
import 'package:savemom/model/recent_user.dart';

class UserDetail extends StatefulWidget {
  final String id;
  final String name;
  final String phone;
  UserModel user;

  final String? image;
  UserDetail(
      {super.key,
      required this.id,
      required this.name,
      required this.image,
      required this.phone,
      required this.user}) {
    Get.lazyPut<GlobalUserController>(() => GlobalUserController());
    gp.setUser(id);
    gp.user = user;
  }
  GlobalUserController gp = Get.put(GlobalUserController());

  @override
  State<UserDetail> createState() => _UserDetailState();
}

class _UserDetailState extends State<UserDetail> {
  dynamic argumentData = Get.arguments;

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
        actions: [Container()],
        title: Text("User Details".tr),
      ),
      body: SingleChildScrollView(
          child: Column(
        children: [
          Container(
            color: PrimaryColor,
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Container(
                  width: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    splashColor: PrimaryColor,
                                    onTap: () async {
                                      Get.to(() => UpdateUser(
                                          userId: widget.id,
                                          user: widget.user));
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: Container(
                                        height:
                                            MediaQuery.of(context).size.height /
                                                3,
                                        width: 100,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            CircleAvatar(
                                                backgroundColor:
                                                    Colors.transparent,
                                                radius: 52,
                                                child: renderUserImage(
                                                    widget.user.image, 52)
                                                // user.image==null || user.image!.isEmpty
                                                //         ?
                                                //         getDefaultUserImage(null)

                                                //         : CachedNetworkImage(
                                                //             imageUrl: user.image??"" ,
                                                //             fit: BoxFit.contain,
                                                //             errorWidget: (context, url, error) => getDefaultUserImage(null),
                                                //             imageBuilder: (context, imageProvider) =>
                                                //             Container(
                                                //             decoration:
                                                //                   BoxDecoration(
                                                //                 borderRadius:
                                                //                     BorderRadius
                                                //                         .circular(
                                                //                             52),
                                                //                 image:
                                                //                     DecorationImage(
                                                //                   image:
                                                //                       imageProvider,
                                                //                   fit: BoxFit
                                                //                       .cover,
                                                //                 ),
                                                //               ),
                                                //             ),
                                                //             placeholder:
                                                //                 (context, url) =>
                                                //                     Container(),
                                                //           )

                                                ),
                                            SizedBox(
                                              height: 18,
                                            ),
                                            Text(
                                              "Patient Name".tr,
                                              style: TextStyle(fontSize: 16),
                                            ),
                                            Flexible(
                                              child: GetBuilder<
                                                      GlobalUserController>(
                                                  builder: (cont) {
                                                return Text(
                                                  widget.user.name,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.w500),
                                                );
                                              }),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    splashColor: PrimaryColor,
                                    // onTap: () =>
                                    // Get.to(()=>UpdateProfile(id: id,),transition: Transition.leftToRight),
                                    child: Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: Container(
                                        height:
                                            MediaQuery.of(context).size.height /
                                                3,
                                        width: 100,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            CircleAvatar(
                                              backgroundColor:
                                                  Colors.transparent,
                                              radius: 52,
                                              child: Image.asset(
                                                "assets/PatientId.png",
                                                width: 72,
                                                height: 100,
                                              ),
                                            ),
                                            SizedBox(
                                              height: 18,
                                            ),
                                            Text(
                                              "Phone".tr,
                                              style: TextStyle(fontSize: 16),
                                            ),
                                            Flexible(
                                              child: Text(
                                                widget.user.phone,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight:
                                                        FontWeight.w500),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  )),
            ),
          ),
          width < 600
              ? Column(
                  children: [
                    //                       Padding(
                    //     padding: EdgeInsets.only(left: 16, right: 16, top: 8),
                    //     child: Column(
                    //       children: [
                    //                           Card(
                    //           shape: RoundedRectangleBorder(
                    //               borderRadius: BorderRadius.circular(12)),
                    //           margin: EdgeInsets.only(bottom: 8),
                    //           child: InkWell(
                    //             borderRadius: BorderRadius.circular(12),
                    //             splashColor: PrimaryColor,
                    //             onTap: () {
                    //               Get.to(()=>
                    //               UpdateUser(userId:id, user:user)
                    //               );
                    //             },

                    //             child: Padding(
                    //                 padding: const EdgeInsets.all(20.0),
                    //                 child: Row(
                    //                   children: [
                    //                     Image.asset(
                    //                       width: 50,
                    //                       "assets/user.png"                                                                                                                                                                      ,
                    //                     ),
                    //                     SizedBox(
                    //                       width: 18,
                    //                     ),
                    //                     Column(
                    //                       crossAxisAlignment: CrossAxisAlignment.start,
                    //                       children: [
                    //                         Text(
                    //                           "Edit".tr,
                    //                           style: TextStyle(
                    //                               fontWeight: FontWeight.w500,
                    //                               fontSize: 22),
                    //                         ),
                    //                         SizedBox(
                    //                           height: 4,
                    //                         ),
                    //                         Text(
                    //                           "Edit User".tr,
                    //                           style: TextStyle(fontSize: 18),
                    //                         )
                    //                       ],
                    //                     )
                    //                   ],
                    //                 )),
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   )
                    // ,

                    buildTile("icons/pregnancy.png", "Pregnancy Monitoring",
                        "Manage and Monitor Pregnancy", () {
                      // Get.to(()=>WhatsappCompose(user: user,));
                      Get.to(() => PregnancyMonitoring(
                            userId: widget.user.id,
                          ));
                    }, context),

                    buildTile("General/baby.png", "Baby Monitoring",
                        "Manage and Monitor Baby", () {
                      // Get.to(()=>WhatsappCompose(user: user,));
                      Get.to(() => BabyMonitoring(userId: widget.user.id));
                    }, context),

                    //                         buildTile("icons/pregnancy.png",
                    // "Pregnancy",
                    // "Register Pregnancy",
                    // (){
                    //   // Get.to(()=>WhatsappCompose(user: user,));
                    //   Get.to(()=>PregnancyRecordsListPage());
                    // },
                    // context
                    // ),

                    buildTile("icons/lab_request.png", "Lab Test Requests",
                        "Requests from Doctor", () {
                      Get.to(() =>
                          // SelfScreening(initPage: 0)
                          UserLabRequest(
                            userId: widget.user.id,
                          ));
                    }, context),

                    buildTile("icons/tempcheck.png", "Self Screening",
                        "Screen yourself", () {
                      Get.to(() =>
                          // SelfScreening(initPage: 0)
                          SelfScreeningList(
                            userid: widget.id,
                          ));
                    }, context),

                    buildTile("icons/calendar.png", "Appointments",
                        "View your appointments", () {
                      Get.to(() => AppointmentList());
                    }, context),

                    buildTile("icons/checkup.png", "Checkup",
                        "View completed reports", () {
                      Get.to(() => CheckupList());
                    }, context),

                    buildTile(
                        "icons/report.png", "Reports", "View medical Reports",
                        () {
                      Get.to(() => ReportListPage());
                    }, context),

                    buildTile("notification.png", "Communication",
                        "Send Alert and Notification to User", () {
                      Get.to(() => AllCommunicationMediums(
                            user: widget.user,
                          ));
                    }, context),

                    //                     Padding(
                    //   padding: EdgeInsets.only(left: 16, right: 16, top: 8),
                    //   child: Column(
                    //     children: [
                    //                         Card(
                    //         shape: RoundedRectangleBorder(
                    //             borderRadius: BorderRadius.circular(12)),
                    //         margin: EdgeInsets.only(bottom: 8),
                    //         child: InkWell(
                    //           borderRadius: BorderRadius.circular(12),
                    //           splashColor: PrimaryColor,
                    //           onTap: () async {

                    //             final cid = await OurFirebase.getConversationId(
                    //               Userapi.getUserID()! , id);

                    //               if(cid==null){
                    //              Get.to(()=>
                    //                 ChatPage(conversationId: null, currentUserId: Userapi.getUserID() ?? "", otherUserId: id, name: name, image:image)
                    //                 );
                    //               }else{

                    //                 Get.to(()=>
                    //                ChatPage(conversationId: cid,
                    //                 currentUserId: Userapi.getUserID() ?? "",
                    //                 otherUserId: id, name: name, image:image)
                    //                 );

                    //               }

                    //           },

                    //           child: Padding(
                    //               padding: const EdgeInsets.all(20.0),
                    //               child: Row(
                    //                 children: [
                    //                   Image.asset(
                    //                     width: 50,
                    //                     "assets/chat.png"                                                                                                                                                                      ,
                    //                   ),
                    //                   SizedBox(
                    //                     width: 18,
                    //                   ),
                    //                   Column(
                    //                     crossAxisAlignment: CrossAxisAlignment.start,
                    //                     children: [
                    //                       Text(
                    //                         "Chat".tr,
                    //                         style: TextStyle(
                    //                             fontWeight: FontWeight.w500,
                    //                             fontSize: 22),
                    //                       ),
                    //                       SizedBox(
                    //                         height: 4,
                    //                       ),
                    //                       Text(
                    //                         "Chat with the user".tr,
                    //                         style: TextStyle(fontSize: 18),
                    //                       )
                    //                     ],
                    //                   )
                    //                 ],
                    //               )),
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),

                    //             buildTile("whatsapp.png",
                    // "Whatsapp",
                    // "Send to User",
                    // (){
                    //   Get.to(()=>WhatsappCompose(user: user,));
                    // },
                    // context
                    // ),

                    // buildTile("notification.png",
                    // "Push Notification",
                    // "Send to User",
                    // (){
                    //   Get.to(()=> PushNotificationCompose(user: user,));
                    // },
                    // context
                    // ),

                    //             buildTile("mail.png",
                    // "E-Mail",
                    // "Send to User",
                    // (){
                    //   Get.to(()=> EmailCompose(user: user,));

                    // },
                    // context
                    // ),
                  ],
                )
              : Builder(builder: (context) {
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                              child: buildTile(
                                  "icons/pregnancy.png",
                                  "Pregnancy Monitoring",
                                  "Manage and Monitor Pregnancy", () {
                            // Get.to(()=>WhatsappCompose(user: user,));
                            Get.to(() => PregnancyMonitoring(
                                  userId: widget.user.id,
                                ));
                          }, context)),
                          Expanded(
                              child: buildTile(
                                  "General/baby.png",
                                  "Baby Monitoring",
                                  "Manage and Monitor Baby", () {
                            // Get.to(()=>WhatsappCompose(user: user,));
                            // Get.to(() => BabyMonitoring(userId: user.id));
                            Scaffold.of(context).openEndDrawer();
                            setState(() {
                              selectPageView =
                                  BabyMonitoring(userId: widget.user.id);
                            });
                          }, context))
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                              child: buildTile(
                                  "icons/lab_request.png",
                                  "Lab Test Requests",
                                  "Requests from Doctor", () {
                            Get.to(() =>
                                // SelfScreening(initPage: 0)
                                UserLabRequest(
                                  userId: widget.user.id,
                                ));
                          }, context)),
                          Expanded(
                              child: buildTile("icons/tempcheck.png",
                                  "Self Screening", "Screen yourself", () {
                            Get.to(() =>
                                // SelfScreening(initPage: 0)
                                SelfScreeningList(
                                  userid: widget.id,
                                ));
                          }, context))
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                              child: buildTile("icons/calendar.png",
                                  "Appointments", "View your appointments", () {
                            Get.to(() => AppointmentList());
                          }, context)),
                          Expanded(
                              child: buildTile("icons/checkup.png", "Checkup",
                                  "View completed reports", () {
                            Scaffold.of(context).openEndDrawer();
                            setState(() {
                              selectPageView = CheckupList();
                            });

                            // Get.to(() => CheckupList());
                          }, context))
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                              child: buildTile("icons/report.png", "Reports",
                                  "View medical Reports", () {
                            Scaffold.of(context).openEndDrawer();
                            setState(() {
                              selectPageView = ReportListPage();
                            });
                            // Get.to(() => ReportListPage());
                          }, context)),
                          Expanded(
                              child: buildTile(
                                  "notification.png",
                                  "Communication",
                                  "Send Alert and Notification to User", () {
                            Scaffold.of(context).openEndDrawer();
                            setState(() {
                              selectPageView = AllCommunicationMediums(
                                user: widget.user,
                              );
                            });

                            // Get.to(() => AllCommunicationMediums(
                            //       user: widget.user,
                            //     ));
                          }, context))
                        ],
                      ),
                    ],
                  );
                })
        ],
      )),
    );
  }
}

buildTile(String icon, String title, String description, Function fn,
    BuildContext context) {
  return Padding(
    padding: EdgeInsets.only(left: 16, right: 16, top: 8),
    child: Column(
      children: [
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: EdgeInsets.only(bottom: 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            splashColor: getPrimaryColor(context),
            onTap: () {
              fn();
            },
            child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Image.asset(
                      width: 50,
                      "assets/$icon",
                    ),
                    SizedBox(
                      width: 18,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.tr,
                          style: TextStyle(
                              fontWeight: FontWeight.w500, fontSize: 20),
                        ),
                        SizedBox(
                          height: 4,
                        ),
                        Text(
                          description.tr,
                          style: TextStyle(fontSize: 14),
                        )
                      ],
                    )
                  ],
                )),
          ),
        ),
      ],
    ),
  );
}
