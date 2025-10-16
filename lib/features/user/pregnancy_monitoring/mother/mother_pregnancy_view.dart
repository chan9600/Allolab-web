import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/components/responsive_layout/responsive_layout.dart';
import 'package:savemom/components/reusable/list_tile.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/anc_calendar.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/mother_immunization_list.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/mother_lab_test_checklist.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/pregnancy_dashboard/pregnancy_dashboard.dart';

class MotherPregnancyView extends StatefulWidget {
  final String userId;
  final PregnancyInfo? pregnancyInfo;
  MotherPregnancyView({super.key, required this.userId, this.pregnancyInfo});

  @override
  State<MotherPregnancyView> createState() => _MotherPregnancyViewState();
}

class _MotherPregnancyViewState extends State<MotherPregnancyView> {
  PageStorageBucket storageBucket2 = PageStorageBucket();
  Widget selectPageView2 = SizedBox();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: Drawer(
        shape: RoundedRectangleBorder(),
        child: PageStorage(bucket: storageBucket2, child: selectPageView2),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ParentView(),
              // SummaryCardModern(
              //   title: "Pregnancy Summary".tr,
              //   desc: widget.pregnancyInfo != null
              //       ? weeklysummary[calculateWeekDifference(widget.pregnancyInfo!.lmpDate)]
              //       : "",
              //   tip: "Weekly Tip".tr,
              // ),
              // PregnancyInfoHorizontalTile(pregnancyInfo: widget.pregnancyInfo),
              Text(
                "Pregnancy Monitoring".tr,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: getPrimaryColor(context),
                ),
              ),
              Column(
                spacing: 8,
                children: [
                  Builder(builder: (context) {
                    return buildStandardTile(
                        "icons/calendar.png",
                        "ANC Calendar",
                        "View ANC Calendar",
                        Get.width < 600
                            ? () {
                                Get.to(
                                    () => AncCalendar(userId: widget.userId));
                              }
                            : () {
                                setState(() {
                                  selectPageView2 =
                                      AncCalendar(userId: widget.userId);
                                });
                                Scaffold.of(context).openEndDrawer();
                              },
                        context);
                  }),
                  Builder(builder: (context) {
                    return buildStandardTile(
                        "icons/immunization.png",
                        "Mother Immunization List",
                        "View Mother's Immunization List",
                        Get.width < 600
                            ? () {
                                Get.to(() => MotherImmunizationList(
                                    user_id: widget.userId));
                              }
                            : () {
                                setState(() {
                                  selectPageView2 = MotherImmunizationList(
                                      user_id: widget.userId);
                                });
                                Scaffold.of(context).openEndDrawer();
                              },
                        context);
                  }),
                  Builder(builder: (context) {
                    return buildStandardTile(
                        "icons/bloodtest.png",
                        "Lab Test Checklist",
                        "View Mother's Lab Test Checklist",
                        Get.width < 600
                            ? () {
                                Get.to(() => MotherLabTestChecklist(
                                    user_id: widget.userId));
                              }
                            : () {
                                setState(() {
                                  selectPageView2 = MotherLabTestChecklist(
                                      user_id: widget.userId);
                                });
                                Scaffold.of(context).openEndDrawer();
                              },
                        context);
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
