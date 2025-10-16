


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/appointment_api.dart';
import 'package:savemom/api/requests/report_api.dart';
import 'package:savemom/features/user/checkup/CheckUpReport.dart';
import 'package:savemom/features/user/consultation/Consultation.dart';
import 'package:savemom/model/appointment/appointment_base.dart';

class Checkupreportloader extends StatelessWidget {

  AppointmentBase data;
  Checkupreportloader({super.key,  required this.data});

  @override
  Widget build(BuildContext context) {
    return 
    data.status=="scheduled" || data.status=="approved"?
     Consultation(data: data) :
    Scaffold(
      body: 
      data.status=="cancelled"?
    Center(child: Text("Appointment is Cancelled.".tr)) :
    // status!="Completed"?
    // Center(child: Text("Waiting for Doctor Input...")) :

    FutureBuilder(future:
    AppointmentApi.getCompleteReport(data.id.toString()),
    builder:(context, snapshot) {

      if(snapshot.hasData){
      final data = snapshot.data?.item;
      print("--------------------------------------------------------");
      print(data);



      return CheckUpReport(data: data);
      // return Scaffold();

      }
      return Center(child: CircularProgressIndicator());
      
      
          },));
  
  }
}