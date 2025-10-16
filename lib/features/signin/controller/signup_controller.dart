


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/api/requests/OTPApi.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/main_screen.dart';
import 'package:savemom/features/signin/otp_verification.dart';
import 'package:savemom/features/signin/register/register.dart';

class Signupcontroller extends GetxController{

  bool online = false;

  String? profile_pic;

  TextEditingController phone = TextEditingController();
  String countryCode = "91";

      RxBool loading = false.obs;

    startLoading(){
      loading = true.obs;
      update();
    }

     stopLoading(){
      loading = false.obs;
      update();
    }

    TextEditingController otp = TextEditingController();

    dynamic oid;


    Future<void> sendOtp() async {

  var r = await Otpapi.sendOtp(phone.text, countryCode);
  otp.text = "";

  if(r.success){
    oid=r.id;
    Get.to(()=>Otpverification());
  }else{
    showToast(r.detail.tr,false);
  }


}


Future<void> verifyOtp() async {


var res = await Otpapi.verifyOTP(otp.text,oid);

  print(res.success);
  print(res.detail);


  if(res.id !=null){

    print(res.item);
    localStorage.setItem("id", res.id.toString());

    localStorage.setItem("jwt", res.item["jwt"].toString());
    localStorage.setItem("refresh", res.item["refresh"].toString());

    Get.offAll(()=> MainScreen());


    showToast("Login Successful".tr, true);


  }else{

    Get.off(()=> Registration());

    Get.snackbar("No User Found".tr, "Please create new account.".tr,
    snackPosition: SnackPosition.BOTTOM
    );


  }






return;
// if(otp.text=="999777"){
//   await checkUser();
//   return;
// }

// if(res){
//   await checkUser();
// }else{
//   Get.snackbar("Invalid OTP", "Please Enter Correct OTP",snackPosition: SnackPosition.BOTTOM);
// }
}

}