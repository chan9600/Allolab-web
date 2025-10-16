import 'dart:convert';
import 'dart:io';


import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/report_api.dart';
import 'package:savemom/components/drop_down.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/model/lab_request_model.dart';
import 'package:savemom/services/firebase.dart';
import 'package:savemom/utils/image_utils.dart';

class AddReport extends StatefulWidget {
  String? checklistId;
  String? checklistName;
  LabRequestModel? labrequest;
  final String userId;
  AddReport({super.key, this.checklistId,  this.checklistName, this.labrequest, required this.userId});

  @override
  State<AddReport> createState() => _AddReportState();
}

class _AddReportState extends State<AddReport> {

    String? image;
    String? reportType;
    File? imageFile;
    bool validReport = true;

    TextEditingController description = TextEditingController();

    // Globalpatientcontroller gpc = Get.find<Globalpatientcontroller>();


      Future<void> submit () async {

        if(validReport==false){

          print("Invalid Report");

          // showToast("Please Upload Correct Report", false);

          Fluttertoast.showToast(msg: "Please Upload Correct Report".tr);

          return;

        }

         if(image==null){
          showToast("Please Upload Image".tr, false);
          return;
        }

        if(reportType==null){
          showToast("Please select Report Type".tr, false);
          return;
        }

    




    
    Map<String,dynamic> data = {
      "report_type":reportType,
      // "details":reportData,
      "imageUrl":image,
      "description":description.text,
      "userID" : widget.userId,
      "checklistId": widget.checklistId,
      "requestID": widget.labrequest?.id,
    };
     final req =  await ReportApi.addReport(data);


      if(req.success==false){
        showToast(req.detail.tr, false);
        return;
      }


      if(widget.labrequest!=null){
        widget.labrequest!.reportID = req.id;
        widget.labrequest!.status = "completed";
      }


      // showToast("Added Report Successfully", true);

      Fluttertoast.showToast(msg: "Added Report Successfully".tr);

      Get.back();

      

  }

  

    Future<void> processImage() async {

      final prompt = "This is my medical report ,dont give my name and details, summarize with important details in 4 lines, respond in schema {valid : bool,summary : text , reportType : get from image} , if the report is related to medical , return valid true else false";

      if(imageFile!=null){

      final summary = await OurFirebase.askVertexAi(imageFile!,prompt);

      final data = jsonDecode(summary);

      validReport = data["valid"];

      description.text = data["summary"];

      reportType = data["reportType"];

      print(data);


      setState(() {
        
      });

      }

      
      
    }

    List<String> reportTypes = [
                  "ECG".tr,
                  "Blood Test".tr,
                  "HCG".tr,
                  "Lab Test".tr,
                  "x-ray".tr,
                  "Ultrasound Scan".tr,
                  "CT Scan".tr,
                  "Mammogram".tr,
                  "MRI".tr,
                  "Others".tr
                ];



    @override
  void initState() {
    super.initState();
    if(widget.labrequest!=null){
      reportType = widget.labrequest!.name;
    }
  }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
    onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text("Add Report".tr),
        ),
      
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
      
              
      
              children: [
      
      
                              if(widget.checklistId!=null)
                Container(
                  decoration: BoxDecoration(
                    color: getPrimaryColor(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  width: double.infinity,
                  
                  
                  child: Column(
                    children: [
                      Text("Lab Test Checklist".tr,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white
                      ),
                      
                      textAlign: TextAlign.center,
                      
                      ),
                
                      Divider(color: Colors.white30),
                
                      Text("${widget.checklistName}".tr,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white
                      ),
                      
                      textAlign: TextAlign.center,
                      
                      ),
                    ],
                  ),
                ),
      
                SizedBox(
                  height: 10.0,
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
                                              image==null?  Text(
                                                  "NO IMAGE".tr,
                                                  style: const TextStyle(
                                                      fontSize: 18, color: White),
                                                ):
                                                CachedNetworkImage(imageUrl: image!)
                                                  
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
                          
                               image==null ?  Center(
                                  child: Text(
                                  "Click Add Image Button".tr,
                                  style: TextStyle(fontSize: 18),
                                )) :
                                CachedNetworkImage(imageUrl: image!)
      
                        ),
                ),
      
                          const SizedBox(
                  height: 10.0,
                ),
      
      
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
                                      onPressed: () async {

                                      Loadingbar.use("Analyzing Report".tr,() async {


                                      final url = await  Imageutils.getImageFromCamera(context);
                                      setState(() {
                                        image = url![0] as String;
                                        imageFile = url[1] as File;
                                      });



                                       await processImage();
                                      });




      
      
      
                                      
                                      
      
                                      },
                                      backgroundColor: Colors.amberAccent,
                                      child: Image.asset(
                                        'assets/General/camera.png',
                                        scale: 16,
                                      )),
                                  FloatingActionButton(
                                      elevation: 0,
                                      focusColor: Colors.greenAccent,
                                      tooltip: "Gallery",
                                      onPressed: () async {
                                        
                                        Loadingbar.use("Analyzing Report".tr, () async{

                                      final url = await  Imageutils.getImageFromGallery(context);
                                      setState(() {
                                        image = url![0] as String;
                                        imageFile = url[1] as File;
                                      });

                                      await processImage();

                                        });


      
      

                                      },
                                          // reportController.getImageFromGallery(),
                                      backgroundColor: Colors.indigoAccent,
                                      child: Image.asset(
                                        'assets/General/gallery.png',
                                        scale: 16,
                                      )),
                                ],
                              ),
                            )),
                    icon:const Icon(Icons.add_a_photo),
                    label: Text("ADD IMAGE".tr)),
      
                                  SizedBox(
                  height: 10.0,
                ),
      
                             SizedBox(
                  height: 10.0,
                ),
      
                DropDownCustom(
                  
                  options: reportTypes, 
                label: "Select Type of Report".tr, onChanged: (v){

                  reportType = v;
                  setState(() {
        
                  });
      
                }, value: reportType),
      
                                             SizedBox(
                  height: 10.0,
                ),
      
                              TextFormField(
                  controller: description,
                  decoration: InputDecoration(
                      labelText: "Write Description".tr,
                      border: OutlineInputBorder()),
                  keyboardType: TextInputType.text,
                  maxLines: 5,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter Description'.tr;
                    }
                    return null;
                  },
                ),
      
                const SizedBox(
                  height: 20.0,
                ),
      
                ElevatedButton(
      
                  
      
                    style: ElevatedButton.styleFrom(
                        minimumSize: Size(300, 50),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(40))),
                    onPressed: () async {
                      await Loadingbar.use("Uploading Report ...".tr, submit
                      );
                      // Get.back();
                    }
                       ,
                    
                    child: Text(validReport? "ADD REPORT".tr:"Invalid Report".tr)),
      
      
      
      
      
      
                    
      
      
      
      
      
      
              ],
            ),
            )
          ),
      
      ),
    );
  }
}