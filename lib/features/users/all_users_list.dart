import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/features/users/detail/user_detail.dart';
import 'package:savemom/features/users/recently_added_users.dart';
import 'package:savemom/model/recent_user.dart';

class AllUsersList extends StatefulWidget {

  final List<UserModel> items;

  const AllUsersList({super.key , required this.items});

  @override
  State<AllUsersList> createState() => _RecentlyAddedUsersState();
}

class _RecentlyAddedUsersState extends State<AllUsersList> {





  @override
  Widget build(BuildContext context) {
    // return Container();

   return 
   ListView.builder(
          itemCount: widget.items.length,
          shrinkWrap: true,
          
          itemBuilder:(context, index) {

        final data = widget.items[index];

        return ListTile(
          contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          onTap: () => Get.to(()=> UserDetail(id: data.id, name: data.name, image: data.image, phone: data.phone, user: data,)),
          leading: 
          renderUserImage(data.image,null)
          ,
          title: Text(data.name),
          subtitle:Text("Mobile No :".tr+ data.phone),
        
          trailing: Icon(
          Icons.arrow_right_outlined,
          color: getPrimaryColor(context),
          ),
        );
          },);

  }
}