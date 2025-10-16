
import 'package:flutter/widgets.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:io';

import 'package:savemom/services/firebase.dart';
class Imageutils {


  static final picker = ImagePicker();


  static Future<List<Object>?> getImageFromCamera(BuildContext context)async {

    final pickedFile =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 20);
    if (pickedFile != null) {
     final image = File(pickedFile.path);
     Navigator.pop(context);

    String url =  await OurFirebase.uploadImageToFirebase("${DateTime.now().toIso8601String()}.jpg", image);
    
      Fluttertoast.showToast(
          msg: "Image Uploaded Successfully".tr,);
          return [url,image];
    } else {
      print('No image selected.');
            Fluttertoast.showToast(
          msg: "No Image Selected");
          return null;
    }

  }



    static Future<List<Object>?> getImageFromGallery(BuildContext context) async {

    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 20,
    );
    if (pickedFile != null) {
      Navigator.pop(context);
      final image = File(pickedFile.path);

      String url =  await OurFirebase.uploadImageToFirebase("${DateTime.now().toIso8601String()}.jpg",image);

      Fluttertoast.showToast(
          msg: "Image Uploaded Successfully");

          return [url,image];
    } else {
      print('No image selected.');
            Fluttertoast.showToast(
          msg: "No Image Selected");

          return null;
    }


  }


      static Future<List<Object>?> getVideoFromGallery() async {

    final pickedFile = await picker.pickVideo(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {

      final image = File(pickedFile.path);

      String url =  await OurFirebase.uploadImageToFirebase("${DateTime.now().toIso8601String()}.jpg",image);

      Fluttertoast.showToast(
          msg: "Image Uploaded Successfully");

          return [url,image];
    } else {
      print('No image selected.');
            Fluttertoast.showToast(
          msg: "No Image Selected");

          return null;
    }


  }


}

