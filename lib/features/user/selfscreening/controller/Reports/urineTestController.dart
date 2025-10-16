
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
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'dart:convert';

import 'package:savemom/controllers/self_screening_controller.dart';
import 'package:savemom/services/firebase.dart';

class Urinetestcontroller extends GetxController {

  Selfscreeningcontroller cont = Get.find<Selfscreeningcontroller>();


    @override
    void onInit(){
      super.onInit();
      if(cont.urineTestId!=null){
        print(cont.urineTestId);
      }
    }

    RxBool loading = false.obs;

    startLoading(){
      loading = true.obs;
      update();
    }

     stopLoading(){
      loading = false.obs;
      update();
    }





int hemoGlobinValue = 12;

TextEditingController desc = TextEditingController();
String? alphaminePresent = null;
String? sugarPresent = null;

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
          msg: "Report Updated Successfully".tr, backgroundColor: PrimaryColor);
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

  bool validReport = true;


    Future<void> submit () async {

            if(!validReport) {
        showToast("Invalid Report".tr, false);
      }

        // if(image==null){
        //   showToast("Please Upload Image", false);
        //   return;
        // }

           if(created.value == true){
      return;
    }

        if(alphaminePresent==null){
          showToast("Please Select Alphamine Present".tr, false);
          return;
        }

                        if(sugarPresent==null){
          showToast("Please Select Sugar Present".tr, false);
          return;
        }

        //         if(image==null){
        //   showToast("Please Upload Image", false);
        //   return;
        // }

        if(desc.text==""){
          showToast("Please Update Description".tr, false);
          return;
        }

      startLoading();
    Map<String,dynamic> reportData = {
      "alphaminePresent":alphaminePresent,
      "sugarPresent":sugarPresent
    };

   var random = Random();
  int randomInt = random.nextInt(1000000);

    String?  url ;

    if(image!=null){
   url = await OurFirebase.uploadImageToFirebase("User/${Userapi.getUserID()}/reports/$randomInt-${DateTime.now().toIso8601String()}.jpg", image!);
    }
    
    
      Map<String,dynamic> data = {
      "userID":Get.find<GlobalUserController>().id,
      "report_type":"Urine",
      "details":reportData,
      "imageUrl":url,
      "description":desc.text,
    };

    final req =  await ReportApi.addReport(data);

      if(req.success){
    showToast(req.detail.tr, true);
    // print(req.id);
    controller.urineTestId = req.id;


    final selfscreeningreq = await SelfScreeningApi.createSelfScreening({
      "userId" : Get.find<GlobalUserController>().id!,
      "urineTestId" : req.id,
      "params" : reportData,
      "appointmentID": controller.appointmentid,
      "id" : controller.screeningId
      });

    if(selfscreeningreq.success){


        controller.screeningId = selfscreeningreq.id;


    }


   }

    stopLoading();

    // showToast("Report Saved Successfully .", true);
    
    created.value = true;
    controller.update();
  }

    Future<void> askAI(File img) async {

      String prompt = """This is a health report. 
      only accept urine test reports. dont accept any other
      give me Alpamine present , Sugar present and the general summary in the schema 
      {alphaminePresent: "Yes" or "No",
      sugarPresent:"Yes" or "No",
      summary:string,
      validReport:bool
      }""";
      dynamic res = json.decode(await OurFirebase.askVertexAi(image!, prompt));

      print(res);
      desc.text = res["summary"]??"";
      // 
      alphaminePresent = res["alphaminePresent"]??null;
      sugarPresent = res["sugarPresent"]??null;

      validReport = res["validReport"];

      
      // 
      update();
  }
}