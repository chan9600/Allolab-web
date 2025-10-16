import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';

import 'package:savemom/api/api_base.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/anc_calendar.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/mother_immunization_list.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/mother_lab_test_checklist.dart';
import 'package:savemom/features/user/pregnancy_record/pregnancy_record_list.dart';
import 'package:skeletonizer/skeletonizer.dart';
class PregnancyDashboard extends StatefulWidget {
  final String user_id;
  const PregnancyDashboard({super.key, required this.user_id});

  @override
  State<PregnancyDashboard> createState() => _PregnancyDashboardState();
}

class _PregnancyDashboardState extends State<PregnancyDashboard> with SingleTickerProviderStateMixin {

    late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Pregnancy".tr),
      

      actions: [
        TextButton.icon(
          icon: Icon(Icons.history),
          onPressed: (){
            Get.to(()=> PregnancyRecordsListPage());

        }, label: Text("History".tr))
      ],

      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            PregnancySummaryCard(
              userId: widget.user_id,
            ),

                      Container(
            padding: const EdgeInsets.all(8.0),
            height: 70,
            child: TabBar(
              indicatorAnimation: TabIndicatorAnimation.elastic,
              tabs: [
              Container(
                height: 70,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.date_range),
                    SizedBox(width: 8),
                    Text("ANC".tr),
                  ],
                ),
              ),
            
              Container(
                height: 70,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.medical_information),
                    SizedBox(width: 8),
                    FittedBox(child: Text("Vaccine".tr)),
                  ],
                ),
              ),

                            Container(
                height: 70,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.copy),
                    SizedBox(width: 8),
                    Text("Lab Test".tr),
                  ],
                ),
              ),
            ],
            controller: tabController,),
          ),


                    Expanded(
            child: TabBarView(
              controller: tabController,
              children: [
                AncCalendar(userId: widget.user_id),
                MotherImmunizationList(user_id: widget.user_id),
                MotherLabTestChecklist(user_id: widget.user_id)

              ],
            ),
          ),
          
          ],
        ),
      ),

    );
  }
}



class PregnancySummaryCard extends StatefulWidget {
  final String userId;
  
  const PregnancySummaryCard({
    Key? key,
    required this.userId,
  }) : super(key: key);

  @override
  State<PregnancySummaryCard> createState() => _PregnancySummaryCardState();
}

class _PregnancySummaryCardState extends State<PregnancySummaryCard> {
  String gestationalAge = "27w 1d";
  String estimatedDueDate = "Oct 15, 2025";
  String trimester = "3";
  String risk = "Low";
  String babySize = "Papaya"; // You can add this to your API or calculate based on weeks
  
  bool isLoading = true;
  bool isError = false;

  void fetchData() async {
    final req = await newGetRequest("/pregnancy/user/info?user_id=${widget.userId}");

    if(req.success == false) {
      setState(() {
        isLoading = false;
        isError = true;
      });
      return;
    }

    PregnancyInfo pregnancyInfo = PregnancyInfo.fromJson(req.item);

    // Format gestational age as '16w 2d'
    int totalDays = DateTime.now().difference(pregnancyInfo.lmpDate).inDays;
    int weeks = totalDays ~/ 7;
    int days = totalDays % 7;
    gestationalAge = days > 0 ? "${weeks}w ${days}d" : "${weeks}w";

    estimatedDueDate = DateFormat("MMM d yyyy").format(pregnancyInfo.estimatedDueDate);
    trimester = pregnancyInfo.trimesters.toString();
    risk = pregnancyInfo.riskStatus;
    babySize = _getBabySizeFromWeeks(weeks);

    setState(() {
      isLoading = false;
    });
  }

  String _getBabySizeFromWeeks(int weeks) {

    if (weeks <= 4) return "Poppy Seed";
    if (weeks <= 5) return "Sesame Seed";
    if (weeks <= 6) return "Lentil";
    if (weeks <= 7) return "Blueberry";
    if (weeks <= 8) return "Kidney Bean";
    if (weeks <= 9) return "Grape";
    if (weeks <= 10) return "Kumquat";
    if (weeks <= 11) return "Fig";
    if (weeks <= 12) return "Lime";
    if (weeks <= 13) return "Shrimp";
    if (weeks <= 14) return "Lemon";
    if (weeks <= 15) return "Apple";
    if (weeks <= 16) return "Avocado";
    if (weeks <= 17) return "Turnip";
    if (weeks <= 18) return "Bell Pepper";
    if (weeks <= 19) return "Tomato";
    if (weeks <= 20) return "Banana";
    if (weeks <= 21) return "Carrot";
    if (weeks <= 22) return "Spaghetti Squash";
    if (weeks <= 23) return "Large Mango";
    if (weeks <= 24) return "Papaya";
    if (weeks <= 25) return "Rutabaga";
    if (weeks <= 26) return "Lettuce";
    if (weeks <= 27) return "Cauliflower";
    if (weeks <= 28) return "Eggplant";
    if (weeks <= 29) return "Butternut Squash";
    if (weeks <= 30) return "Cabbage";
    if (weeks <= 31) return "Coconut";
    if (weeks <= 32) return "Jicama";
    if (weeks <= 33) return "Pineapple";
    if (weeks <= 34) return "Cantaloupe";
    if (weeks <= 35) return "Honeydew Melon";
    if (weeks <= 36) return "Romaine Lettuce";
    if (weeks <= 37) return "Swiss Chard";
    if (weeks <= 38) return "Leek";
    if (weeks <= 39) return "Mini Watermelon";
    return "Watermelon";
  }

  String get trimesterText {
    switch (int.tryParse(trimester) ?? 1) {
      case 1:
        return '1st trimester';
      case 2:
        return '2nd trimester';
      case 3:
        return '3rd trimester';
      default:
        return '${trimester}nd trimester';
    }
  }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    if (isError) {
      return Container();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        gradient: getPrimaryGradient(context),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
           Text(
            'Pregnancy Summary'.tr,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          
          // Top row - Gestational Age and Due Date
          Row(
            children: [
              Expanded(
                child: isLoading
                    ? Skeletonizer(
                        enabled: true,
                        child: _buildInfoCard(
                          'Gestational Age',
                          'Loading...',
                        ),
                      )
                    : _buildInfoCard(
                        'Gestational Age',
                        gestationalAge,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: isLoading
                    ? Skeletonizer(
                        enabled: true,
                        child: _buildInfoCard(
                          'Due Date',
                          'Loading...',
                        ),
                      )
                    : _buildInfoCard(
                        'Due Date',
                        estimatedDueDate,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Middle row - Trimester and Risk Status
          Row(
            children: [
              Expanded(
                child: isLoading
                    ? Skeletonizer(
                        enabled: true,
                        child: _buildInfoCard(
                          'Trimester',
                          'Loading...',
                        ),
                      )
                    : _buildInfoCard(
                        'Trimester',
                        trimesterText,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: isLoading
                    ? Skeletonizer(
                        enabled: true,
                        child: _buildRiskStatusCard(),
                      )
                    : _buildRiskStatusCard(),
              ),
            ],
          ),
          // const SizedBox(height: 12),
          
          // // Bottom row - Baby Size
          // isLoading
          //     ? Skeletonizer(
          //         enabled: true,
          //         child: _buildBabySizeCard(),
          //       )
          //     : _buildBabySizeCard(),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.tr,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.tr,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskStatusCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Risk Status'.tr,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                isLoading ? 'Loading...'.tr : risk.tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              if (!isLoading) ...[
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBabySizeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Baby size'.tr,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isLoading ? 'Loading...'.tr : 'Size of a $babySize'.tr,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          // Decorative icon placeholder
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.child_care,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class PregnancyInfo {

  final DateTime estimatedDueDate;
  final int trimesters;
  final DateTime lmpDate;
  final String riskStatus;

  PregnancyInfo({

    required this.estimatedDueDate,
    required this.trimesters,
    required this.lmpDate,
    required this.riskStatus,
  });

  factory PregnancyInfo.fromJson(Map<String, dynamic> json) {
    print(json);
    return PregnancyInfo(
      estimatedDueDate: DateTime.parse(json['estimatedDueDate'] as String),
      trimesters: json['trimesters'] as int,
      lmpDate: DateTime.parse(json['lmp_date'] as String),
      riskStatus: json['riskStatus'] ?? "Low",
    );
  }
}

// Example usage:
class ExampleUsage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Pregnancy Tracker'.tr),
      ),
      body: const PregnancySummaryCard(
        userId: "your_user_id_here",
      ),
    );
  }
}