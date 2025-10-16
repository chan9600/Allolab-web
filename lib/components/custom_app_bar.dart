import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/route_manager.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/components/language_dialog.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/language/language_search_page.dart';
import 'package:savemom/features/notifications/notification_page.dart';
import 'package:savemom/features/settings/edit_profile.dart';

AppBar CustomAppBar (String title, BuildContext context,[bool isHome = false]) {

      return AppBar(


        // elevation: 3,
        title: Text(
          title.tr,
          style: TextStyle(

            color: isHome ? Theme.of(context).primaryColor : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [

                InkWell(
                  onTap: () => Get.to(()=>LanguageSearchPage()),
                  // languageSelectDialog(context),
                  child: Icon(Icons.translate)),
          
                    
                    IconButton(
                      icon: Icon(Icons.notifications_outlined),
                      onPressed: () {
                        Get.to(()=>NotificationPage());
                      },
                    ),




               GestureDetector(
                onTap: () => Get.to(()=> EditProfile()),
                 child: Container(
                  width: 25,
                             child: GetBuilder<MainController>
                    (builder:(controller) => renderUserImage(controller.image, 12) ),
                           ),
               ),

          SizedBox(width: 16,)
        ],
      );
}


// PreferredSize CustomAppBar (String title, BuildContext context) {

//       return PreferredSize(
//         preferredSize: Size.fromHeight(70.0),

//         child: Container(
//           padding: EdgeInsets.only(top: 24, bottom: 8),
//           child: Padding(
//             padding: const EdgeInsets.only(left: 20.0, right: 20.0),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Container(
//                 width: Get.width * .4,
//                 child: Text(
//                   title,
//                   style: TextStyle(
//                       fontWeight: FontWeight.bold, fontSize: 24),
//                 ),
//               ),
//               Row(
//                 children: [
//             IconButton(
//             icon: Icon(Icons.translate),
//             onPressed: () {
//               Get.to(()=> LanguageSearchPage());
//             // languageSelectDialog(context);
//             },
//           ),

//             IconButton(
//             icon: Icon(Icons.notifications_outlined),
//             onPressed: () {
//             Get.to(()=>NotificationPage());
//             },
//           ),
//           SizedBox(width: 8,),

//                GestureDetector(
//                 onTap: () => Get.to(()=> EditProfile()),
//                  child: Container(
//                   width: 25,
//                     child: GetBuilder<MainController>
//                     (builder:(controller) => 
//                     renderUserImage(controller.image,15)
//                      ),
//                            ),
//                ),

//                 ],
//               )
//               ]
//             )
//           )
//         )
//       );
      
// }