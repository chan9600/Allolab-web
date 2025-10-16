
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/report_api.dart';
import 'package:savemom/components/no_data_placeholder.dart';
import 'package:savemom/features/user/Report/view_report.dart';

class ScreeningReportLoader extends StatelessWidget {
  final String? id;
   bool appointment = false;

   ScreeningReportLoader({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
      FutureBuilder(future: 
      ReportApi.getReportData(id!), 
      builder:(context, snapshot) {
        
        if(snapshot.hasData){
      
          final data = snapshot.data!;

          print(data);
      
      
          if(data.success){
      
            return ViewReport(reportDetails: data.item);
      
          }else{
      
      
            NoDataPlaceholder(title: "Report Not Found !".tr);
      
          }
      
        }
      
      
        return const Center(child: CircularProgressIndicator(),);
      
      
      },),
    );
  }
}