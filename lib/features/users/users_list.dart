import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/custom_app_bar.dart';
import 'package:savemom/features/users/all_users_list.dart';
import 'package:savemom/features/users/controller/users_state.dart';
import 'package:savemom/features/users/recently_added_users.dart';
import 'package:savemom/model/recent_user.dart';

// class UsersList extends StatefulWidget {
//   const UsersList({super.key});

//   @override
//   State<UsersList> createState() => _UsersListState();
// }

// class _UsersListState extends State<UsersList> {


//         List<UserModel> allUsers = [];

//       List<UserModel> listOfUsers = [];
//       bool loading = true;
//     @override
//     void initState() {
//       super.initState();

//       Userapi.listAllUsers().then((val){

//         List<UserModel> data = [];


//         val.items.forEach((v){
//           data.add(UserModel.fromJson(v));
//         });

//         if(val.success){

//           listOfUsers = data;

//           allUsers = data;

//         setState(() {
//           loading = false;
//         });

//         }

//       }).catchError((e){

//         print(e);
//         setState(() {
//           loading = false;
//         });
//       });


//     }

//     String _searchQuery = '';

//       List<UserModel> _filterPatients(List<UserModel> items) {
//     if (_searchQuery.isEmpty) {
//       return items;
//     }
//     return items.where((patient) =>
//         patient.name.toString().toLowerCase().contains(_searchQuery.toLowerCase())).toList();
//   }


//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(

//       appBar: CustomAppBar("User List".tr,context),

//       body: Padding(
//         padding: const EdgeInsets.all(16),
        
//         child: Column(
//           children: [

//                       TextField(
//               decoration: InputDecoration(
//                 contentPadding: EdgeInsets.all(0),
//                 enabledBorder: OutlineInputBorder(
//                   borderSide: BorderSide(color: Colors.black, width: 1.0),
//                 ),
//                 prefixIcon: Icon(Icons.search_rounded),
//                 labelText: 'Search User By Name'.tr,
//               ),
//               onChanged: (value) {

//                   setState(() {
//                   _searchQuery = value;
//                   listOfUsers = _filterPatients(allUsers);
//                 });


//               },
//             ),

//             SizedBox(height: 8,),
//             Expanded(child: 
//                loading ? Center(child: CircularProgressIndicator(),) :
//             AllUsersList( items:listOfUsers))

//           ],
//         ),
        
//         ),


//     );
//   }
// }



class UsersList extends StatelessWidget {
  const UsersList({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    final UsersState controller = Get.put(UsersState());

    return Scaffold(
      appBar: CustomAppBar("User List".tr, context),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search TextField
            TextField(
              decoration: InputDecoration(
                contentPadding: EdgeInsets.all(0),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black, width: 1.0),
                ),
                prefixIcon: Icon(Icons.search_rounded),
                labelText: 'Search User By Name'.tr,
              ),
              onChanged: (value) {
                controller.filterUsers(value);
              },
            ),
            
            SizedBox(height: 8),
            
            // Users List
            GetBuilder<UsersState>(builder:
            (controller) {

                 if (controller.loading.value) {
                  return Center(child: CircularProgressIndicator());
                }
                
                return Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      controller.refreshUsers();
                    },
                    child: AllUsersList(items: controller.filteredUsers),
                  ),
                );
              
            },),
          ],
        ),
      ),
    );
  }
}