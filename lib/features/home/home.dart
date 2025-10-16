import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:savemom/components/custom_app_bar.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/home/allogate_home_top.dart';
import 'package:savemom/features/home/home_slider.dart';

import 'package:savemom/features/home/intro_card_left.dart';
import 'package:savemom/features/home/intro_card_right.dart';
import 'package:savemom/features/useractions/user_actions.dart';
import 'package:savemom/features/users/add_user.dart';
import 'package:savemom/features/users/controller/users_state.dart';
import 'package:savemom/features/users/recently_added_users.dart';


class Home extends StatefulWidget {
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final ConfigController controller = Get.put(ConfigController());

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color primaryColor = theme.primaryColor; 
      var width=MediaQuery.of(context).size.width;

    return Scaffold(

endDrawer: Drawer(shape: RoundedRectangleBorder(),child: UserActions(),),
      appBar: width<600?PreferredSize(preferredSize: 
          Size(double.infinity,AppBar().preferredSize.height)      
          ,child: Obx(()=> CustomAppBar(controller.homePageTitle.value, context, true))):null,
          
      body: Column(
        children: [

          // AllogateHomeTop(),
          
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            
                  
            
            
                  GetBuilder<MainController>(builder:(controller) => 
                  Text("Welcome".tr + " " +controller.name.text,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize:
                  
                   26,fontWeight: FontWeight.w600))
                  ),
            
                  // SizedBox(height: 20,),
            
            
                  Container(
                        // height: 200,
                        
                        child: Row(
                          children: [
                            Expanded(
                              child: IntroCardLeft(),),
                        
                            Expanded(child:IntroCardRight())
                          ],
                        ),
                      ),
            
                     SizedBox(height: 5,),
            
                  // HomeSlider(),
            
            
                  //    SizedBox(height: 20,),
            
            
                  
                  Text("Recently Added Users".tr, style: TextStyle(
                    color: primaryColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w500
                  ),),
                  
                  SizedBox(height: 20,),
            
                  
            
                  
                  
                  Expanded(
                    // flex: 5,
                    child: RecentlyAddedUsers())
                
                ],
              ),
            ),
          ),
        ],
      ),


      bottomNavigationBar: Builder(
        builder: (context) {
          return ElevatedButton(
            style: ElevatedButton.styleFrom(
                minimumSize: Size(MediaQuery.of(context).size.width, 92),
          
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)))),
            onPressed: width<600?() async {
             await  Get.to(()=>UserActions(),transition: Transition.rightToLeft);
              setState(() {
              });
            }:(){
              Scaffold.of(context).openEndDrawer();
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Upload Reports".tr,
                  style:const TextStyle(fontSize: 20,color: Colors.white),
                ),
                const Icon(
                  Icons.add_circle_outline,
                  size: 30,
                  color: Colors.white,
                )
              ],
            ),
          );
        }
      )
    );
  }
}


