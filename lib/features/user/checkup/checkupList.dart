import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:http/http.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/appointment_api.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/skeleton/skeleton_card_list.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/features/user/checkup/CheckUpReport.dart';

class CheckupList extends StatefulWidget {
  const CheckupList({super.key});

  @override
  State<CheckupList> createState() => _CheckupListState();
}

class _CheckupListState extends State<CheckupList> {
  Widget selectPageView=SizedBox();
  @override
  Widget build(BuildContext context) {
    var width=MediaQuery.of(context).size.width;
    return Scaffold(
      endDrawer: Drawer(shape: RoundedRectangleBorder(),child: selectPageView,),
      // backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title:  Text(
          'My Checkups'.tr,
        )
      ),
      body: FutureBuilder<APIResponse>(
        future: AppointmentApi.getCompletedAppointments(
          Get.find<GlobalUserController>().user.id.toString(),
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return SkeletonCardList();
          }
          
          if (snapshot.hasError) {
            return _buildErrorState(context);
          }
          
          if (!snapshot.hasData) {
            return _buildEmptyState();
          }
          
          final List<CheckupData> checkups = CheckupData.fromJsonList(snapshot.data!.items);
          
          if (checkups.isEmpty) {
            return _buildEmptyState();
          }
          
          return _buildCheckupList(context, checkups, snapshot.data!.items,width);
        },
      ),
    );
  }

  Widget _buildLoadingState(context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading your checkups...'.tr,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong'.tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please try again later'.tr,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Trigger rebuild
                (context as Element).reassemble();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child:  Text(
                'Retry'.tr,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No checkups yet'.tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your completed checkups will appear here'.tr,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckupList(BuildContext context, List<CheckupData> checkups, data,double width) {
    return RefreshIndicator(
      onRefresh: () async {
        (context as Element).reassemble();
      },
      color: Theme.of(context).primaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: checkups.length,
        itemBuilder: (context, index) {
          return _buildCheckupCard(context, checkups[index], data[index],width);
        },
      ),
    );
  }

  Widget _buildCheckupCard(BuildContext context, CheckupData checkup, dynamic data,double width) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final timeFormat = DateFormat('hh:mm a');
    
    return GestureDetector(
      onTap:width<600? () {
        Get.to(() => CheckUpReport(data: data));
      }:(){
        Scaffold.of(context).openEndDrawer();
        setState(() {
          selectPageView=CheckUpReport(data: data);
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date and Status Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      dateFormat.format(checkup.checkupDate),
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child:  Text(
                      'Completed'.tr,
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Doctor Info Row
              Row(
                children: [
                  renderUserImage(
                    checkup.doctor.image, 24
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. ${checkup.doctor.name}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          timeFormat.format(checkup.checkupDate),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Colors.grey[400],
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Reason Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.grey[200]!,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reason for Visit'.tr,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Colors.grey[700],
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      checkup.reason.tr,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class CheckupData {
  final DateTime checkupDate;
  final DoctorData doctor;
  final String reason;

  CheckupData({
    required this.checkupDate,
    required this.doctor,
    required this.reason,
  });


  static List<CheckupData> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) {
      return CheckupData(
        checkupDate: DateTime.parse(json['checkup_date']),
        doctor: DoctorData.fromJson(json['doctor']),
        reason: json['reason'] ?? 'No reason provided',
      );
    }).toList();
  }


}

class DoctorData {
  final String name;
  final String? image;

  DoctorData({
    required this.name,
    required this.image,
  });

  static DoctorData fromJson(json) {
    return DoctorData(
      name: json['name'] ?? 'Unknown',
      image: json['image'],
    );
  }
}