import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/responsive_layout/responsive_layout.dart';
import 'package:savemom/features/lab_requests/lab_requests_page.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/mother_lab_test_checklist.dart';
import 'package:savemom/features/user/user_lab_requests/user_lab_request_list.dart';

class UserLabRequest extends StatefulWidget {
  final String userId;
  const UserLabRequest({super.key, required this.userId});

  @override
  State<UserLabRequest> createState() => _UserLabRequestState();
}

class _UserLabRequestState extends State<UserLabRequest> {
  int selectTab = 0;
  Widget? selectPageView;
  PageStorageBucket storageBucket = PageStorageBucket();

  PageStorageBucket storageBucket2 = PageStorageBucket();
  Widget? selectPageView2 = SizedBox();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    set();
  }
  void set() {
    setState(() {
      selectPageView = UserLabRequestList(userId: widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    
    final ThemeData theme = Theme.of(context);
    final Color primaryColor = theme.primaryColor;
    return ResponsiveLayout(
      mobileBody: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: Text("Lab & Pregnancy".tr),
            bottom: TabBar(
              tabs: [
                Tab(text: "Lab Requests".tr, icon: Icon(Icons.science)),
                Tab(
                    text: "Pregnancy Checklist".tr,
                    icon: Icon(Icons.assignment_turned_in)),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              // Lab Requests Tab
              UserLabRequestList(userId: widget.userId),

              // Pregnancy Checklist Tab
              MotherLabTestChecklist(
                user_id: widget.userId,
                showAppBar: false,
              ),
            ],
          ),
        ),
      ),
      DesktopBody: Scaffold(
        appBar: AppBar(
          title: Text("Pregnancy".tr),
          actions: [Container()],
        ),
        endDrawer: Drawer(
            shape: RoundedRectangleBorder(),
            child:
                PageStorage(bucket: storageBucket2, child: selectPageView2!)),
        body: Row(
          children: [
            Container(
              width: 250,
              // color: Colors.white,
              child: ListView(
                children: [
                  SizedBox(height: 20),
                  Card(
                    color: selectTab == 0 ? primaryColor : Colors.white,
                    shape: RoundedRectangleBorder(),
                    child: InkWell(
                        onTap: () {
                          if (selectTab != 0) {
                            selectTab = 0;
                            selectPageView =
                                UserLabRequestList(userId: widget.userId);
                          }
                          if (mounted) {
                            setState(() {});
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Text(
                            "Lab Requests".tr,
                            style: TextStyle(
                                fontSize: 17,
                                color: selectTab == 0 ? Colors.white : null),
                          ),
                        )),
                  ),
                  Card(
                    color: selectTab == 1 ? primaryColor : Colors.white,
                    shape: RoundedRectangleBorder(),
                    child: InkWell(
                        onTap: () {
                          if (selectTab != 1) {
                            setState(() {
                              selectTab = 1;
                              selectPageView = MotherLabTestChecklist(
                                user_id: widget.userId,
                                showAppBar: false,
                              );
                            });
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Text(
                            "Pregnancy Checklist".tr,
                            style: TextStyle(
                                fontSize: 17,
                                color: selectTab == 1 ? Colors.white : null),
                          ),
                        )),
                  ),
                ],
              ),
            ),
            Expanded(
                child: Container(
              child: PageStorage(bucket: storageBucket, child: selectPageView!),
            ))
          ],
        ),
      ),
    );
  }
}
