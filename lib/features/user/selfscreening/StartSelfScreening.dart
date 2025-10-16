import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/controllers/self_screening_controller.dart';
import 'package:savemom/features/user/selfscreening/list_self_screening.dart';
import 'package:savemom/features/user/selfscreening/self_screening.dart';
import 'package:savemom/model/self_screen_model.dart';

class StartSelfScreening extends StatefulWidget {
  const StartSelfScreening({super.key});

  @override
  State<StartSelfScreening> createState() => _ScreeningWithReportsState();
}

PageStorageBucket storageBucket = PageStorageBucket();
Widget selectPageView = SizedBox();

class _ScreeningWithReportsState extends State<StartSelfScreening> {
  List<LabreportOptions> ls = [
    LabreportOptions(
        "Symptoms".tr,
        SelfScreening(
          initPage: 0,
        ),
        "symptoms.png"),
    LabreportOptions(
        "Vital Test".tr,
        SelfScreening(
          initPage: 1,
        ),
        "vitals.png"),
    LabreportOptions(
        "Hemoglobin Test".tr,
        SelfScreening(
          initPage: 2,
        ),
        "hemoglobin.png"),
    LabreportOptions(
        "Urine Test".tr,
        SelfScreening(
          initPage: 3,
        ),
        "urinetest.png"),
    LabreportOptions(
        "Glucose Test".tr,
        SelfScreening(
          initPage: 4,
        ),
        "glucose.png"),
    LabreportOptions(
        "Fetal Monitoring".tr,
        SelfScreening(
          initPage: 5,
        ),
        "fetalmon.png"),
    LabreportOptions(
        "Ultrasound Test".tr,
        SelfScreening(
          initPage: 6,
        ),
        "ultrasound.png")
  ];

  Selfscreeningcontroller sc = Get.put(Selfscreeningcontroller());

  GlobalUserController gpc = Get.find<GlobalUserController>();

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        title: Text("Self Screening".tr),

        // actions: [

        //   TextButton.icon(onPressed: ()async {

        //   bool sympsub = sc.symptomsUploaded;
        //   bool vitsub = sc.vitalsUploaded;

        //  final item =  SelfScreeningModel(created: DateTime(2024),
        //   id: sc.screeningId,
        //   hemoglobinId: sc.hemoglobinId,
        //   urineTestId: sc.urineTestId,
        //   glucoseId: sc.glucoseTestId,
        //   fetalTestId: sc.fetalmonitoringId,
        //   ultrasoundId: sc.ultrasoundId,
        //   params: {"vitals" : sc.vitalsData, "symptoms" : sc.getSelectedSymptoms()});

        // await  Get.to(()=>  SelfScreeningList(userid: gpc.id!,));

        // sc.setSelfScreeningData(item);

        //   sc.symptomsUploaded = sympsub;
        //   sc.vitalsUploaded = vitsub;

        //   sc.update();

        // }, icon: const Icon(Icons.history),
        // label: Text("History".tr),
        // )],
      ),
      endDrawer: Drawer(
          shape: RoundedRectangleBorder(),
          child: PageStorage(
            bucket: storageBucket,
            child: selectPageView,
          )),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.only(top: 40, left: 20, right: 20),
          width: double.infinity,
          child: Column(children: [
            Image.asset("assets/icons/report.png",
                scale: 1, width: 80, height: 80),
            const SizedBox(
              height: 20,
            ),
            Text(
              "Let's begin the test".tr,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 40,
            ),

            GetBuilder<Selfscreeningcontroller>(builder: (controller) {
              return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      side: const BorderSide(color: Black)),
                  child: Builder(builder: (context) {
                    return InkWell(
                        borderRadius: BorderRadius.circular(8.0),
                        highlightColor: accentColor.withOpacity(0.1),
                        splashColor: accentColor.withOpacity(0.8),
                        onTap: width < 600
                            ? () => Get.to(
                                () => SelfScreening(
                                      initPage: 0,
                                    ),
                                transition: Transition.rightToLeft)
                            : () {
                                Scaffold.of(context).openEndDrawer();
                                setState(() {
                                  selectPageView = SelfScreening(
                                    initPage: 0,
                                  );
                                });
                              },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: ListTile(
                              leading: Image.asset(
                                "assets/selfscreening/symptoms.png",
                                scale: 12,
                              ),
                              title: Text(
                                "Symptoms".tr,
                                style: const TextStyle(fontSize: 18),
                              ),
                              trailing: controller.symptomsUploaded
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : const Icon(Icons.arrow_forward_ios_rounded,
                                      color: Black)),
                        ));
                  }));
            }),

            const SizedBox(
              height: 20,
            ),

            GetBuilder<Selfscreeningcontroller>(builder: (controller) {
              return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      side: const BorderSide(color: Black)),
                  child: Builder(builder: (context) {
                    return InkWell(
                        borderRadius: BorderRadius.circular(8.0),
                        highlightColor: accentColor.withOpacity(0.1),
                        splashColor: accentColor.withOpacity(0.8),
                        onTap: width < 600
                            ? () => Get.to(
                                () => SelfScreening(
                                      initPage: 1,
                                    ),
                                transition: Transition.rightToLeft)
                            : () {
                                Scaffold.of(context).openEndDrawer();
                                setState(() {
                                  selectPageView = SelfScreening(
                                    initPage: 1,
                                  );
                                });
                              },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: ListTile(
                              leading: Image.asset(
                                "assets/selfscreening/vitals.png",
                                scale: 12,
                              ),
                              title: Text(
                                "Vital Test".tr,
                                style: const TextStyle(fontSize: 18),
                              ),
                              trailing: controller.vitalsUploaded
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : const Icon(Icons.arrow_forward_ios_rounded,
                                      color: Black)),
                        ));
                  }));
            }),

            const SizedBox(
              height: 20,
            ),

            GetBuilder<Selfscreeningcontroller>(builder: (controller) {
              return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      side: const BorderSide(color: Black)),
                  child: Builder(builder: (context) {
                    return InkWell(
                        borderRadius: BorderRadius.circular(8.0),
                        highlightColor: accentColor.withOpacity(0.1),
                        splashColor: accentColor.withOpacity(0.8),
                        onTap: width < 600
                            ? () => Get.to(
                                () => SelfScreening(
                                      initPage: 2,
                                    ),
                                transition: Transition.rightToLeft)
                            : () {
                                Scaffold.of(context).openEndDrawer();
                                setState(() {
                                  selectPageView = SelfScreening(
                                    initPage: 2,
                                  );
                                });
                              },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: ListTile(
                              leading: Image.asset(
                                "assets/selfscreening/hemoglobin.png",
                                scale: 12,
                              ),
                              title: Text(
                                "Hemoglobin Test".tr,
                                style: const TextStyle(fontSize: 18),
                              ),
                              trailing: controller.hemoglobinId != null
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : const Icon(Icons.arrow_forward_ios_rounded,
                                      color: Black)),
                        ));
                  }));
            }),

            const SizedBox(
              height: 20,
            ),

            GetBuilder<Selfscreeningcontroller>(builder: (controller) {
              return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      side: const BorderSide(color: Black)),
                  child: Builder(builder: (context) {
                    return InkWell(
                        borderRadius: BorderRadius.circular(8.0),
                        highlightColor: accentColor.withOpacity(0.1),
                        splashColor: accentColor.withOpacity(0.8),
                        onTap: width < 600
                            ? () => Get.to(
                                () => SelfScreening(
                                      initPage: 3,
                                    ),
                                transition: Transition.rightToLeft)
                            : () {
                                Scaffold.of(context).openEndDrawer();
                                setState(() {
                                  selectPageView = SelfScreening(
                                    initPage: 3,
                                  );
                                });
                              },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: ListTile(
                              leading: Image.asset(
                                "assets/selfscreening/urinetest.png",
                                scale: 12,
                              ),
                              title: Text(
                                "Urine Test".tr,
                                style: const TextStyle(fontSize: 18),
                              ),
                              trailing: controller.urineTestId != null
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : const Icon(Icons.arrow_forward_ios_rounded,
                                      color: Black)),
                        ));
                  }));
            }),

            const SizedBox(
              height: 20,
            ),

            GetBuilder<Selfscreeningcontroller>(builder: (controller) {
              return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      side: const BorderSide(color: Black)),
                  child: Builder(builder: (context) {
                    return InkWell(
                        borderRadius: BorderRadius.circular(8.0),
                        highlightColor: accentColor.withOpacity(0.1),
                        splashColor: accentColor.withOpacity(0.8),
                        onTap: width < 600
                            ? () => Get.to(
                                () => SelfScreening(
                                      initPage: 4,
                                    ),
                                transition: Transition.rightToLeft)
                            : () {
                                Scaffold.of(context).openEndDrawer();
                                setState(() {
                                  selectPageView = SelfScreening(
                                    initPage: 4,
                                  );
                                });
                              },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: ListTile(
                              leading: Image.asset(
                                "assets/selfscreening/glucose.png",
                                scale: 12,
                              ),
                              title: Text(
                                "Glucose Test".tr,
                                style: const TextStyle(fontSize: 18),
                              ),
                              trailing: controller.glucoseTestId != null
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : const Icon(Icons.arrow_forward_ios_rounded,
                                      color: Black)),
                        ));
                  }));
            }),

            const SizedBox(
              height: 20,
            ),

            GetBuilder<Selfscreeningcontroller>(builder: (controller) {
              return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      side: const BorderSide(color: Black)),
                  child: Builder(builder: (context) {
                    return InkWell(
                        borderRadius: BorderRadius.circular(8.0),
                        highlightColor: accentColor.withOpacity(0.1),
                        splashColor: accentColor.withOpacity(0.8),
                        onTap: width < 600
                            ? () => Get.to(
                                () => SelfScreening(
                                      initPage: 5,
                                    ),
                                transition: Transition.rightToLeft)
                            : () {
                                Scaffold.of(context).openEndDrawer();
                                setState(() {
                                  selectPageView = SelfScreening(
                                    initPage: 5,
                                  );
                                });
                              },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: ListTile(
                              leading: Image.asset(
                                "assets/selfscreening/fetalmon.png",
                                scale: 12,
                              ),
                              title: Text(
                                "Fetal Monitoring".tr,
                                style: TextStyle(fontSize: 18),
                              ),
                              trailing: controller.fetalmonitoringId != null
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : const Icon(Icons.arrow_forward_ios_rounded,
                                      color: Black)),
                        ));
                  }));
            }),

            const SizedBox(
              height: 20,
            ),

            GetBuilder<Selfscreeningcontroller>(builder: (controller) {
              return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      side: const BorderSide(color: Black)),
                  child: Builder(builder: (context) {
                    return InkWell(
                        borderRadius: BorderRadius.circular(8.0),
                        highlightColor: accentColor.withOpacity(0.1),
                        splashColor: accentColor.withOpacity(0.8),
                        onTap: width < 600
                            ? () => Get.to(
                                () => SelfScreening(
                                      initPage: 6,
                                    ),
                                transition: Transition.rightToLeft)
                            : () {
                                Scaffold.of(context).openEndDrawer();
                                setState(() {
                                  selectPageView = SelfScreening(
                                    initPage: 6,
                                  );
                                });
                              },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: ListTile(
                              leading: Image.asset(
                                "assets/selfscreening/ultrasound.png",
                                scale: 12,
                              ),
                              title: Text(
                                "Ultrasound Test".tr,
                                style: TextStyle(fontSize: 18),
                              ),
                              trailing: controller.ultrasoundId != null
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : const Icon(Icons.arrow_forward_ios_rounded,
                                      color: Black)),
                        ));
                  }));
            }),

            const SizedBox(
              height: 20,
            ),

            // ListView.builder(
            //   physics: NeverScrollableScrollPhysics(),
            //   itemCount: ls.length,
            //   shrinkWrap: true,
            //   itemBuilder:(context, index) {
            //     String title = ls[index].x;
            //     Widget sc = ls[index].screen;
            //     String img = ls[index].img;

            //     return Column(
            //       children: [
            //         Card(
            //         shape: RoundedRectangleBorder(
            //             borderRadius: BorderRadius.circular(8.0),
            //             side: const BorderSide(color: Black)),
            //         child: InkWell(
            //             borderRadius: BorderRadius.circular(8.0),
            //             highlightColor: accentColor.withOpacity(0.1),
            //             splashColor: accentColor.withOpacity(0.8),
            //             onTap: () =>
            //             Get.to(sc ,
            //                 transition: Transition.rightToLeft),
            //             child: Padding(
            //               padding: const EdgeInsets.only(top: 8, bottom: 8),
            //               child: ListTile(
            //                 leading: Image.asset(
            //                   "assets/selfscreening/$img",
            //                   scale: 12,
            //                 ),
            //                 title: Text(
            //                   title,
            //                   style: TextStyle(fontSize: 18),
            //                 ),
            //                 trailing:
            //                     Icon(Icons.arrow_forward_ios_rounded, color: Black),
            //               ),
            //             ))),

            //             SizedBox(
            //   height: 20,
            // ),
            //       ],
            //     );

            //   }),
          ]),
        ),
      ),
    );
  }

  Widget ScreeningItem(String title, Widget sc, String img) {
    return Column(
      children: [
        Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
                side: BorderSide(color: Black)),
            child: InkWell(
                borderRadius: BorderRadius.circular(8.0),
                highlightColor: accentColor.withOpacity(0.1),
                splashColor: accentColor.withOpacity(0.8),
                onTap: () => Get.to(sc, transition: Transition.rightToLeft),
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  child: ListTile(
                    leading: Image.asset(
                      "assets/labReports/$img",
                      scale: 12,
                    ),
                    title: Text(
                      title.tr,
                      style: TextStyle(fontSize: 18),
                    ),
                    trailing:
                        Icon(Icons.arrow_forward_ios_rounded, color: Black),
                  ),
                ))),
        SizedBox(
          height: 20,
        ),
      ],
    );
  }
}

class LabreportOptions {
  LabreportOptions(this.x, this.screen, this.img);
  String x;
  Widget screen;
  String img;
}
