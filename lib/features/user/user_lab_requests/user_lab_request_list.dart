import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/user/lab_routes.dart';
import 'package:savemom/features/user/Report/LoadReportByID.dart';
import 'package:savemom/features/user/Report/add_report.dart';
import 'package:savemom/model/lab_request_model.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';

class UserLabRequestList extends StatefulWidget {
  final String userId;
  const UserLabRequestList({super.key, required this.userId});

  @override
  State<UserLabRequestList> createState() => _UserLabRequestListState();
}

class _UserLabRequestListState extends State<UserLabRequestList> {
  late Future<List<LabRequestModel>> _futureRequests;

  Widget selectPageView = SizedBox();

  @override
  void initState() {
    super.initState();
    _futureRequests = _fetchUserLabRequests();
  }

  Future<List<LabRequestModel>> _fetchUserLabRequests() async {
    final response = await LabRoutes.getUserLabRequests(widget.userId);
    if (response.success && response.items != null) {
      return LabRequestModel.fromJsonList(response.items);
    } else {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: FutureBuilder<List<LabRequestModel>>(
        future: _futureRequests,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
                child: Text('Error :'.tr + snapshot.error.toString().tr));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No lab requests found.'.tr));
          }
          final requests = snapshot.data!;
          return Scaffold(
            endDrawer: Drawer(
              shape: RoundedRectangleBorder(),
              child: selectPageView,
            ),
            body: ListView.separated(
              itemCount: requests.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final data = requests[index];
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Builder(
                    builder: (context) {
                      return InkWell(
                        onTap: width < 600
                            ? () async {
                                if (data.reportID != null) {
                                  Get.to(() => Loadreportbyid(id: data.reportID!),
                                      transition: Transition.rightToLeftWithFade);
                                  return;
                                }
                                await Get.to(
                                    () => AddReport(
                                          labrequest: data,
                                          userId: widget.userId,
                                        ),
                                    transition: Transition.rightToLeftWithFade);
                                setState(() {
                                  _futureRequests = _fetchUserLabRequests();
                                });
                              }
                            : () {
                              Scaffold.of(context).openEndDrawer();
                                if (data.reportID != null) {
                                  setState(() {
                                    selectPageView =
                                        Loadreportbyid(id: data.reportID!);
                                  });
                                } else {
                                  setState(() {
                                    selectPageView = AddReport(
                                      labrequest: data,
                                      userId: widget.userId,
                                    );
                                  });
                                }
                              },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Status icon: completed or pending
                                  Icon(
                                    (data.status ?? '').toLowerCase() == 'completed'
                                        ? Icons.check_circle
                                        : Icons.hourglass_bottom,
                                    color: (data.status ?? '').toLowerCase() ==
                                            'completed'
                                        ? Colors.green
                                        : Colors.orange,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.label_important,
                                                color: Colors.grey, size: 18),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                "Report Need".tr,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.teal[800]),
                                              ),
                                            ),
                                            if ((data.status ?? '').toLowerCase() ==
                                                'completed') ...[
                                              const Icon(Icons.check_circle,
                                                  color: Colors.green, size: 20),
                                              const SizedBox(width: 6),
                                            ],
                                            const Icon(Icons.calendar_today,
                                                color: Colors.grey, size: 16),
                                            const SizedBox(width: 6),
                                            Text(
                                              data.createdAt != null
                                                  ? _formatDate(data.createdAt!)
                                                  : '',
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.grey[800]),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.science,
                                                color: Colors.teal, size: 18),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${data.name ?? "-"}'.tr,
                                              style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.teal[900]),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }
}
