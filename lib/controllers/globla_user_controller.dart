

import 'dart:convert';


import 'package:get/get.dart';
import 'package:savemom/features/users/recently_added_users.dart';
import 'package:savemom/model/recent_user.dart';

class GlobalUserController extends GetxController {

  late UserModel user;


  String? id;
  String? phone ;

  String? name;

  String? profile_pic;


  void setUser(String uid,){
    id = uid;
    update();
  }



}