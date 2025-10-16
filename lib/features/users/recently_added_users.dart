import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/skeleton/user_list_skeleton.dart';
import 'package:savemom/features/users/controller/users_state.dart';
import 'package:savemom/features/users/detail/user_detail.dart';
import 'package:savemom/model/recent_user.dart';

// class RecentlyAddedUsers extends StatelessWidget {
//   const RecentlyAddedUsers({super.key});

//   @override
//   Widget build(BuildContext context) {

//     // return Container();

//     return FutureBuilder(
//       future: Userapi.getRecentlyAdded(),
      
//       builder: (context, snapshot) {
//           if(snapshot.hasData && snapshot.data!.success){
//         return ListView.builder(

//           itemCount: snapshot.data?.items.length,
//           shrinkWrap: true,
          
//           itemBuilder:(context, index) {

//         final item = snapshot.data?.items[index];
        

//         final data = UserModel
//         .fromJson(item);

//         return ListTile(
//           onTap: (){
//             Get.to(()=>UserDetail(id: data.id, name: data.name, image: data.image, phone: data.phone, user: data,));
//           },
//           leading: renderUserImage(data.image,18),

//           title: Text(data.name),
//           subtitle: Text("Mobile No :"+ data.phone),
        
//           trailing: Icon(
//           Icons.arrow_right_outlined,
//           color: getPrimaryColor(context),
//           ),
//         );
//           },);
//           }else {
//             return Center(child: CircularProgressIndicator());
//           }
//       },
//     );
//   }
// }

class RecentlyAddedUsers extends StatelessWidget {
  RecentlyAddedUsers({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UsersState>(
  
      builder: (controller) {
        if (controller.loading.value) {
          return UserListSkeleton();
        }

        if (controller.allUsers.isEmpty) {
          return Center(
            child: Text(
              'No recent users found'.tr,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          );
        }

        return ListView.builder(
          itemCount: controller.allUsers.length,
          shrinkWrap: true,
          itemBuilder: (context, index) {
            final data = controller.allUsers[index];

            return ListTile(
              onTap: () {
                Get.to(() => UserDetail(
                  id: data.id,
                  name: data.name,
                  image: data.image,
                  phone: data.phone,
                  user: data,
                ));
              },
              leading: renderUserImage(data.image, 18),
              title: Text(data.name),
              subtitle: Text("Mobile No:".tr+data.phone),
              trailing: Icon(Icons.arrow_right_outlined, color: getPrimaryColor(context)),
            );
          },
        );
      },
    );
  }
}