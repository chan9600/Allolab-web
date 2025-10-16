import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:savemom/components/responsive_layout/responsive_layout.dart';
import 'package:savemom/controllers/self_screening_controller.dart';
import 'package:savemom/features/user/Vitals/Vitals.dart';
import 'package:savemom/features/user/selfscreening/Tests/FetalMonitoring.dart';
import 'package:savemom/features/user/selfscreening/Tests/Glucose.dart';
import 'package:savemom/features/user/selfscreening/Tests/Hemoglobin.dart';
import 'package:savemom/features/user/selfscreening/Tests/UltraSound.dart';
import 'package:savemom/features/user/selfscreening/Tests/Urine.dart';
import 'package:savemom/features/user/selfscreening/screening_report_loader.dart';
import 'package:savemom/features/user/selfscreening/symptoms_screen.dart';
import 'package:savemom/model/self_screen_model.dart';

class SelfScreeningDetails extends StatefulWidget {
  SelfScreeningModel data;
  SelfScreeningDetails({super.key, required this.data});

  @override
  State<SelfScreeningDetails> createState() => _SelfScreeningDetailsState();
}

class _SelfScreeningDetailsState extends State<SelfScreeningDetails> {
  Selfscreeningcontroller sc = Get.put(Selfscreeningcontroller());
  Widget selectPageView = SizedBox();

  initialPage() {
    setState(() {
      selectPageView = SymptomsScreen(context);
    });
  }

  @override
  void initState() {
    initialPage();
  }

  @override
  Widget build(BuildContext context) {
    sc.setSelfScreeningData(widget.data);

    return Scaffold(
      endDrawer: Drawer(
        shape: RoundedRectangleBorder(),
        child: selectPageView,
      ),
      appBar: AppBar(
        actions: [Container()],
        title: Text(
          "Self Screening".tr,
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Container(
              //   margin: const EdgeInsets.all(16),
              //   padding: const EdgeInsets.all(20),
              //   decoration: BoxDecoration(
              //     color: Theme.of(context).primaryColor.withOpacity(0.1),
              //     borderRadius: BorderRadius.circular(20),
              //     border: Border.all(
              //       color: Theme.of(context).primaryColor.withOpacity(0.2),
              //     ),

              //   ),

              //   child: Row(
              //     children: [
              //       Icon(
              //         Icons.medical_services_rounded,
              //         size: 40,
              //         color: Theme.of(context).primaryColor,
              //       ),
              //       const SizedBox(width: 16),
              //       Expanded(
              //         child: Column(
              //           crossAxisAlignment: CrossAxisAlignment.start,
              //           children: [
              //             Text(
              //               'Medical Screenings'.tr,
              //               style: TextStyle(
              //                 fontSize: 18,
              //                 fontWeight: FontWeight.bold,
              //                 color: Theme.of(context).primaryColor,
              //               ),
              //             ),
              //             const SizedBox(height: 4),
              //             Text(
              //               'Track your pregnancy health tests',
              //               style: TextStyle(
              //                 color: Colors.grey[600],
              //                 fontSize: 14,
              //               ),
              //             ),
              //           ],
              //         ),
              //       ),
              //     ],
              //   ),
              // ),

              ...buildScreeningTiles(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> buildScreeningTiles() {
    return [
      GetBuilder<Selfscreeningcontroller>(builder: (controller) {
        return Builder(builder: (context) {
          return buildScreeningTile(
            "Symptoms".tr,
            "assets/selfscreening/symptoms.png",
            Get.width < 600
                ? () async {
                    await Get.to(() => Scaffold(
                          appBar: AppBar(),
                          body: SymptomsScreen(context),
                        ));

                    if (controller.symptomsUploaded) {
                      widget.data.params = {
                        ...widget.data.params,
                        "symptoms": controller.getSelectedSymptoms()
                      };

                      controller.update();
                    }
                  }
                : () {
                    Scaffold.of(context).openEndDrawer();
                    setState(() {
                      selectPageView = Scaffold(
                          appBar: AppBar(), body: SymptomsScreen(context));
                    });
                    if (controller.symptomsUploaded) {
                      widget.data.params = {
                        ...widget.data.params,
                        "symptoms": controller.getSelectedSymptoms()
                      };

                      controller.update();
                    }
                  },
            controller.symptomsUploaded,
          );
        });
      }),
      GetBuilder<Selfscreeningcontroller>(builder: (controller) {
        return Builder(builder: (context) {
          return buildScreeningTile(
            "Vital Test".tr,
            "assets/selfscreening/vitals.png",
            Get.width < 600
                ? () async {
                    await Get.to(
                        () => Scaffold(appBar: AppBar(), body: VitalsScreen()));

                    if (controller.vitalsUploaded) {
                      widget.data.params = {
                        ...widget.data.params,
                        "vitals": controller.vitalsData
                      };

                      controller.update();
                    }
                  }
                : () {
                    Scaffold.of(context).openEndDrawer();
                    setState(() {
                      selectPageView =
                          Scaffold(appBar: AppBar(), body: VitalsScreen());
                    });

                    if (controller.vitalsUploaded) {
                      widget.data.params = {
                        ...widget.data.params,
                        "vitals": controller.vitalsData
                      };

                      controller.update();
                    }
                  },
            controller.vitalsUploaded,
          );
        });
      }),
      GetBuilder<Selfscreeningcontroller>(builder: (controller) {
        return Builder(builder: (context) {
          return buildScreeningTile(
            "Hemoglobin Test",
            "assets/selfscreening/hemoglobin.png",
            Get.width < 600
                ? () async {
                    controller.hemoglobinId != null
                        ? await Get.to(
                            () => ScreeningReportLoader(id: sc.hemoglobinId!))
                        : await Get.to(() =>
                            Scaffold(appBar: AppBar(), body: Hemoglobin()));

                    widget.data.hemoglobinId = controller.hemoglobinId;
                  }
                : () {
                    Scaffold.of(context).openEndDrawer();
                    setState(() {
                      selectPageView = Scaffold(
                        appBar: AppBar(),
                        body: controller.hemoglobinId != null
                            ? ScreeningReportLoader(id: sc.hemoglobinId!)
                            : Hemoglobin(),
                      );

                      widget.data.hemoglobinId = controller.hemoglobinId;
                    });
                  },
            sc.hemoglobinId != null,
          );
        });
      }),
      GetBuilder<Selfscreeningcontroller>(builder: (controller) {
        return Builder(builder: (context) {
          return buildScreeningTile(
            "Urine Test",
            "assets/selfscreening/urinetest.png",
            Get.width < 600
                ? () async {
                    controller.urineTestId != null
                        ? await Get.to(() =>
                            ScreeningReportLoader(id: controller.urineTestId!))
                        : await Get.to(() =>
                            Scaffold(appBar: AppBar(), body: const Urine()));
                    widget.data.urineTestId = controller.urineTestId;
                  }
                : () {
                    Scaffold.of(context).openEndDrawer();
                    setState(() {
                      selectPageView = Scaffold(
                        appBar: AppBar(),
                        body: controller.urineTestId != null
                            ? ScreeningReportLoader(id: controller.urineTestId!)
                            : Urine(),
                      );
                      widget.data.urineTestId = controller.urineTestId;
                    });
                  },
            controller.urineTestId != null,
          );
        });
      }),
      GetBuilder<Selfscreeningcontroller>(builder: (controller) {
        return Builder(builder: (context) {
          return buildScreeningTile(
            "Glucose Test".tr,
            "assets/selfscreening/glucose.png",
            Get.width < 600
                ? () async {
                    controller.glucoseTestId != null
                        ? await Get.to(() => ScreeningReportLoader(
                            id: controller.glucoseTestId!))
                        : await Get.to(
                            () => Scaffold(appBar: AppBar(), body: Glucose()));

                    widget.data.glucoseId = controller.glucoseTestId;
                  }
                : () {
                    Scaffold.of(context).openEndDrawer();
                    setState(() {
                      selectPageView = Scaffold(
                        appBar: AppBar(),
                        body: controller.glucoseTestId != null
                            ? ScreeningReportLoader(
                                id: controller.glucoseTestId!)
                            : Glucose(),
                      );

                      widget.data.glucoseId = controller.glucoseTestId;
                    });
                  },
            controller.glucoseTestId != null,
          );
        });
      }),
      GetBuilder<Selfscreeningcontroller>(builder: (controller) {
        return Builder(builder: (context) {
          return buildScreeningTile(
            "Fetal Monitoring".tr,
            "assets/selfscreening/fetalmon.png",
            Get.width < 600
                ? () async {
                    controller.fetalmonitoringId != null
                        ? await Get.to(() => ScreeningReportLoader(
                            id: controller.fetalmonitoringId!))
                        : await Get.to(() => Scaffold(
                            appBar: AppBar(), body: Fetalmonitoring()));

                    widget.data.fetalTestId = controller.fetalmonitoringId;
                  }
                : () {
                    Scaffold.of(context).openEndDrawer();
                    setState(() {
                      selectPageView = Scaffold(
                        appBar: AppBar(),
                        body: controller.fetalmonitoringId != null
                            ? ScreeningReportLoader(
                                id: controller.fetalmonitoringId!)
                            : Fetalmonitoring(),
                      );

                      widget.data.fetalTestId = controller.fetalmonitoringId;
                    });
                  },
            controller.fetalmonitoringId != null,
          );
        });
      }),
      GetBuilder<Selfscreeningcontroller>(builder: (controller) {
        return Builder(builder: (context) {
          return buildScreeningTile(
            "Ultrasound Test".tr,
            "assets/selfscreening/ultrasound.png",
            Get.width < 600
                ? () async {
                    controller.ultrasoundId != null
                        ? await Get.to(() =>
                            ScreeningReportLoader(id: controller.ultrasoundId!))
                        : await Get.to(() =>
                            Scaffold(appBar: AppBar(), body: Ultrasound()));

                    widget.data.ultrasoundId = controller.ultrasoundId;
                  }
                : () {
                    Scaffold.of(context).openEndDrawer();
                    setState(() {
                      selectPageView = Scaffold(
                        appBar: AppBar(),
                        body: controller.ultrasoundId != null
                            ? ScreeningReportLoader(
                                id: controller.ultrasoundId!)
                            : Ultrasound(),
                      );

                      widget.data.ultrasoundId = controller.ultrasoundId;
                    });
                  },
            controller.ultrasoundId != null,
          );
        });
      })
    ];
  }

  Widget buildScreeningTile(
      String title, String imagePath, VoidCallback onTap, bool isCompleted) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            offset: const Offset(0, 2),
            blurRadius: 6,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Image.asset(
            imagePath,
            width: 30,
            height: 30,
          ),
        ),
        title: Text(
          title.tr,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isCompleted
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isCompleted ? "Completed".tr : "Pending".tr,
                style: TextStyle(
                  color: isCompleted ? Colors.green : Colors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        trailing: Icon(
          isCompleted ? Icons.check_circle : Icons.arrow_forward_ios,
          color: isCompleted ? Colors.green : Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}

wrapWithScaffold(widget) {
  return Scaffold(
    appBar: AppBar(),
    body: widget,
  );
}

class LabreportOptions {
  LabreportOptions(this.x, this.screen, this.img);
  String x;
  Widget screen;
  String img;
}
