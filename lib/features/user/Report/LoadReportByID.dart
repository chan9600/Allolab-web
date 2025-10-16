


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/report_api.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/features/user/Report/view_report.dart';



class Loadreportbyid extends StatelessWidget {
  final String id;
  const Loadreportbyid({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: ReportApi.getReportData(id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Skeleton loader for report
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 100),
                 
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: 120,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),

                  const SizedBox(height: 8),

                  ...List.generate(4, (generator) => 
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      width: double.infinity,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                    )
                  )
                ],
              ),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: [39m${snapshot.error}'));
          } else if (snapshot.hasData) {
            APIResponse response = snapshot.data as APIResponse;
            if (response.success) {
              return ViewReport(reportDetails: response.item);
            } else {
              return Center(child: Text('Failed to load report data'.tr));
            }
          } else {
            return  Center(child: Text('No data found'.tr));
          }
        },
      ),
    );
  }
}