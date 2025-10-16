import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/useractions/user_actions.dart';

class AllogateHomeTop extends StatelessWidget {
   AllogateHomeTop({super.key});

   MainController mainc = Get.put(MainController());

  @override
  Widget build(BuildContext context) {

    final primaryColor = Theme.of(context).primaryColor;
    return Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome".tr + " " + mainc.name.text,
                    style: TextStyle(fontSize: 26, 
                    color: Colors.white,
                    fontWeight: FontWeight.w600),
                  ),

                  SizedBox(height: 40,),

                  Row(
                    children: [
                      Expanded(child: Left()),
                      Expanded(child: Right()),
                    ],
                  ),

                  SizedBox(height: 24,),

                ],
              ),

            );
  }


  Widget Left () {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text("Agent Name".tr,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w400, color: Colors.white70),),
        SizedBox(height: 8,),

        GetBuilder<MainController>(builder:(controller) => 
        Text(controller.name.text.tr,
        style: TextStyle(fontSize: 18,fontWeight: FontWeight.w600, color: Colors.white))
        ),


      ],
    );
  }

    Widget Right () {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [


        Text("Agent ID".tr, style: TextStyle(fontSize: 14,fontWeight: FontWeight.w400, color: Colors.white70),),
        SizedBox(height: 8,),

        // GetBuilder<MainController>(builder:(controller) => 
        // Text(controller.name.text,
        // style: TextStyle(fontSize: 18,fontWeight: FontWeight.w600, color: Colors.white))
        // ),

        Text(Userapi.getUserID()?.split("-")[0] ?? "N/A",
        style: TextStyle(fontSize: 18,fontWeight: FontWeight.w600, color: Colors.white))


      ],
    );
  }



}

