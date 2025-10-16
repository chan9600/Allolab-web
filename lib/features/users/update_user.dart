import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';
import 'package:savemom/features/users/controller/users_state.dart';
import 'package:savemom/features/users/recently_added_users.dart';
import 'package:savemom/model/recent_user.dart';
import 'package:savemom/utils/image_utils.dart';
import 'package:savemom/utils/pincode.dart';

class UpdateUser extends StatefulWidget {
  final String userId;
  UserModel user;

  UpdateUser({Key? key, required this.userId, required this.user}) : super(key: key);

  @override
  State<UpdateUser> createState() => _UpdateUserState();
}

class _UpdateUserState extends State<UpdateUser> {
  bool loading = true;
  bool online = false;

  // Form controllers for database fields
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final adline1Controller = TextEditingController(); // Door No
  final adline2Controller = TextEditingController(); // Street Name
  final cityController = TextEditingController();
  final pincodeController = TextEditingController();
  String? imageUrl; // For storing image URL

  Signupcontroller controller = Get.put(Signupcontroller());

  final _formKey = GlobalKey<FormState>();

  Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true; // Internet available
      }
    } on SocketException catch (_) {
      return false; // No internet access
    }
    return false;
  }

  void checkOnline() async {
    bool check = await hasInternet();
    setState(() {
      online = check;
    });

    controller.online = check;
    controller.update();
  }

  // Fetch user data
  Future<void> fetchUserData() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await Userapi.getUser(widget.userId);
      
      if (response.success) {
        final userData = response.item;
        
        // Populate text controllers with existing data
        nameController.text = userData['name'] ?? '';
        emailController.text = userData['email'] ?? '';
        phoneController.text = userData['phone'] ?? '';
        adline1Controller.text = userData['adline1'] ?? '';
        adline2Controller.text = userData['adline2'] ?? '';
        cityController.text = userData['city'] ?? '';
        pincodeController.text = userData['pincode'] ?? '';
        

        if (userData['image'] != null) {
          setState(() {
            imageUrl = userData['image'];
          });
        }
      } else {
        showToast('Failed to load user data'.tr, false);
        Get.back(); 
      }
    } catch (e) {
      showToast('Error loading user data: $e'.tr, false);
      Get.back();
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  // Update user data
  void updateUserData() async {
    // Format data according to DB schema
    final userData = {
      'id': widget.userId,
      'name': nameController.text,
      'adline1': adline1Controller.text,
      'adline2': adline2Controller.text,
      'image': imageUrl,
      'phone': phoneController.text,
      'email': emailController.text,
      'city': cityController.text,
      'pincode': pincodeController.text,
    };

    final req = await Userapi.updateUser(userData);

    if (req.success) {
      widget.user.name = nameController.text;
      widget.user.image = imageUrl;
      widget.user.phone = phoneController.text;

      Get.find<UsersState>().update();

      // Get.find<UsersState>().updateUser(widget.userId, 
      // widget.user.name, widget.user.phone,
      // widget.user.image
      // );

      Get.back();
    }

    showToast(req.detail.tr, req.success);
  }

  @override
  void initState() {
    super.initState();
    checkOnline();
    fetchUserData();
  }

  @override
  void dispose() {
    // Dispose controllers
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    adline1Controller.dispose();
    adline2Controller.dispose();
    cityController.dispose();
    pincodeController.dispose();
    super.dispose();
  }

  // Method to show bottom sheet for image selection
  void _showImagePickerOptions() {
    showModalBottomSheet(
      builder: (BuildContext context) => Container(
        padding: EdgeInsets.only(top: 18.0, bottom: 18.0),
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Choose Photo from:".tr,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            FloatingActionButton(
              elevation: 0,
              tooltip: "Camera".tr,
              onPressed: () async {
                final url = await Imageutils.getImageFromCamera(context);
                if(url != null){
                  imageUrl = url[0] as String;
                  setState(() {});
                  Navigator.pop(context);
                }
              },
              backgroundColor: Colors.amberAccent,
              child: Image.asset(
                'assets/General/camera.png',
                scale: 16,
              ),
            ),
            FloatingActionButton(
              elevation: 0,
              focusColor: Colors.greenAccent,
              tooltip: "Gallery".tr,
              onPressed: () async {
                Loadingbar.use("Uploading".tr, () async{
                  final url = await Imageutils.getImageFromGallery(context);
                  if(url != null){
                    imageUrl = url[0] as String;
                    setState(() {});
                  }
                  Navigator.pop(context);
                });
              },
              backgroundColor: Colors.indigoAccent,
              child: Image.asset(
                'assets/General/gallery.png',
                scale: 16,
              ),
            ),
          ],
        ),
      ),
      barrierColor: Colors.transparent,
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Update User".tr),
        actions: [
          IconButton(onPressed: () async {

       if (_formKey.currentState!.validate()) {
          updateUserData();
        }
          }, icon: Icon(Icons.check))
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(
                backgroundColor: Colors.transparent,
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Image Section
                    Center(
                      child: Column(
                        children: [
                          Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.rotationY(pi),
                            child: GetBuilder<Signupcontroller>(
                              builder: (controller) => imageUrl == null || imageUrl!.isEmpty
                                  ? const CircleAvatar(
                                      backgroundColor: Colors.transparent,
                                      backgroundImage: AssetImage("assets/user.png"),
                                      radius: 58,
                                    )
                                  : CircleAvatar(
                                      backgroundColor: Colors.transparent,
                                      backgroundImage: CachedNetworkImageProvider(imageUrl!),
                                      radius: 58,
                                    ),
                            ),
                          ),
                          SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _showImagePickerOptions,
                            child: Text("Update Image".tr),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 24),
                    
                    // Personal Information Section
                    Text(
                      "Personal Information".tr,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16),
                    
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Name".tr,
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter name'.tr;
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    
                    TextFormField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: "EmailID".tr,
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value!.isNotEmpty && value.isEmail) {
                          return null;
                        }
                        return "Enter a valid email id!";
                      },
                      keyboardType: TextInputType.emailAddress,
                    ),
                    SizedBox(height: 16),
                    
                    TextFormField(
                      controller: phoneController,
                      maxLength: 10,
                      decoration: InputDecoration(
                        labelText: "Phone Number".tr,
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter phone number'.tr;
                        }
                        return null;
                      },
                    ),
                    
                    SizedBox(height: 24),
                    
                    // Address Section
                    Text(
                      "Address Information".tr,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16),
                    
                    TextFormField(
                      controller: adline1Controller,
                      decoration: InputDecoration(
                        labelText: "Door No / Address Line 1".tr,
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.text,
                      maxLines: 1,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter Door No'.tr;
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    
                    TextFormField(
                      controller: adline2Controller,
                      decoration: InputDecoration(
                        labelText: "Street Name / Address Line 2".tr,
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.text,
                      maxLines: 1,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter Street Name'.tr;
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    
                    TextFormField(
                      controller: cityController,
                      decoration: InputDecoration(
                        labelText: "City".tr,
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter City'.tr;
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    
                    // TextFormField(
                    //   controller: pincodeController,
                    //   maxLength: 6,
                    //   decoration: InputDecoration(
                    //     labelText: "Pincode".tr,
                    //     border: OutlineInputBorder(),
                    //   ),
                    //   keyboardType: TextInputType.number,
                    //   validator: (value) {
                    //     if (value == null || value.isEmpty) {
                    //       return 'Enter Pincode'.tr;
                    //     }
                    //     return null;
                    //   },
                    //   onChanged: (value) async {
                    //     if (!online) {
                    //       return;
                    //     }

                    //     if (value.length == 6) {
                    //       // Optional: Add pincode lookup functionality
                    //       // controller.searchPincode();
                    //     }
                    //   },
                    // ),

                                                                TextFormField(
                              controller: pincodeController,

                              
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

                                  

                                  try {
                                    


                                    final pincodes = await searchPincode(value);

                                    print(pincodes);

                                    adline2Controller.text = pincodes.elementAt(0);

                                   cityController.text = pincodes.elementAt(1);
                       
                                  } catch (e) {
                                    showToast(e as String, false);

                         
                                  }

                                }
                              },
                            ),
                    
                    SizedBox(height: 32),
                    
                    // Update Button
                    // Center(
                    //   child: ElevatedButton(
                    //     style: ElevatedButton.styleFrom(
                    //       padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    //       textStyle: TextStyle(fontSize: 16),
                    //     ),
                    //     onPressed: () {
                    //       if (_formKey.currentState!.validate()) {
                    //         updateUserData();
                    //       }
                    //     },
                    //     child: Text("UPDATE".tr),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
    );
  }
}