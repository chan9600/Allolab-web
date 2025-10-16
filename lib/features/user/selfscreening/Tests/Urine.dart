
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:get/get.dart';
import 'package:get/route_manager.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/components/drop_down.dart';
import 'package:savemom/components/tf_field.dart';
import 'package:savemom/features/user/selfscreening/controller/Reports/urineTestController.dart';

class Urine extends StatelessWidget {
  const Urine({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: 
          GetBuilder<Urinetestcontroller>(
            init: Urinetestcontroller(),
            builder:(controller) => 
          Column(
            children: [

                      SizedBox(
              width: double.infinity,
              child: Text(
                "Add Urine Report".tr,
                style: const TextStyle(
                  fontSize: 20,
                ),
              ),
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
                                        child: 
                                        controller.fileImage64 == null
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
                                      padding: EdgeInsets.all(10),
                                      child: IconButton(
                                          icon:const Icon(
                                            Icons.arrow_back,
                                            color: White,
                                          ),
                                          onPressed: () =>
                                              Navigator.pop(context)),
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
                        child: 
                        controller.fileImage64 == null
                            ? Center(
                                child: Text(
                                "Click Add Image Button".tr,
                                style: TextStyle(fontSize: 18),
                              ))
                            : Image.memory(base64Decode(controller.fileImage64)),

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
                                height: MediaQuery.of(context).size.height / 5,
                                color: White,
                                padding: EdgeInsets.only(top: 18.0, bottom: 18.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.center,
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
                                        onPressed: () => 
                                            controller.getImageFromCamera(context),
                                        backgroundColor: Colors.amberAccent,
                                        child: Image.asset(
                                          'assets/camera.png',
                                          scale: 16,
                                        )),
                                    FloatingActionButton(
                                        elevation: 0,
                                        focusColor: Colors.greenAccent,
                                        tooltip: "Gallery",
                                        onPressed: () => 
                                            controller.getImageFromGallery(context),
                                        backgroundColor: Colors.indigoAccent,
                                        child: Image.asset('assets/gallery.png',
                                          scale: 16,
                                        )),
                                  ],
                                ),
                              )),
                                                icon:const Icon(Icons.add_a_photo),
                                                label: Text("Upload Report".tr)),
                            ],
                          ),

                              const  SizedBox(
                                height: 10.0,
                              ),


                              DropDownCustom(options: ["Yes".tr, "No".tr], 
                              label: "Alpamine Present".tr, 
                              
                              onChanged: (v){

                                controller.alphaminePresent = v;
                                controller.update();

                              }, value:controller.alphaminePresent),



                         

                             const SizedBox(
                                      height: 20.0,
                                    ),

                             DropDownCustom(options: ["Yes".tr, "No".tr], 
                              label: "Sugar Present".tr, 
                              
                              onChanged: (v){
                                controller.sugarPresent = v;
                                controller.update();
                              }, value:controller.sugarPresent),


                           SizedBox(
                height: 10.0,
              ),



                                           SizedBox(
                height: 10.0,
              ),

                            TFField(label: "Description".tr,mLines: 5,
                            txtController: controller.desc,),

               const SizedBox(
                height: 20.0,
              ),


                        ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      fixedSize:const Size(300, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40))),
                  onPressed: controller.submit,
                  child: Obx(()=>
                    controller.loading.value?
                    const Center(child: CircularProgressIndicator(color: White,)):
                    controller.created.value ?
                    Text("REPORT ADDED".tr):
                    Text("ADD REPORT".tr)))






            ],
        ))
          )
        ),

    );
  }



}