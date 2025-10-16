import 'dart:convert';


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/bottom_navigation.dart';
import 'package:savemom/components/responsive_layout/responsive_layout.dart';
import 'package:savemom/controllers/CallController.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/controllers/nav_controller.dart';
import 'package:savemom/features/baby/add_baby_drawer.dart';
import 'package:savemom/features/content/add_content_drawer.dart';
import 'package:savemom/features/home/home_common.dart';
import 'package:savemom/features/user/sync/sync_page.dart';
import 'package:savemom/features/users/controller/users_state.dart';


class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {

  int i=0;
    PageController pageController = PageController() ;

  

  NavController navController = Get.put(NavController());

  MainController mainc = Get.put(MainController());

  CallController callController = Get.put(CallController());

  UsersState usersState = Get.put(UsersState());

    @override
  void initState() {
    super.initState();

    callController.listenForCall();

  }



  @override
  Widget build(BuildContext context) {

        final primaryColor = Theme.of(context).primaryColor;
      


    return  ResponsiveLayout(
      mobileBody: Scaffold(
        // extendBody: true,
        // bottomNavigationBar:bottomNavigationBar(navController, context) ,
        bottomNavigationBar: CustomBottomNavigationBar(navController: navController),
        
            //       floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
            // floatingActionButton: FloatingActionButton(
            // backgroundColor: Colors.transparent,
            //   child: Container(
            //     height: 80,
            //     width: 80,
            //     decoration: BoxDecoration(
            //       shape: BoxShape.circle,
            //       gradient: LinearGradient(
            //       begin: Alignment.topLeft,
            //       end: Alignment.bottomRight,
            //       colors: <Color>[
            //       primaryColor.withValues(alpha: 0.9),
            //       primaryColor,
            //       ],
            //         ),
            //     )
            //     ,child: Icon(Icons.sync, color: Colors.white, size: 30,),),
            //   onPressed: () {
            //     Get.to(()=> 
            //     // AddContentListDrawer(), 
            //     SyncPage(),
                
            //     transition: Transition.rightToLeft);
            //   },
            // ),
      
      
      
      
        
      
        body: 
          GetBuilder<NavController>(
          builder: (controller) {
            try {
              //           pageController.animateToPage(
              // controller.selectedIndex.value, 
              // duration: Duration(seconds: 1),
              // curve: Curves.linearToEaseOut);
              pageController.jumpToPage(controller.selectedIndex.value);
              
            } catch (e) {
              
            }
      
      
            return PageView(
              controller: pageController,
              children: bodyRoutes,
              onPageChanged: (value) {
                print(value);
                navController.selectedIndex.value = value;
              },
            );
          }
        ),
      
      ),DesktopBody: HomeCommon(),
    );
  }
}