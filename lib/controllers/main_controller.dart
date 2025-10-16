

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/services/firebase.dart';
import 'package:savemom/services/notification_service.dart';

class MainController extends GetxController {



    final name = TextEditingController();
  final adline1 = TextEditingController();
  final adline2 = TextEditingController();
  String? image = null;
  final phone = TextEditingController();
  final email = TextEditingController();
  final city = TextEditingController();
  final pincode = TextEditingController();

  RxString user_name = "----".obs;

    Future<void> loadProfileData() async {
    final response = await Userapi.getMe();
    if (response.success && response.item != null) {
      final data = response.item as Map<String, dynamic>;
      name.text = data['name'] ?? '';
      adline1.text = data['adline1'] ?? '';
      adline2.text = data['adline2'] ?? '';
      image = data['image'];
      phone.text = data['phone'] ?? '';
      email.text = data['email'] ?? '';
      city.text = data['city'] ?? '';
      pincode.text = data['pincode'] ?? '';
      user_name.value = data['user_name'] ?? '';

    } else {

    }

    update();
  }




  Timer? timer;

  RxBool notification = false.obs;


      void checkNotificationPermission() async{
      final status = await Permission.notification.isGranted;
      notification = status.obs;
     update();

    }


        Future<bool> toggleNotificationPermission(bool val) async {

      // print("incoming : $val");
        if(val){
        await OurFirebase.deleteMessagingToken();
        notification = false.obs;
        localStorage.setItem("notification","0");
        update();
        return false;
        }else{
        localStorage.setItem("notification","1");
         final stat = await NotificationService.requestNotificationPermissions();
         if(!stat){
        localStorage.setItem("notification","0");

         }
         notification = stat.obs;
         update();
         return stat;

        }
    }

    @override
    void onInit(){
      super.onInit();

      loadProfileData();


            try {

                  NotificationService.requestNotificationPermissions().then((v){
    notification = v.obs;
    update();
  });
        
      } catch (e) {
        
      }

    }


}