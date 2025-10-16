import 'dart:convert';




import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/self_screening_api.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/model/self_screen_model.dart';

class Selfscreeningcontroller extends GetxController {

  String? appointmentid;

  String? screeningId;

  bool symptomsUploaded = false;
  bool vitalsUploaded = false;



  String? hemoglobinId;

  String? urineTestId;
  String? glucoseTestId;
  String? fetalmonitoringId;
  String? ultrasoundId;


  void reset() {

  bool symptomsUploaded = false;
  bool vitalsUploaded = false;

  screeningId = null;

  symptomsUploaded = false;
  vitalsUploaded = false;
  hemoglobinId = null;

  urineTestId = null;
  glucoseTestId = null;
  fetalmonitoringId = null;
  ultrasoundId = null;

  }




  void setSelfScreeningData(SelfScreeningModel item){


    print(item.params.containsKey("symptoms"));
    symptomsUploaded = (item.params.containsKey("symptoms"));
    vitalsUploaded = (item.params.containsKey("vitals"));

    screeningId = item.id;
    hemoglobinId = item.hemoglobinId;
    urineTestId = item.urineTestId;
    glucoseTestId = item.glucoseId;
    fetalmonitoringId = item.fetalTestId;
    ultrasoundId = item.ultrasoundId;

    if(item.params.containsKey("symptoms")){

            symptomsMap= {
          'Normal' : false,
          'Body pain' : false,
          'Burning Stomach' : false,
          'Cold cough' : false,
          'Dizziness' : false,
          'Headache' : false,
          'Vomiting' : false,
          'Other' : false
    };

      item.params["symptoms"].forEach((v){
        symptomsMap[v] = true;
      });

    }else{
      symptomsMap= {
          'Normal' : true,
          'Body pain' : false,
          'Burning Stomach' : false,
          'Cold cough' : false,
          'Dizziness' : false,
          'Headache' : false,
          'Vomiting' : false,
          'Other' : false
    };
    }

        if(item.params.containsKey("vitals")){

          vitalsData = item.params["vitals"];

          healthData = {...healthData, ...vitalsData};

    }else{
      vitalsData = {};
    }

      update();
    
  }


    List symptomsSelected = [];
      List symptomsSelectedItems = [];
    
        Map<String,dynamic> symptomsMap = {
          'Normal' : true,
          'Body pain' : false,
          'Burning Stomach' : false,
          'Cold cough' : false,
          'Dizziness' : false,
          'Headache' : false,
          'Vomiting' : false,
          'Other' : false
    };

    TextEditingController symptomDesc = TextEditingController();

 void symptomSelect(String symptom) async {

  if(symptom =="Normal"){
    symptomsMap = {
          'Normal' : true,
          'Body pain' : false,
          'Burning Stomach' : false,
          'Cold cough' : false,
          'Dizziness' : false,
          'Headache' : false,
          'Vomiting' : false,
          'Other' : false
    };
  }else{
        if (symptomsMap.containsKey(symptom)) {
      symptomsMap[symptom] = !symptomsMap[symptom]!; 
      symptomsMap["Normal"] = false; 

      // symptomsMap[symptom] = true; 
      // createChatTable();
    }
  }

      //  await  insertOrUpdateDaily(json.encode(symptomsMap),"symptoms");

      update(); 


  }

  RxBool iBloodGlucoseValue = true.obs;

   Map<String, dynamic> healthData = {
    'bloodPressureH': 120,
    'bloodPressureL': 60,
    'bloodSaturation': 99.0,
    'temperature': 30.0,
    'heartRate': 72,
    'bloodGlucose': 150.0,
    'bloodGlucoseUnit': 'mg/dL',
    'bmiHeight': 150,
    'bmiWeight': 50.0,
    'respiratoryRate': 18,
    'hrv': 98,
    'hB': 12.0,
    'temperatureMetric':'C',
  }.obs;


  Map<String, dynamic> vitalsData = {

  };

  void updateVitals(String key, dynamic value){

      vitalsData[key] = value;

    // insertOrUpdateDaily(json.encode(vitalsData), "vitals");

    if(healthData.containsKey(key)){
      healthData[key] = value;
      update();
    }
  }


  List<String> getSelectedSymptoms(){

       List<String> details = [];

    symptomsMap.forEach((k,v){
      if(v){
        details.add(k);
      }
    });

    return details;
  }

  void submitSymptoms () async {

    var details = [];

    symptomsMap.forEach((k,v){
      if(v){
        details.add(k);
      }
    });

        Map<String,dynamic> data = {
      "details":details,
      "description":symptomDesc.text,
    };

    String id = Get.find<GlobalUserController>().id!;


      final req = await SelfScreeningApi.createSelfScreening({
        "id" : screeningId,
        "userId": id,
        "appointmentID": appointmentid,
      "params":{
        "symptoms" : details,
        "symptomDesc" : symptomDesc.text
      },
    });


    if(req.success){

      screeningId = req.id;

      symptomsUploaded = true;

      update();

    }

    showToast(req.detail.tr, req.success);

    



  }


    Future<void> submitVitals () async {


      String id = Get.find<GlobalUserController>().id!;

    final req = await SelfScreeningApi.createSelfScreening({
        "userId" : id,
        "id" : screeningId,
        "appointmentID": appointmentid,
        "params":{
          "vitals" : vitalsData
        },
    });


    if(req.success){
      screeningId = req.id;

      vitalsUploaded = true;

      update();

    }

      showToast(req.detail.tr, req.success);


  }


}