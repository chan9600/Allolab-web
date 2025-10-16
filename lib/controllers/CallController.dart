

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/features/Call/CallScreen.dart';

class CallController extends GetxController {
  static CallController get instance => Get.find();
  
  final isCallActive = false.obs;
  
  void showCallScreen({
    required String callerName,
    required String type,
    required String channel,
    required String token,
    required String to,
  }) {

    if (!isCallActive.value) {
      isCallActive.value = true;
      

      
      Get.dialog(
        PopScope(
          onPopInvokedWithResult: (t,i) async => false,
          child: CallScreen(
            callerName: callerName,
            type: type,
            channel: channel,
            token: token,
            to: to,
          ),
        ),
        barrierDismissible: false,
        useSafeArea: true,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 200),
        navigatorKey: Get.key,
      );
    }
  }
  
  void endCall() {
    if (isCallActive.value) {
      isCallActive.value = false;
      FlutterRingtonePlayer().stop();
      Get.back();
    }
  }




    Stream<DatabaseEvent> listenForCall() {
    final String uid = localStorage.getItem("id").toString();

    print(uid);

    DatabaseReference ref = FirebaseDatabase.instance.ref("calls/$uid");

    // Listen to real-time changes in the calls/$uid node

    ref.onValue.listen((val){
      dynamic callData = (val.snapshot.value);

      bool isCall = callData?["call"] ?? false;


      if(isCall){

        showCallScreen(
          callerName: callData["callerName"],
            type: callData["type"],
            channel: callData["p1"],
            token: callData["token"],
            to : callData["p2"]
        );
      }else{
        endCall();
      }
    });

    return ref.onValue;


  }


}
