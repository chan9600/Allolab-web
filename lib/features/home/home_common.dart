import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/chat/conversations_page.dart';
import 'package:savemom/features/home/home.dart';
import 'package:savemom/features/lab_requests/lab_requests_page.dart';

import 'package:savemom/features/language/language_search_page.dart';
import 'package:savemom/features/settings/edit_profile.dart';
import 'package:savemom/features/settings/settings_screen.dart';

import 'package:savemom/features/users/users_list_paginated.dart';

import '../notifications/notification_page.dart';

class HomeCommon extends StatefulWidget {
  HomeCommon({super.key});

  @override
  State<HomeCommon> createState() => _HomeCommonState();
}

class _HomeCommonState extends State<HomeCommon> {
  int selectTab = 0;
  int selectAppBarTap = 0;
  PageStorageBucket storageBucket = PageStorageBucket();
  Widget selectPageView = Home();
  String title = "AlloDoc";
  PageStorageBucket storageBucket2 = PageStorageBucket();
  Widget selectPageView2 = SizedBox();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color primaryColor = theme.primaryColor;
    return Scaffold(
      endDrawer: Drawer(
          shape: RoundedRectangleBorder(),
          child: PageStorage(bucket: storageBucket2, child: selectPageView2!)),
      body: Row(
        children: [
          Container(
            width: 250,

            child: ListView(
              children: [
                SizedBox(
                  height: 12,
                ),
                Container(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: 10,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left:15),
                        child: SizedBox(
                          height: 30,
                          child: Image.asset(
                            'assets/logo.png',
                            scale: 3,
                          ),
                        ),
                      ),
                      Text(
                        "AlloLab".tr,
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                ),
                SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    if (selectTab != 0) {
                      selectTab = 0;
                      selectPageView = Home();
                      title = "AlloLab";
                    }
                    if (mounted) {
                      setState(() {});
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(15),
                    child: Text(
                      "Home".tr,
                      style: TextStyle(
                          color: selectTab == 0 ? primaryColor : null),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    if (selectTab != 1) {
                      selectTab = 1;
                      selectPageView = LabRequestsPage();
                      title = "Lab Request";
                    }
                    if (mounted) {
                      setState(() {});
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(15),
                    child: Text("Request".tr,
                        style: TextStyle(
                            color: selectTab == 1 ? primaryColor : null)),
                  ),
                ),
                InkWell(
                  onTap: () {
                    if (selectTab != 2) {
                      selectTab = 2;
                      selectPageView =
                          ConversationsPage(id: Userapi.getUserID());
                      title = "Chat";
                    }
                    if (mounted) {
                      setState(() {});
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(15),
                    child: Text("Chat".tr,
                        style: TextStyle(
                            color: selectTab == 2 ? primaryColor : null)),
                  ),
                ),
                InkWell(
                  onTap: () {
                    if (selectTab != 3) {
                      selectTab = 3;
                      selectPageView = SettingsScreen();
                      title = "Settings";
                    }
                    if (mounted) {
                      setState(() {});
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(15),
                    child: Text("Settings".tr,
                        style: TextStyle(
                            color: selectTab == 3 ? primaryColor : null)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
              child: Container(
            child: Column(
              children: [
                AppBar(
                  backgroundColor: getPrimaryColor(context),

                  // elevation: 3,
                  title: Text(
                    title.tr,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  actions: [
                    Builder(builder: (context) {
                      return InkWell(
                          onTap: () {
                            Scaffold.of(context).openEndDrawer();
                            setState(() {
                              selectPageView2 = LanguageSearchPage();
                            });
                          },
                          // languageSelectDialog(context),
                          child: Icon(
                            Icons.translate,
                            color: Colors.white,
                          ));
                    }),
                    Builder(builder: (context) {
                      return IconButton(
                        icon: Icon(
                          Icons.notifications_outlined,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          Scaffold.of(context).openEndDrawer();
                          setState(() {
                            selectPageView2 = NotificationPage();
                          });
                        },
                      );
                    }),
                    Builder(builder: (context) {
                      return GestureDetector(
                        onTap: () {
                          Scaffold.of(context).openEndDrawer();
                          setState(() {
                            selectPageView2 = EditProfile();
                          });
                        },
                        child: Container(
                          width: 25,
                          child: GetBuilder<MainController>(
                              builder: (controller) =>
                                  renderUserImage(controller.image, 12)),
                        ),
                      );
                    }),
                    SizedBox(
                      width: 16,
                    )
                  ],
                ),
                Expanded(
                    child: PageStorage(
                        bucket: storageBucket, child: selectPageView)),
              ],
            ),
          ))
        ],
      ),
    );
  }
}
