import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/features/users/add_user.dart';
import 'package:savemom/features/users/detail/user_detail.dart';
import 'package:savemom/features/users/qr_user_finder.dart';
import 'package:savemom/model/recent_user.dart';

class UserActions extends StatefulWidget {
  UserActions({super.key});

  @override
  State<UserActions> createState() => _UserActionsState();
}

class _UserActionsState extends State<UserActions> {
  TextEditingController phone = TextEditingController();
  List<UserModel> filterPeopleListWithPhoneNumber = [];

  late final _pagingController = PagingController<int, UserModel>(
    getNextPageKey: (state) =>
        state.lastPageIsEmpty ? null : state.nextIntPageKey,
    fetchPage: (pageKey) {
      if (phone.text.length == 10) {
        return Userapi.listUsersPaginated(pageKey, phone.text);
      }
      return [];
    },
  );

  bool isLoading = false;

  UserModel? user;

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  void _openQRScanner() {
    Get.to(() => QrUserFinder(), transition: Transition.rightToLeft);
  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      endDrawer: Drawer(shape: RoundedRectangleBorder(),child:  AddUser(),),
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 20),
              _buildSearchCard(context),
              // SizedBox(height: 20),
              // _buildQRCodeSearchCard(context),
              SizedBox(height: 20),
              _buildQRCodeSearchCard(context),
              Builder(
                builder: (context) {
                  return _buildAddUserCard(context, width);
                }
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchCard(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        splashColor: getPrimaryColor(context),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset("assets/book.png", scale: 4),
                  SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width / 2,
                          child: Text(
                            "Search with Phone Number".tr,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 22,
                            ),
                            softWrap: true,
                          ),
                        ),
                        SizedBox(height: 4),
                        Container(
                          width: MediaQuery.of(context).size.width / 2,
                          child: TextFormField(
                            controller: phone,
                            maxLength: 10,
                            decoration: InputDecoration(
                              labelText: "Enter Phone Number".tr,
                              border: const UnderlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter Phone Number'.tr;
                              }
                              return null;
                            },
                            onChanged: (value) async {
                              if (value.length == 10) {
                                isLoading = true;

                                setState(() {});

                                final req = await Userapi.getUserByPhone(value);

                                if (req.success) {
                                  user = UserModel.fromJson(req.item);
                                  print(user);
                                }

                                isLoading = false;

                                setState(() {});
                              }
                            },
                          ),
                        ),
                        SizedBox(height: 4),
                      ],
                    ),
                  ),
                ],
              ),

              if (isLoading) CircularProgressIndicator(),

              if (user != null)
                ListTile(
                  onTap: () {
                    Get.to(() => UserDetail(
                        id: user!.id,
                        name: user!.name,
                        image: user!.image,
                        phone: user!.phone,
                        user: user!));
                  },
                  title: Text(user!.name),
                  subtitle: Text(user?.phone ?? "----"),
                  leading: renderUserImage(user!.image, 20),
                ),

              // if(filterPeopleListWithPhoneNumber.isNotEmpty)
              // SizedBox(height: 200,
              // child: ListView.builder(

              //   itemCount: filterPeopleListWithPhoneNumber.length,
              //   itemBuilder: (context, index) {
              //     return ListTile(
              //       leading: renderUserImage(filterPeopleListWithPhoneNumber[index].image, 20),
              //       title: Text(filterPeopleListWithPhoneNumber[index].name),
              //       subtitle: Text(filterPeopleListWithPhoneNumber[index].phone),
              //       onTap: () {
              //         // Handle user selection
              //       },
              //     );
              //   },
              // )
              // ),

              // Container(
              //   height: 100,
              //   child: PagingListener(
              //                 controller: _pagingController,
              //                 builder: (context, state, fetchNextPage) => PagedListView<int, UserModel>(
              //   state: state,
              //   fetchNextPage: fetchNextPage,
              //   builderDelegate: PagedChildBuilderDelegate(
              //     itemBuilder: (context, data, index) =>
              //     ListTile(
              //       contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              //       onTap: () => Get.to(()=> UserDetail(id: data.id, name: data.name, image: data.image, phone: data.phone, user: data,)),
              //       leading:
              //       renderUserImage(data.image,null)
              //       ,
              //       title: Text(data.name),
              //       subtitle:Text("Mobile No :"+ data.phone),

              //       trailing: Icon(
              //       Icons.arrow_right_outlined,
              //       color: getPrimaryColor(context),
              //       ),
              //     ),
              //   ),
              //                 ),
              //               ),
              // )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQRCodeSearchCard(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        splashColor: getPrimaryColor(context),
        onTap: () => _openQRScanner(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(
                Icons.qr_code_scanner,
                size: 48,
                color: getPrimaryColor(context),
              ),
              SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Search with QR Code".tr,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 22,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Scan QR Code to Find User".tr,
                      style: TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_right_outlined,
                color: getPrimaryColor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddUserCard(BuildContext context, double width) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        splashColor: getPrimaryColor(context),
        onTap: width < 600
            ? () => Get.to(() => AddUser(), transition: Transition.rightToLeft)
            : () {
                Scaffold.of(context).openEndDrawer();
              },
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Image.asset("assets/examination.png", scale: 4),
              SizedBox(width: 18),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Add New User".tr,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 22,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Add Patient to Start Screening".tr,
                      style: TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
