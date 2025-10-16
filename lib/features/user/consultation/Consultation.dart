
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:localstorage/localstorage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/controllers/self_screening_controller.dart';
import 'package:savemom/features/user/appointment/appointment_selfscreening_loader.dart';
import 'package:savemom/model/appointment/appointment_base.dart';
import 'package:savemom/services/firebase.dart';

class Consultation extends StatelessWidget {
  AppointmentBase data;
  Consultation({super.key, required this.data});

  Selfscreeningcontroller controller = Get.put(Selfscreeningcontroller());

  @override
  Widget build(BuildContext context) {

    final PrimaryColor = getPrimaryColor(context);
    var width=MediaQuery.of(context).size.width;


    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(actions: [Container()],
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          "View Appointment".tr,
          style: TextStyle(
            color: Black,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: PrimaryColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      endDrawer: Drawer(shape: RoundedRectangleBorder(),child: AppointmentSelfscreeningLoader(id: data.id),),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Doctor Appointment Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.15),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                margin: EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: PrimaryColor.withOpacity(0.2),
                                width: 2,
                              ),
                            ),
                            child: renderUserImage(data.doctor.image, 
                              30),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Dr. ${data.doctor.name}",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                    color: Black,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  "Appointment Details".tr,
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
                      SizedBox(height: 20),
                      Divider(
                        thickness: 1,
                        color: PrimaryColor.withOpacity(0.1),
                      ),
                      SizedBox(height: 16),
                      _buildInfoRowWithIcon(
                        Icons.calendar_today_outlined, 
                        "Date", 
                        "${DateFormat("dd-MM-yyyy").format(data.appointmentDate)}",
                        iconColor: PrimaryColor,
                      ),
                      SizedBox(height: 12),
                      _buildInfoRowWithIcon(
                        Icons.access_time_outlined, 
                        "Time".tr, 
                        "${data.timing.formattedAvailableFrom}",
                        iconColor: PrimaryColor,
                      ),
                      SizedBox(height: 12),
                      _buildInfoRowWithIcon(
                        Icons.info_outline, 
                        "Status".tr, 
                        "${data.status}",
                        iconColor: PrimaryColor,
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding: EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: PrimaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.medical_information_outlined,
                                  size: 20,
                                  color: PrimaryColor,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  "Diagnosis".tr,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: PrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Text(
                              "${data.reason}".tr,
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[800],
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Self Screening Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.12),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                margin: EdgeInsets.only(bottom: 16),
                child: Builder(
                  builder: (context) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      splashColor: PrimaryColor.withOpacity(0.1),
                      onTap:width<600? () {
                    
                          controller.appointmentid = data.id;
                    
                          Get.to(()=> AppointmentSelfscreeningLoader(id: data.id));
                    
                         
                      }:(){
                        Scaffold.of(context).openEndDrawer();
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: PrimaryColor.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Image.asset(
                                "assets/selfscreening/symptoms.png",
                                width: 30,
                                height: 30,
                              ),
                            ),
                            SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Self Screening".tr,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: Black,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Container(
                                  width: 150,
                                  child: AutoSizeText(
                                    "Add Symptoms and Vitals".tr,
                                    maxLines: 1,
                                    maxFontSize: 12,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                )
                              ],
                            ),
                            // Spacer(),
                            Container(
                              height: 20,
                              width: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: PrimaryColor.withOpacity(0.08),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  color: PrimaryColor,
                                  size: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                ),
              ),

              const SizedBox(height: 12),

              // Container(
              //   decoration: BoxDecoration(
              //     color: PrimaryColor,
              //     borderRadius: BorderRadius.circular(16),
              //     boxShadow: [
              //       BoxShadow(
              //         color: PrimaryColor.withOpacity(0.3),
              //         blurRadius: 12,
              //         offset: Offset(0, 4),
              //       ),
              //     ],
              //   ),
              //   margin: EdgeInsets.only(bottom: 8),
              //   child: InkWell(
              //     borderRadius: BorderRadius.circular(16),
              //     splashColor: Colors.white.withOpacity(0.1),
              //     onTap: () async {
              //       // await Permission.microphone.request();
              //       // await Permission.camera.request();

              //       // if (await Permission.camera.isGranted &&
              //       //     await Permission.microphone.isGranted) {
              //       //   print("Call Triggered");
              //       //   print(data);
              //       //   String myid = localStorage.getItem("uid")!;
              //       //   await OurFirebase.createCall(
              //       //       (data["doctor"]["uid"]).toString(), myid, "Patient");
              //       // }
              //     },
              //     child: Padding(
              //       padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0),
              //       child: Row(
              //         children: [
              //           Container(
              //             padding: EdgeInsets.all(12),
              //             decoration: BoxDecoration(
              //               color: Colors.white,
              //               borderRadius: BorderRadius.circular(12),
              //             ),
              //             child: Image.asset(
              //               "assets/General/avatar.png",
              //               width: 40,
              //               height: 40,
              //             ),
              //           ),
              //           SizedBox(width: 16),
              //           Column(
              //             crossAxisAlignment: CrossAxisAlignment.start,
              //             children: [
              //               Text(
              //                 "Connect with Doctor".tr,
              //                 style: TextStyle(
              //                   fontWeight: FontWeight.w600,
              //                   fontSize: 18,
              //                   color: Colors.white,
              //                 ),
              //               ),
              //               SizedBox(height: 4),
              //               Text(
              //                 "Video Consultation".tr,
              //                 style: TextStyle(
              //                   fontSize: 14, 
              //                   color: Colors.white.withOpacity(0.9),
              //                 ),
              //               )
              //             ],
              //           ),
              //           Spacer(),
              //           Container(
              //             height: 42,
              //             width: 42,
              //             decoration: BoxDecoration(
              //               shape: BoxShape.circle,
              //               color: Colors.white,
              //             ),
              //             child: Icon(
              //               Icons.videocam_rounded,
              //               color: PrimaryColor,
              //               size: 24,
              //             ),
              //           ),
              //         ],
              //       ),
              //     ),
              //   ),
              // ),
            
            
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRowWithIcon(IconData icon, String label, String value, {Color? iconColor}) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: iconColor ?? PrimaryColor,
        ),
        SizedBox(width: 12),
        Text(
          "$label: ".tr,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
          ),
        ),
        Expanded(
          child: Text(
            value.tr,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}

// This is a stub class for the SelfScreening page - no changes to functionality
class SelfScreening extends StatelessWidget {
  final String id;
  
  const SelfScreening({Key? key, required this.id}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          "Self Screening".tr,
          style: TextStyle(
            color: Black,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: PrimaryColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Text("Self Screening Page for ID:".tr+ id),
      ),
    );
  }
}