import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/api_base.dart';
import 'package:savemom/components/responsive_layout/responsive_layout.dart';
import 'package:savemom/components/skeleton/skeleton_pregnancy_list.dart';
import 'package:savemom/features/user/pregnancy_monitoring/baby/baby_pregnancy_view.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/mother_pregnancy_view.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/pregnancy_dashboard/pregnancy_dashboard.dart';
import 'package:savemom/features/user/pregnancy_monitoring/no_pregnancy_page.dart';
import 'package:savemom/features/user/pregnancy_record/pregnancy_record_list.dart';

class PregnancyMonitoring extends StatefulWidget {
  final String userId;
  const PregnancyMonitoring({super.key, required this.userId});

  @override
  State<PregnancyMonitoring> createState() => _PregnancyMonitoringState();
}

class _PregnancyMonitoringState extends State<PregnancyMonitoring> {
  PregnancyInfo? pregnancyInfo;
  bool isLoading = true;
  Widget? selectPageView;

  @override
  void initState() {
    super.initState();
    fetchPregnancyInfo();
  }

  Future<void> fetchPregnancyInfo() async {
    final req =
        await newGetRequest("/pregnancy/user/info?user_id=${widget.userId}");
    if (req.success == false) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    if (req.item == null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    setState(() {
      pregnancyInfo = PregnancyInfo.fromJson(req.item);
      isLoading = false;
      selectPageView = BabyPregnancyView(pregnancyInfo: pregnancyInfo);
    });
  }

  int selectTab = 0;
  PageStorageBucket storageBucket = PageStorageBucket();

  PageStorageBucket storageBucket2 = PageStorageBucket();
  Widget? selectPageView2 = SizedBox();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color primaryColor = theme.primaryColor;
    if (isLoading) {
      return Scaffold(
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (pregnancyInfo == null) {
      return NoPregnancyPage(
        onRefresh: fetchPregnancyInfo(),
      );
    }
    return ResponsiveLayout(
      mobileBody: DefaultTabController(
        length: 2,
        initialIndex: 0,
        child: Scaffold(
          appBar: AppBar(
            title: Text("Pregnancy".tr),
            actions: [
              TextButton.icon(
                  icon: Icon(Icons.history),
                  onPressed: () {
                    Get.to(() => PregnancyRecordsListPage());
                  },
                  label: Text("History".tr))
            ],
            bottom: PreferredSize(
              preferredSize:
                  Size.fromHeight(AppBar().preferredSize.height + 30),
              child: Container(
                padding: const EdgeInsets.all(8.0),
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 1.0,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TabBar(
                  dividerHeight: 0,
                  indicator: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.2),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  indicatorWeight: 2,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  labelStyle:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  unselectedLabelStyle:
                      TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                  tabs: [
                    Tab(
                        child: Container(
                      alignment: Alignment.center,
                      height: 30,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.child_care),
                          SizedBox(width: 8),
                          Text("Baby".tr),
                        ],
                      ),
                    )),
                    Tab(
                        child: Container(
                      alignment: Alignment.center,
                      height: 40,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.pregnant_woman),
                          SizedBox(width: 8),
                          Text("Mother".tr),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
          ),
          body: TabBarView(
            children: [
              BabyPregnancyView(pregnancyInfo: pregnancyInfo),
              MotherPregnancyView(
                userId: widget.userId,
                pregnancyInfo: pregnancyInfo,
              )
            ],
          ),
        ),
      ),
      DesktopBody: Scaffold(
        appBar: AppBar(
          title: Text("Pregnancy".tr),
          actions: [
            Builder(builder: (context) {
              return TextButton.icon(
                  icon: Icon(Icons.history),
                  onPressed: () {
                    Scaffold.of(context).openEndDrawer();

                    setState(() {
                      selectPageView2 = PregnancyRecordsListPage();
                    });
                  },
                  label: Text("History".tr));
            })
          ],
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
                                BabyPregnancyView(pregnancyInfo: pregnancyInfo);
                          }
                          if (mounted) {
                            setState(() {});
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Text(
                            "Baby".tr,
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
                              selectPageView = MotherPregnancyView(
                                userId: widget.userId,
                                pregnancyInfo: pregnancyInfo,
                              );
                            });
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Text(
                            "Mother".tr,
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
