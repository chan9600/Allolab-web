import 'dart:math';

import 'package:animated_icon/animated_icon.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/controllers/nav_controller.dart';
import 'package:savemom/features/actions/chat_page.dart';
import 'package:savemom/features/awareness/Awareness.dart';
import 'package:savemom/features/awareness/StoryPlayer.dart';
import 'package:savemom/features/chat/conversations_page.dart';

import 'package:savemom/features/home/home.dart';
import 'package:savemom/features/lab_requests/lab_requests_page.dart';
import 'package:savemom/features/settings/settings_screen.dart';
import 'package:savemom/features/users/users_list.dart';
import 'package:savemom/features/users/users_list_paginated.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final NavController navController;
  const CustomBottomNavigationBar({super.key , required this.navController});

  @override
  Widget build(BuildContext context) {


    Color primaryColor = Theme.of(context).primaryColor;

    Color selectedColor = primaryColor;

    Color unselectedColor = Colors.grey;


    




  return Obx(
    () => BottomAppBar(
      
      // color: primaryColor,
      elevation: 2,
      shape: CircularNotchedRectangle(),
      notchMargin: 2,
      height: 70,
      child: Container(

        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            MaterialButton(
              minWidth: 40,
              onPressed: () {
                navController.selectedIndex.value = 0;
                navController.update();
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Icon(
                    Icons.home_outlined,
                    color: navController.selectedIndex.value == 0
                        ? selectedColor
                        : unselectedColor,
                  ),
                
                
                
                  Text(
                    "Home".tr,
                    style: TextStyle(
                      fontSize: 12,
                      color: navController.selectedIndex.value == 0
                          ? selectedColor
                          : unselectedColor,
                    ),
                  )
                ],
              ),
            ),
            MaterialButton(
              minWidth: 40,
              onPressed: () {
                navController.selectedIndex.value = 1;
                navController.update();
                
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Icon(
                    Icons.list,
                    color: navController.selectedIndex.value == 1
                        ? selectedColor
                        : unselectedColor,
                  ),
                  Text(
                    "Request".tr,
                    style: TextStyle(
                      fontSize: 12,
                      color: navController.selectedIndex.value == 1
                          ? selectedColor
                          : unselectedColor,
                    ),
                  )
                ],
              ),
            ),
            MaterialButton(
              minWidth: 40,
              onPressed: () {
                navController.selectedIndex.value = 2;
                navController.update();
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    color: navController.selectedIndex.value == 2
                        ? selectedColor
                        : unselectedColor,
                  ),
                  Text(
                    "Chat".tr,
                    style: TextStyle(
                      fontSize: 12,
                      color: navController.selectedIndex.value == 2
                          ? selectedColor
                          : unselectedColor,
                    ),
                  )
                ],
              ),
            ),
            MaterialButton(
              minWidth: 40,
              onPressed: () {
                navController.selectedIndex.value = 3;
                navController.update();
                
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Icon(
                    Icons.settings_outlined,
                    color: navController.selectedIndex.value == 3
                        ? selectedColor
                        : unselectedColor,
                  ),
                  Text(
                    "Settings".tr,
                    style: TextStyle(
                      fontSize: 12,
                      color: navController.selectedIndex.value == 3
                          ? selectedColor
                          : unselectedColor,
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );


  }
}

final List<Widget> bodyRoutes = <Widget>[
  Home(),
  // UsersList(),
  LabRequestsPage(),
  // UsersListPaginated(),
  ConversationsPage(id: Userapi.getUserID()),
  // Awareness(),
  // ChatPage(),
  SettingsScreen()

];

// Obx bottomNavigationBar(NavController navController, BuildContext context) {

// Color PrimaryColor = Theme.of(context).primaryColor;



//   return Obx(
//     () => Column(
//       mainAxisAlignment: MainAxisAlignment.end,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         BottomAppBar(
//           // color: navController.selectedIndex.value == 1 ? Colors.black : Colors.white,
//           // shape: CircularNotchedRectangle(),
//           notchMargin: 8,
//           child: Container(
//             height: 60,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: <Widget>[
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     MaterialButton(
//                       minWidth: 40,
//                       onPressed: () {
//                         navController.selectedIndex.value = 0;
//                         navController.update();
//                       },
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                         children: [
//                           Icon(
//                             Icons.home_outlined,
//                             color: navController.selectedIndex.value == 0
//                                 ? PrimaryColor
//                                 : Colors.grey,
//                           ),



//                           Text(
//                             "Home".tr,
//                             style: TextStyle(
//                               fontSize: 12,
//                               color: navController.selectedIndex.value == 0
//                                   ? PrimaryColor
//                                   : Colors.grey,
//                             ),
//                           )
//                         ],
//                       ),
//                     ),
//                     MaterialButton(
//                       minWidth: 40,
//                       onPressed: () {
//                         navController.selectedIndex.value = 1;
//                         navController.update();

//                       },
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                         children: [
//                           Icon(
//                             Icons.list,
//                             color: navController.selectedIndex.value == 1
//                                 ? PrimaryColor
//                                 : Colors.grey,
//                           ),
//                           Text(
//                             "Users List".tr,
//                             style: TextStyle(
//                               fontSize: 12,
//                               color: navController.selectedIndex.value == 1
//                                   ? PrimaryColor
//                                   : Colors.grey,
//                             ),
//                           )
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     MaterialButton(
//                       minWidth: 40,
//                       onPressed: () {
//                         navController.selectedIndex.value = 2;
//                         navController.update();
//                       },
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                         children: [
//                           Icon(
//                             Icons.chat_bubble_outline,
//                             color: navController.selectedIndex.value == 2
//                                 ? PrimaryColor
//                                 : Colors.grey,
//                           ),
//                           Text(
//                             "Chat".tr,
//                             style: TextStyle(
//                               fontSize: 12,
//                               color: navController.selectedIndex.value == 2
//                                   ? PrimaryColor
//                                   : Colors.grey,
//                             ),
//                           )
//                         ],
//                       ),
//                     ),
//                     MaterialButton(
//                       minWidth: 40,
//                       onPressed: () {
//                         navController.selectedIndex.value = 3;
//                         navController.update();

//                       },
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                         children: [
//                           Icon(
//                             Icons.settings_outlined,
//                             color: navController.selectedIndex.value == 3
//                                 ? PrimaryColor
//                                 : Colors.grey,
//                           ),
//                           Text(
//                             "Settings".tr,
//                             style: TextStyle(
//                               fontSize: 12,
//                               color: navController.selectedIndex.value == 3
//                                   ? PrimaryColor
//                                   : Colors.grey,
//                             ),
//                           )
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
        
      
//       ],
//     ),
//   );


// }

