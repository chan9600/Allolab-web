import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/main_controller.dart';

class EditProfileController extends GetxController {
  final name = TextEditingController();
  final adline1 = TextEditingController();
  final adline2 = TextEditingController();
  String? image = null;
  final phone = TextEditingController();
  final email = TextEditingController();
  final city = TextEditingController();
  final pincode = TextEditingController();

    Map<String, dynamic> updateData = {

  };


  void setUpdateData(String key, dynamic value) {
      updateData[key] = value;
      update();
  }

  @override
  void onInit() {
    super.onInit();
    loadProfileData();
  }

  Future<void> loadProfileData() async {
    // final response = await Userapi.getMe();
    // if (response.success && response.item != null) {
    //   final data = response.item as Map<String, dynamic>;
    //   name.text = data['name'] ?? '';
    //   adline1.text = data['adline1'] ?? '';
    //   adline2.text = data['adline2'] ?? '';
    //   image = data['image'];
    //   phone.text = data['phone'] ?? '';
    //   email.text = data['email'] ?? '';
    //   city.text = data['city'] ?? '';
    //   pincode.text = data['pincode'] ?? '';
    // } else {

    // }

    final controller = Get.put(MainController());

    name.text = controller.name.text;
    adline1.text = controller.adline1.text;
    adline2.text = controller.adline2.text;
    image = controller.image;
    phone.text = controller.phone.text;
    email.text = controller.email.text;
    city.text = controller.city.text;
    pincode.text = controller.pincode.text;

    update();
  }


  void updateProfile() async {
  Map<String, dynamic> profileData = {
    'name': name.text.trim(),
    'adline1': adline1.text.trim(),
    'adline2': adline2.text.trim(),
    'image': image,
    'phone': phone.text.trim(),
    'email': email.text.trim(),
    'city': city.text.trim(),
    'pincode': pincode.text.trim(),
  };

  // print('Updated Profile Data: ${profileData}');

  final d = await Userapi.updateUser(profileData);


  if(d.success){

    Get.back();


    await Get.find<MainController>().loadProfileData();

  }

  

  showToast(d.detail.tr, d.success);

}







  @override
  void onClose() {
    // Dispose controllers when no longer needed
    name.dispose();
    adline1.dispose();
    adline2.dispose();
    phone.dispose();
    email.dispose();
    city.dispose();
    pincode.dispose();
    super.onClose();
  }
}


