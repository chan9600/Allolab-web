
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'dart:io' as Io;
import 'dart:convert' as convert;
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/report_api.dart';
import 'package:savemom/api/requests/self_screening_api.dart';
import 'dart:convert';

import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/controllers/self_screening_controller.dart';
import 'package:savemom/services/firebase.dart';


class Glucosecontroller extends GetxController {

        RxBool loading = false.obs;

    startLoading(){
      loading = true.obs;
      update();
    }

     stopLoading(){
      loading = false.obs;
      update();
    }


double? glucoseValue ;

TextEditingController desc = TextEditingController();

   File? image;

  final picker = ImagePicker();

  var fileImage64;

  Future getImageFromCamera(context) async {
    final pickedFile =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 20);
    if (pickedFile != null) {
      final bytes = await Io.File(pickedFile.path).readAsBytes();
      fileImage64 = convert.base64Encode(bytes);
      image = File(pickedFile.path);
      Navigator.of(context).pop();
      Loadingbar.use("Analyzing Report".tr, () async {
        await askAI(image!);
      });
      Fluttertoast.showToast(
          msg: "Report Updated Successfully".tr, backgroundColor: getPrimaryColor(context));
    } else {
      print('No image selected.');
    }
    update();
  }

    Future<void> getImageFromGallery(context) async {
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 20,
    );
    if (pickedFile != null) {
      final bytes = await Io.File(pickedFile.path).readAsBytes();
      fileImage64 = convert.base64Encode(bytes);
      image = File(pickedFile.path);
      Navigator.of(context).pop();
            Loadingbar.use("Analyzing Report".tr, () async {
        await askAI(image!);
      });
      Fluttertoast.showToast(
          msg: "Report Updated Successfully".tr, backgroundColor: getPrimaryColor(context));
    } else {
      print('No image selected.');
    }
    update();
  }



  Selfscreeningcontroller controller = Get.put(Selfscreeningcontroller());
RxBool created = false.obs;
      Future<void> submit () async {

              if(!validReport) {
        showToast("Invalid Report".tr, false);
      }

                   if(created.value == true){
      return;
    }


        //          if(image==null){
        //   showToast("Please Upload Image", false);
        //   return;
        // }

        if(glucoseValue==null){
          showToast("Please Select Glucose Value".tr, false);
          return;
        }

        // if(desc.text==""){
        //   showToast("Please Update Description", false);
        //   return;
        // }



        startLoading();
    Map<String,dynamic> reportData = {
      "glucose":glucoseValue,

    };
   var random = Random();
  int randomInt = random.nextInt(1000000);

String?  url ;

    if(image!=null){
   url = await OurFirebase.uploadImageToFirebase("User/${Userapi.getUserID()}/reports/$randomInt-${DateTime.now().toIso8601String()}.jpg", image!);
    }

    
    Map<String,dynamic> data = {
      "userID":Get.find<GlobalUserController>().id,
      "report_type":"Glucose",
      "details":reportData,
      "imageUrl":url,
      "description":desc.text,
    };


    final req =  await ReportApi.addReport(data);

   if(req.success){
    showToast(req.detail.tr, true);
    created.value = true;
    print(req.id);

    final selfscreeningreq = await SelfScreeningApi.createSelfScreening({
      "userId" : Get.find<GlobalUserController>().id!,
      "glucoseId" : req.id,
      "params" : reportData,
      "appointmentID": controller.appointmentid,
      "id" : controller.screeningId
      });



    if(selfscreeningreq.success){

        controller.glucoseTestId = req.id;
        controller.screeningId = selfscreeningreq.id;
      
    }
   }

   
   created.value = true;
    controller.update();

    stopLoading();




  }


    bool validReport = true;

      Future<void> askAI(File img) async {

      String prompt = """This is a health report. 
      only accept glucose test report. dont accept any other
      give me bloodGlucose value and the general summary in the schema 
      {glucoseValue: double ,
      summary:string,
      validReport:bool
      }""";
      dynamic res = json.decode(await OurFirebase.askVertexAi(image!, prompt));

      print(res);
      desc.text = res["summary"]??"";
      // 
      glucoseValue= res["glucoseValue"]??70.0;

      validReport = res["validReport"];

      // 
      update();
  }
}