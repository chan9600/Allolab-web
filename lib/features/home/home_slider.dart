import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/get_core.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';

import 'package:savemom/features/actions/chat_page.dart';
import 'package:savemom/features/analytics/contentAnalysis.dart';
import 'package:savemom/features/awareness/Awareness.dart';
import 'package:savemom/features/baby/baby.dart';
import 'package:savemom/features/live/all_live_stream.dart';
import 'package:savemom/features/map/map_search_page.dart';
import 'package:savemom/features/settings/login_history.dart';
import 'package:savemom/features/sos/sos.dart';
import 'package:savemom/features/users/add_user.dart';



class HomeSlider extends StatelessWidget {
   HomeSlider({super.key});

    final List<SliderItemData> ls = [

        //   SliderItemData( 
        //   imageasset: "assets/status.png",
        //  title: "Status".tr,
        //  onTap: () {
        //     Get.to(()=>StatusPage());
        //   }
        //   ),

                                        SliderItemData( 
          imageasset: "assets/live.png",
         title: "Map".tr,
         onTap: () {
            Get.to(() => MapSearchPage());
          }
          ),
           

          SliderItemData( 
          imageasset: "assets/icons/sos.png",
         title: "SOS".tr,
         onTap: () {
            Get.to(() => SOSMainPage());
          }
          ),


                                                  SliderItemData( 
          imageasset: "assets/user.png",
         title: "Add Mother".tr,
         onTap: () {
            Get.to(() => AddUser());
          }

          ),

         
        //             SliderItemData( 
        //   imageasset: "assets/user.png",
        //  title: "Baby".tr,
        //  onTap: () {
        //     Get.to(()=>BabyDetailsScreen());
        //   }
        //   ),


          SliderItemData( 
          imageasset: "assets/book.png",
         title: "Analytics".tr,
         onTap: () {
            Get.to(() => MediaAnalyticsPage());
          }
          ),


                                                  SliderItemData( 
          imageasset: "assets/live.png",
         title: "Live".tr,
         onTap: () {
            Get.to(() => BroadcasterLiveStreamsPage());
          }
          ),




  
    ];
  

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: 
        Row(
          children: ls.map((v)=> SliderCard(item: v)).toList()
        )
    );
  }
}

class SliderCard extends StatelessWidget {
  final SliderItemData item;
  const SliderCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return  Card(
      
      child: InkWell(
        onTap: item.onTap,
        child: Container(
          width: Get.width*0.28,
          child: AspectRatio(
            aspectRatio: 1/1,
            child: Padding(
              padding: const EdgeInsets.all(5.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 55,
                    child: Image.asset(
                      item.imageasset,
                    
                    
                    ),
                  ),

                  SizedBox(height: 8,),
              
                  Center(child: Text(item.title.tr))
                
                ],
        
              
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class SliderItemData {

  String title;
  String imageasset;
  Function () onTap;

  SliderItemData({
    required this.imageasset,
    required this.title,
    required this.onTap

  });

 


}