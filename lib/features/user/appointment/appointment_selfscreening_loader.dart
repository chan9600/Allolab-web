

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/self_screening_api.dart';
import 'package:savemom/controllers/self_screening_controller.dart';
import 'package:savemom/features/user/selfscreening/self_screening_details.dart';
import 'package:savemom/model/self_screen_model.dart';

class AppointmentSelfscreeningLoader extends StatelessWidget {
  final String id;
  AppointmentSelfscreeningLoader({super.key , required this.id});

  Selfscreeningcontroller controller = Get.find<Selfscreeningcontroller>();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        
        
        future: SelfScreeningApi.getAppointmentSelfScreeningData(id) , 
        
        builder:(context, snapshot) {

          if(snapshot.hasData){

            final data = snapshot.data!;

            if(data.success){
              
              print(data.item);
              if(data.item==null){

                controller.setSelfScreeningData(SelfScreeningModel(params: {}));

                return SelfScreeningDetails(data: 
                      SelfScreeningModel(params: {})
                      );
                
              }else{

                controller.setSelfScreeningData(SelfScreeningModel.fromJson(data.item));


               return SelfScreeningDetails(data: 
                      SelfScreeningModel.fromJson(data.item));



              }

            }else{

              return  Text("Network Error".tr);
            }

          }
          
      
          return Center(child: CircularProgressIndicator());
        },),
    );
  }
}