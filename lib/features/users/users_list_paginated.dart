import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/custom_app_bar.dart';
import 'package:savemom/features/user/user_lab_requests/user_lab_request.dart';
import 'package:savemom/features/users/detail/user_detail.dart';
import 'package:savemom/model/recent_user.dart';

class UsersListPaginated extends StatefulWidget {
  const UsersListPaginated({super.key});

  @override
  State<UsersListPaginated> createState() => _UsersListState();
}

class _UsersListState extends State<UsersListPaginated> {


  String? search;


    late final _pagingController = PagingController<int, UserModel>(
    getNextPageKey: (state) => state.lastPageIsEmpty ? null : state.nextIntPageKey,
    fetchPage: (pageKey) => Userapi.listUsersPaginated(pageKey,search),
  );


    @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) => Scaffold(
    appBar:CustomAppBar("User List".tr, context),
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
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
                setState(() {
                  search = value;
                  _pagingController.refresh();
                });
              },
            ),
          Expanded(
            child: PagingListener(
              controller: _pagingController,
              builder: (context, state, fetchNextPage) => PagedListView<int, UserModel>(
                state: state,
                fetchNextPage: fetchNextPage,
                builderDelegate: PagedChildBuilderDelegate(
                  itemBuilder: (context, data, index) => 
                  ListTile(
                    contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    onTap: () => Get.to(()=> UserDetail(id: data.id, name: data.name, image: data.image, phone: data.phone, user: data,)),
                    // onTap: () => Get.to(()=> UserLabRequest(user: data)),
                    
                    leading: 
                    renderUserImage(data.image,null)
                    ,
                    title: Text(data.name),
                    subtitle:Text("Mobile No :".tr+ data.phone),
                  
                    trailing: Icon(
                    Icons.arrow_right_outlined,
                    color: getPrimaryColor(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );


        
}


