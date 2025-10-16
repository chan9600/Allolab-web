
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/controllers/self_screening_controller.dart';
import 'package:savemom/features/user/Vitals/Vitals.dart';
import 'package:savemom/features/user/selfscreening/Tests/FetalMonitoring.dart';
import 'package:savemom/features/user/selfscreening/Tests/Glucose.dart';
import 'package:savemom/features/user/selfscreening/Tests/Hemoglobin.dart';
import 'package:savemom/features/user/selfscreening/Tests/UltraSound.dart';
import 'package:savemom/features/user/selfscreening/Tests/Urine.dart';
import 'package:savemom/features/user/selfscreening/controller/Reports/fetalMonitoringController.dart';
import 'package:savemom/features/user/selfscreening/controller/Reports/glucoseController.dart';
import 'package:savemom/features/user/selfscreening/controller/Reports/hemoglobinController.dart';
import 'package:savemom/features/user/selfscreening/controller/Reports/ultraSoundController.dart';
import 'package:savemom/features/user/selfscreening/controller/Reports/urineTestController.dart';
import 'package:savemom/features/user/selfscreening/symptoms_screen.dart';

class SelfScreening extends StatefulWidget {
   int initPage = 0;
    SelfScreening({super.key, required this.initPage});

  @override
  State<SelfScreening> createState() => _SelfScreeningState();
}

class _SelfScreeningState extends State<SelfScreening> {

    late int initP;
    int i = 0;
    late PageController pg ;


    @override
    void initState() {
      super.initState();
      initP = widget.initPage;
      i=initP;
      pg = PageController(initialPage: initP);

    }

    

  void _updateCurrentPageIndex(int index) {
    pg.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }


  Selfscreeningcontroller controller = Get.put(Selfscreeningcontroller());

  Hemoglobincontroller hemocont = Get.put(Hemoglobincontroller());
  Urinetestcontroller urinecont = Get.put(Urinetestcontroller());
  Glucosecontroller glucosecont = Get.put(Glucosecontroller());
  Fetalmonitoringcontroller fetalcont = Get.put(Fetalmonitoringcontroller());
  Ultrasoundcontroller ultrasoundcont = Get.put(Ultrasoundcontroller());


    


  void submit(int i) async {

  List<Function> funclist = [
        controller.submitSymptoms,
        controller.submitVitals,
        hemocont.submit,
        urinecont.submit,
        glucosecont.submit,
        fetalcont.submit,
        ultrasoundcont.submit
    ];


    // print("i = $i");

    // if(i<2){
    await funclist[i]();

    // }


  }


  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: AppBar(
        title: Text("Self Screening".tr),
      ),


      body: PageView(
        physics:const NeverScrollableScrollPhysics(),
        controller: pg,
        onPageChanged: (index) {
          print(index);
          setState(() {
            i=index;
          });

        },
        children: [
          SymptomsScreen(context),
          VitalsScreen(),
          
          Hemoglobin(),
          const Urine(),
          const Glucose(),
          Fetalmonitoring(),
          const Ultrasound(),
          // summary(),

        ],
      ),


      bottomNavigationBar: Container(
                padding: const EdgeInsets.only(top: 6.0, left: 20, right: 20, bottom: 10),
        color: Get.isDarkMode ? darkGrey2 : White,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
                      Visibility(
                        visible: i!=0,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: getPrimaryColor(context),
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                            // primary: PrimaryColor,
                            foregroundColor: Colors.white

                          ),
                          onPressed: () {

                            // _updateCurrentPageIndex(i>0?i--:0);
                            pg.previousPage(duration: Durations.medium1,curve: Curves.bounceInOut);

// setState(() {
  
// });
                          },
                          child: Text("BACK".tr),
                        ),
                      ),



                      // ElevatedButton(
                      //   style: ElevatedButton.styleFrom(
                      //     padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
                      //     shape: RoundedRectangleBorder(
                      //         borderRadius: BorderRadius.circular(20)),
                      //     // primary: PrimaryColor,
                      //     backgroundColor: PrimaryColor,
                      //     foregroundColor: Colors.white
                          
                      //   ),
                      //   // onPressed: () => serviceController.addCheckupDetails(),
                      //   onPressed: () {
                          
                      //   },
                      //   child: Text("SAVE"),
                      // ),

                      // Container(),


                      Visibility(
                        visible: i==6?false:true,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                            backgroundColor: getPrimaryColor(context),
                            textStyle: TextStyle(color: White),
                            foregroundColor: Colors.white
                          ),
                          onPressed: () {

                            showDialog(
                              
                              context: context, 
                            
                            builder:(context) => 
                            
                            AlertDialog(
                              title: Text("Confirm".tr),
                              content: Text("Choose Yes to Save the Data".tr),

                              actions: [
                                TextButton(
    child: Text("Cancel".tr),
    onPressed:  () {
      Navigator.pop(context);
    },
  ),


  TextButton(
    child: Text("Save".tr),
    onPressed:  () { 
      Navigator.pop(context);

    pg.nextPage(duration: const Duration(milliseconds: 300),curve: Curves.linear);
    submit(i); 
    },
  )
                              ],
                            ),);

                          },
                          child: Text("NEXT".tr
                          ),
                        ),
                      ),

                      if(i==6)
                      ElevatedButton(onPressed: () {


                        showDialog(
                              
                              context: context, 
                            
                            builder:(context) => 
                            
                            AlertDialog(
                              title: Text("Confirm".tr),
                              content:  Text("Choose Yes to Save the Data".tr),

                              actions: [
                                TextButton(
    child: Text("Cancel".tr),
    onPressed:  () {
      Navigator.pop(context);
    },
  ),


  TextButton(
    child: Text("Finish".tr),
    onPressed:  () { 
      Navigator.pop(context);

    Loadingbar.use("Completing Self Screening".tr, ultrasoundcont.submit);
    Get.back();
    
    },
  )
                              ],
                            ),);


                        
                        
                      }, 
                      child: Text("Finish".tr),)

        ],),
      ),
    );
  }
}