import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/report_api.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/skeleton/skeleton_card_list.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/features/user/Report/add_report.dart';
import 'package:savemom/features/user/Report/view_report.dart';

class ReportListPage extends StatefulWidget {
  ReportListPage({super.key});

  @override
  State<ReportListPage> createState() => _ReportState();
}

class _ReportState extends State<ReportListPage> {
  Widget selectPageView = SizedBox();

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      endDrawer: Drawer(
        shape: RoundedRectangleBorder(),
        child: selectPageView,
      ),
      appBar: AppBar(title: Text("Report".tr)),
      body: Column(
        children: [
          Padding(
              padding: const EdgeInsets.only(
                  left: 20, right: 20, top: 20, bottom: 20),
              child: Builder(
                builder: (context) {
                  return OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.only(
                              left: 20, right: 40, top: 14, bottom: 14)),
                      onPressed: width < 600
                          ? () async {
                              await Get.to(
                                  () => AddReport(
                                      userId:
                                          Get.find<GlobalUserController>().user.id),
                                  transition: Transition.rightToLeft);
                  
                              setState(() {});
                            }
                          : () {
                              Scaffold.of(context).openEndDrawer();
                              setState(() {
                                selectPageView = AddReport(
                                    userId:
                                        Get.find<GlobalUserController>().user.id);
                              });
                            },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Icon(Icons.camera),
                          Text("SCAN AND ADD REPORT".tr)
                        ],
                      ));
                }
              )),
          Expanded(
            child: FutureBuilder<APIResponse>(
              future: ReportApi.getReports(Get.find<GlobalUserController>().id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return SkeletonCardList();
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'.tr));
                } else if (!snapshot.hasData || snapshot.data!.items.isEmpty) {
                  return Center(child: Text('No reports found'.tr));
                } else {
                  List<dynamic> reports = snapshot.data!.items;

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    itemCount: reports.length,
                    itemBuilder: (context, index) {
                      var report = reports[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Black700, width: 1),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: width < 600
                                ? () async {
                                    print(report);

                                    await Get.to(
                                      () => ViewReport(reportDetails: report),
                                      transition: Transition.rightToLeft,
                                    );

                                    setState(() {});
                                  }
                                : () {
                                    Scaffold.of(context).openEndDrawer();
                                    setState(() {
                                      selectPageView =
                                          ViewReport(reportDetails: report);
                                    });
                                  },
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: CachedNetworkImage(
                                      imageUrl: report['imageUrl'] ?? "",
                                      height: 80,
                                      width: 80,
                                      fit: BoxFit.cover,
                                      errorWidget:
                                          (context, error, stackTrace) =>
                                              Container(
                                        height: 80,
                                        width: 80,
                                        color: Colors.grey[300],
                                        child: Icon(Icons.error),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "${report['report_type']}".tr,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          report['description'] == ""
                                              ? "No description available".tr
                                              : "${report["description"]}".tr,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
