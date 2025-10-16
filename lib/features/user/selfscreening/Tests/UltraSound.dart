import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/components/drop_down.dart';
import 'package:savemom/features/user/selfscreening/Tests/selectorWidgets.dart';
import 'package:savemom/features/user/selfscreening/controller/Reports/ultraSoundController.dart';

class Ultrasound extends StatelessWidget {
  const Ultrasound({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<Ultrasoundcontroller>(
          init: Ultrasoundcontroller(),
          builder: (controller) => SingleChildScrollView(
                  child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Text(
                        "Ultrasound".tr,
                        style: const TextStyle(
                          fontSize: 20,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 15,
                    ),

                    GestureDetector(
                      onTap: () => showDialog(
                        context: context,
                        builder: (context) => Container(
                          height: MediaQuery.of(context).size.height,
                          width: MediaQuery.of(context).size.width,
                          color: Black,
                          child: Material(
                            color: Colors.transparent,
                            child: Stack(
                              children: [
                                InteractiveViewer(
                                  child: Center(
                                    child: controller.fileImage64 == null
                                        ? Text(
                                            "NO IMAGE".tr,
                                            style: TextStyle(
                                                fontSize: 18, color: White),
                                          )
                                        : Image.memory(base64Decode(
                                            controller.fileImage64)),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: IconButton(
                                      icon: const Icon(
                                        Icons.arrow_back,
                                        color: White,
                                      ),
                                      onPressed: () => Navigator.pop(context)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      child: Container(
                        height: MediaQuery.of(context).size.height / 3,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: controller.fileImage64 == null
                            ? Center(
                                child: Text(
                                "Click Add Image Button".tr,
                                style: TextStyle(fontSize: 18),
                              ))
                            : Image.memory(
                                base64Decode(controller.fileImage64)),
                      ),
                    ),

                    const SizedBox(
                      height: 10.0,
                    ),

                    Row(
                      children: [
                        TextButton.icon(
                            onPressed: () => showModalBottomSheet(
                                context: context,
                                builder: (context) => Container(
                                      height:
                                          MediaQuery.of(context).size.height /
                                              5,
                                      color: White,
                                      padding: EdgeInsets.only(
                                          top: 18.0, bottom: 18.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Choose photo from :".tr,
                                            style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 18),
                                          ),
                                          FloatingActionButton(
                                              elevation: 0,
                                              tooltip: "Camera",
                                              onPressed: () => controller
                                                  .getImageFromCamera(context),
                                              backgroundColor:
                                                  Colors.amberAccent,
                                              child: Image.asset(
                                                'assets/camera.png',
                                                scale: 16,
                                              )),
                                          FloatingActionButton(
                                              elevation: 0,
                                              focusColor: Colors.greenAccent,
                                              tooltip: "Gallery",
                                              onPressed: () => controller
                                                  .getImageFromGallery(context),
                                              backgroundColor:
                                                  Colors.indigoAccent,
                                              child: Image.asset(
                                                'assets/gallery.png',
                                                scale: 16,
                                              )),
                                        ],
                                      ),
                                    )),
                            icon: Icon(Icons.add_a_photo),
                            label: Text("Upload Report".tr)),

                        //  TextButton.icon(onPressed: (){

                        //    },
                        //    icon: Icon(Icons.account_tree_sharp),
                        //    label: Text("Automatic"),)
                      ],
                    ),

                    SizedBox(
                      height: 10.0,
                    ),

                    DropDownCustom(
                        options: [
                          "Cephalic".tr,
                          "Breech".tr,
                          "Shoulder".tr,
                          "Compound".tr
                        ],
                        label: "Fetal Presentation".tr,
                        onChanged: (t) {
                          controller.fetalPresentation = t;
                          controller.update();
                        },
                        value: controller.fetalPresentation),

                    SizedBox(
                      height: 20.0,
                    ),

                    DropDownCustom(
                        options: ["Present".tr, "Absent".tr],
                        label: "Fetal Movement".tr,
                        onChanged: (t) {
                          controller.fetalMovement = t;
                          controller.update();
                        },
                        value: controller.fetalMovement),

                    SizedBox(
                      height: 20.0,
                    ),

                    DropDownCustom(
                        options: [
                          "Anterior".tr,
                          "Posterior".tr,
                          "Fundal".tr,
                          "Lateral".tr,
                          "Low-lying".tr
                        ],
                        label: "Placenta".tr,
                        onChanged: (t) {
                          controller.Placenta = t;
                          controller.update();
                        },
                        value: controller.Placenta),
                    SizedBox(
                      height: 20.0,
                    ),

                    ListTile(
                      leading: Image.asset("assets/selfscreening/heart.png"),
                      title: Text("Heart Rate".tr +
                          ": ${controller.heartRate ?? " "} BPM".tr),
                      subtitle: Text("Tap to Change".tr),
                      shape: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey)),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: Text("Heart Rate".tr),
                              content: Row(
                                children: [
                                  ultraSoundHeartMonitoring(),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "BPM".tr,
                                    style: TextStyle(fontSize: 14),
                                  )
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),

                    SizedBox(
                      height: 10.0,
                    ),

                    //TextFormField(
                    //   // controller: reportController.reportDesc,
                    //   decoration: InputDecoration(
                    //       labelText: "Write Description",
                    //       border: OutlineInputBorder()),
                    //   keyboardType: TextInputType.text,
                    //   maxLines: 5,
                    //   validator: (value) {
                    //     if (value == null || value.isEmpty) {
                    //       return 'Please enter Description';
                    //     }
                    //     return null;
                    //   },
                    // ),
                    const SizedBox(
                      height: 20.0,
                    ),

                    TextFormField(
                        decoration: InputDecoration(
                            labelText: "Description".tr,
                            border: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey))),
                        controller: controller.desc,
                        maxLines: 5),

                    const SizedBox(
                      height: 20.0,
                    ),

                    ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            fixedSize: const Size(300, 50),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(40))),
                        onPressed: controller.submit,
                        child: Obx(() => controller.loading.value
                            ? const Center(
                                child: CircularProgressIndicator(
                                color: White,
                              ))
                            : controller.created.value
                                ? Text("REPORT ADDED".tr)
                                : Text("ADD REPORT".tr)))
                  ],
                ),
              ))),
    );
  }
}
