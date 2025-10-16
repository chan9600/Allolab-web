// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:get/utils.dart';
// import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
// import 'package:savemom/Config/Colors.dart';
// import 'package:savemom/Config/global_config.dart';
// import 'package:savemom/api/requests/UserApi.dart';
// import 'package:savemom/api/requests/user/hospital_api.dart';
// import 'package:savemom/components/custom_app_bar.dart';
// import 'package:savemom/features/hospital/hospital_screen.dart';

// import 'package:savemom/model/hospital.dart';

// import 'package:savemom/model/recent_user.dart';

// class HospitalList extends StatefulWidget {
//   const HospitalList({super.key});

//   @override
//   State<HospitalList> createState() => _HospitalListState();
// }

// class _HospitalListState extends State<HospitalList> {


//   String? search;


//     late final _pagingController = PagingController<int, HospitalModel>(
//     getNextPageKey: (state) => state.lastPageIsEmpty ? null : state.nextIntPageKey,
//     fetchPage: (pageKey) => HospitalApi.getHospitalsPaginated(pageKey,search),
//   );


//     @override
//   void dispose() {
//     _pagingController.dispose();
//     super.dispose();
//   }


//   @override
//   Widget build(BuildContext context) => GestureDetector(
//     onTap: () => FocusScope.of(context).unfocus(),
//     child: Scaffold(
//       appBar: AppBar(
//         title:  Text("Hospital List".tr),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//                 TextField(
                
//                 decoration: InputDecoration(
//                   contentPadding: EdgeInsets.all(0),
//                   enabledBorder: OutlineInputBorder(
//                     borderSide: BorderSide(color: Colors.black, width: 1.0),
//                   ),
//                   prefixIcon: Icon(Icons.search_rounded),
//                   labelText: 'Search User By Name'.tr,
//                 ),
//                 onChanged: (value) {
//                   setState(() {
//                     search = value;
//                     _pagingController.refresh();
//                   });
//                 },
//               ),
//             Expanded(
//               child: PagingListener(
//                 controller: _pagingController,
//                 builder: (context, state, fetchNextPage) => PagedListView<int, HospitalModel>(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//                   state: state,
//                   fetchNextPage: fetchNextPage,
//                   builderDelegate: PagedChildBuilderDelegate(
//                     itemBuilder: (context, data, index) => 
//                     ListTile(
    
//                       onTap: () => Get.to(()=> HospitalScreen(hospital: data)),
    
//                       contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      
//                       leading: 
//                       renderUserImage(data.logoImage,null)
//                       ,
//                       title: Text(data.name.tr),
//                       subtitle:Text("Mobile No :"+ data.contact.tr),
                    
//                       trailing: Icon(
//                       Icons.arrow_right_outlined,
//                       color: getPrimaryColor(context),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );


        
// }


