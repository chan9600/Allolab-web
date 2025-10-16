import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/features/user/pregnancy_record/create_pregnancy_list.dart';
import 'package:savemom/features/user/pregnancy_record/view_pregnancy.dart';
import 'package:savemom/model/pregnancy_record.dart';


class PregnancyRecordsListPage extends StatefulWidget {
  const PregnancyRecordsListPage({Key? key}) : super(key: key);

  @override
  State<PregnancyRecordsListPage> createState() => _PregnancyRecordsPageState();
}

class _PregnancyRecordsPageState extends State<PregnancyRecordsListPage> {
  late Future<APIResponse> _pregnancyRecordsFuture;

  @override
  void initState() {
    super.initState();
    _pregnancyRecordsFuture = PregnancyApi.getPregnancyRecords(Get.find<GlobalUserController>().id!);
  }


  void _refreshData() {
    setState(() {
      _pregnancyRecordsFuture = PregnancyApi.getPregnancyRecords(Get.find<GlobalUserController>().id!);
    });
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'active':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Icons.baby_changing_station;
      case 'active':
        return Icons.pregnant_woman;
      default:
        return Icons.info;
    }
  }

  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  int calculateWeeksPregnant(DateTime lmpDate, DateTime? endDate) {
    final referenceDate = endDate ?? DateTime.now();
    final difference = referenceDate.difference(lmpDate).inDays;
    return (difference / 7).floor();
  }

  Widget buildPregnancyCard(PregnancyRecord record, int index,double width) {
    final weeksPregnant = calculateWeeksPregnant(
      record.lmpDate, 
      record.deliveryDate
    );
    
    return Container(
      
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Card(
        
        // elevation: 8,
        shadowColor: getStatusColor(record.status).withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Builder(
          builder: (context) {
            return InkWell(
              onTap:width<600? () async {
                
               await Get.to(()=>PregnancyRecordViewPage(pregnancyRecord: record));
                _refreshData();
                }:(){
                  Scaffold.of(context).openEndDrawer();
                  setState(() {
                    selectPageView=PregnancyRecordViewPage(pregnancyRecord: record);
                  });
                   _refreshData();
            
                },
            
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
            
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: getStatusColor(record.status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                getStatusIcon(record.status),
                                color: getStatusColor(record.status),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Pregnancy #${index + 1}".tr,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                Row(
                                  spacing: 30,
                                 // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "$weeksPregnant weeks".tr,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                      Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: getStatusColor(record.status),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: getStatusColor(record.status).withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            record.status.toUpperCase().tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              letterSpacing: 0.5,
                            ),
                          ),
                        )
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Progress bar for ongoing pregnancies
                    if (record.status.toLowerCase() == 'ongoing') ...[
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: Colors.grey[200],
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: (weeksPregnant / 40).clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              gradient: LinearGradient(
                                colors: [
                                  getStatusColor(record.status),
                                  getStatusColor(record.status).withOpacity(0.7),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    
                    // Information grid
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          _buildInfoRow(
                            Icons.calendar_today,
                            "LMP Date",
                            formatDate(record.lmpDate),
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.event,
                            "Expected Date",
                            formatDate(record.edDate),
                          ),
                          const SizedBox(height: 12),
                          if (record.deliveryDate != null) ...[
                            _buildInfoRow(
                              Icons.child_care,
                              "Delivery Date",
                              formatDate(record.deliveryDate!),
                            ),
                            const SizedBox(height: 12),
                          ],
                          // _buildInfoRow(
                          //   Icons.access_time,
                          //   "Created On",
                          //   formatDate(record.createdAt),
                          // ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.black87, fontSize: 14),
              children: [
                TextSpan(
                  text: "$label: ",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.pink[50],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.pregnant_woman,
              size: 64,
              color: Colors.pink[300],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "No Pregnancy Records".tr,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Start your journey by adding your first pregnancy record".tr,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Get.to(() => CreatePregnancyRecordPage());
            },
            icon: const Icon(Icons.add),
            label:  Text("Add First Record".tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.red[50],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
          ),
          const SizedBox(height: 24),
           Text(
            "Something went wrong".tr,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.tr,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
            label: const Text("Try Again"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget selectPageView =SizedBox();

  @override
  Widget build(BuildContext context) {
    var width=MediaQuery.of(context).size.width;
    return Scaffold(
      endDrawer: Drawer(shape: RoundedRectangleBorder(),child: selectPageView,),
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Pregnancy Records"
        ),
        actions: [
          IconButton(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh, color: Colors.black),
          ),
        ],
      ),
      body: FutureBuilder<APIResponse>(
        future: _pregnancyRecordsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.pink[400]!),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Loading pregnancy records...",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }
          
          if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          }
          
          if (!snapshot.hasData || snapshot.data!.items.isEmpty) {
            return _buildEmptyState();
          }
          
          final records = PregnancyRecord.fromJsonList(snapshot.data!.items);
          
          return RefreshIndicator(
            onRefresh: () async {
              _refreshData();
            },
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 16, bottom: 100),
              itemCount: records.length,
              itemBuilder: (context, index) {
                return buildPregnancyCard(records[index], index,width);
              },
            ),
          );
        },
      ),
      floatingActionButton: Builder(
        builder: (context) {
          return FloatingActionButton.extended(
            onPressed:width<600 ?() async {
             await Get.to(() => CreatePregnancyRecordPage());
             _refreshData();
            }:(){
              Scaffold.of(context).openEndDrawer();
              setState(() {
                selectPageView=CreatePregnancyRecordPage();
              });
            },
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text("Add Record"),
            elevation: 8,
          );
        }
      ),
    );
  }
}