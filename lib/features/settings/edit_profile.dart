import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/edit_profile_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/utils/image_utils.dart';
import 'package:savemom/utils/pincode.dart';

class EditProfile extends StatelessWidget {
   EditProfile({super.key}){
  Get.lazyPut<EditProfileController>(() => EditProfileController());
  }

  @override
  Widget build(BuildContext context) {
    final EditProfileController userController = Get.put(EditProfileController());

    return Scaffold(
      appBar: AppBar(
        title: Text("My Profile".tr),
        
        actions: [
          IconButton(
              icon: Icon(Icons.check),
              onPressed: () async {
                Loadingbar.use("Updating User ...".tr, () async{
                  userController.updateProfile();
                  userController.update();
                });


                
              })
        ],
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      Stack(
                        alignment: AlignmentDirectional.bottomEnd,
                        children: [
                          GestureDetector(
                              onTap: () => showDialog(
                                builder: (BuildContext context) =>
                                    Container(
                                        height: Get.height / 2,
                                        width: Get.width / 2,
                                        child: 
                                            GetBuilder<EditProfileController>(
                                              builder: (controller) {
                                                return controller.image != null
                                                    ? CachedNetworkImage(
                                                        imageUrl: controller.image!,
                                                        
                                                        errorWidget: (context, url, error) => Image.asset("assets/placeholder.webp"),
                                                      )
                                                    : Image.asset("assets/placeholder.webp");
                                              }
                                            )),
                                context: context,
                              ),
                              child: GetBuilder<EditProfileController>(
                                builder: (controller) =>
                                renderUserImage(controller.image,64.0)
                              )),
                          SizedBox(
                            height: 50,
                            width: 50,
                            child: FloatingActionButton(
                              heroTag: "image",
                              elevation: 0,
                              child:  Icon(Icons.camera_alt_rounded, color: Colors.white),
                              backgroundColor: Theme.of(context).primaryColor,
                              onPressed: () {
                                showModalBottomSheet(
                                  builder: (BuildContext context) => Container(
                                    padding: EdgeInsets.only(
                                        top: 18.0, bottom: 18.0),
                                    color: Colors.white,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Choose Photo from :".tr,
                                          style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 18),
                                        ),
                                        FloatingActionButton(
                                            elevation: 0,
                                            tooltip: "Camera".tr,
                                            onPressed: () async {
                                              final url = await Imageutils.getImageFromCamera(context);
                                              if(url!=null){
                                                userController.image = url[0] as String;
                                                userController.setUpdateData("image", url[0] as String);
                                                userController.update();
                                                Navigator.pop(context);
                                              }
                                            },
                                            backgroundColor: Colors.amberAccent,
                                            child: Image.asset(
                                              'assets/General/camera.png',
                                              scale: 16,
                                            )),
                                        FloatingActionButton(
                                            elevation: 0,
                                            focusColor: Colors.greenAccent,
                                            tooltip: "Gallery".tr,
                                            onPressed: () async {
                                              Loadingbar.use("Updating Profile Image".tr, () async{
                                                final url = await Imageutils.getImageFromGallery(context);
                                                if(url!=null){
                                                  userController.image = url[0] as String;
                                                  userController.setUpdateData("image", url[0] as String);
                                                  userController.update();
                                                }
                                                Navigator.pop(context);
                                              });
                                            },
                                            backgroundColor: Colors.indigoAccent,
                                            child: Image.asset(
                                              'assets/General/gallery.png',
                                              scale: 16,
                                            )
                                        ),
                                      ],
                                    ),
                                  ),
                                  barrierColor: Colors.transparent,
                                  context: context,
                                );
                              
                              
                              },
                            ),
                          )
                        ],
                      ),
                      SizedBox(
                        height: 20.0,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 18.0,
                ),
                Text(
                  'Personal Information'.tr,
                  style: TextStyle(
                    fontSize: 18,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                SizedBox(
                  height: 16.0,
                ),
                TextFormField(
                  controller: userController.name,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter Name'.tr;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                      labelText: "Name".tr, border: const OutlineInputBorder()),
                  onChanged: (value) {
                    userController.setUpdateData("name", value);
                  },
                ),
                SizedBox(
                  height: 12.0,
                ),
                TextFormField(
                  controller: userController.email,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter Email'.tr;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                      labelText: "Email".tr, border: const OutlineInputBorder()),
                  onChanged: (value) {
                    userController.setUpdateData("email", value);
                  },
                ),
                SizedBox(
                  height: 12.0,
                ),
                TextFormField(
                  controller: userController.phone,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter Phone Number'.tr;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                      labelText: "Phone".tr, border: const OutlineInputBorder()),
                  onChanged: (value) {
                    userController.setUpdateData("phone", value);
                  },
                ),
                SizedBox(
                  height: 20.0,
                ),
                Text(
                  'Address Details'.tr,
                  style: TextStyle(
                    fontSize: 18,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                SizedBox(
                  height: 16.0,
                ),
                TextFormField(
                  controller: userController.adline1,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter Address Line 1'.tr;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                      labelText: "Address Line 1".tr, border: const OutlineInputBorder()),
                  onChanged: (value) {
                    userController.setUpdateData("adline1", value);
                  },
                ),
                SizedBox(
                  height: 12.0,
                ),
                TextFormField(
                  controller: userController.adline2,
                  decoration: InputDecoration(
                      labelText: "Address Line 2".tr, border: const OutlineInputBorder()),
                  onChanged: (value) {
                    userController.setUpdateData("adline2", value);
                  },
                ),
                SizedBox(
                  height: 12.0,
                ),
                TextFormField(
                  controller: userController.city,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter City'.tr;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                      labelText: "City".tr, border: const OutlineInputBorder()),
                  onChanged: (value) {
                    userController.setUpdateData("city", value);
                  },
                ),
                SizedBox(
                  height: 12.0,
                ),


                                            TextFormField(
                              controller: userController.pincode,

                              
                              maxLength: 6,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter Pincode'.tr;
                                }
                                return null;
                              },
                              decoration: InputDecoration(

                                // suffix: 
                                // pincodeSearching ?
                                // SizedBox(
                                //   height: 18,
                                //   width: 18,
                                //   child: CircularProgressIndicator()) : null,
                                
                                  labelText: "Pincode".tr,
                                  border: const OutlineInputBorder()),
                              keyboardType: TextInputType.number,

                              

                              onChanged: (value) async {
                                if (value.length == 6) {

                                  userController.setUpdateData("pincode", value);

                                  try {
                                    


                                    final pincodes = await searchPincode(value);

                                    print(pincodes);

                                    userController.adline2.text = pincodes.elementAt(0);

                                    userController.city.text = pincodes.elementAt(1);



                                    userController.setUpdateData("city", pincodes.elementAt(1));
                                    

                                    userController.setUpdateData("adline2", pincodes.elementAt(0));

                       
                                  } catch (e) {
                                    showToast(e as String, false);

                         
                                  }

                                }
                              },
                            ),

                // TextFormField(
                //   controller: userController.pincode,
                //   keyboardType: TextInputType.number,
                //   validator: (value) {
                //     if (value == null || value.isEmpty) {
                //       return 'Please enter pincode'.tr;
                //     }
                //     return null;
                //   },
                //   onChanged: (value) {
                //     userController.setUpdateData("pincode", value);
                //   },
                //   decoration: InputDecoration(
                //       labelText: "Pincode".tr, border: const OutlineInputBorder()),
                // ),
              ],
            ),
          ),
        ),
      )
    );
  }
}