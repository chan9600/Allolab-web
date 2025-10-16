import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/components/custom_app_bar.dart';

import 'package:savemom/api/requests/user/lab_routes.dart';
import 'package:savemom/components/skeleton/user_list_skeleton.dart';
import 'package:savemom/features/user/Report/LoadReportByID.dart';
import 'package:savemom/features/user/Report/add_report.dart';
import 'package:savemom/features/users/detail/user_detail.dart';

import 'dart:async';

import 'package:savemom/model/lab_request_model.dart';
import 'package:savemom/model/recent_user.dart';

class LabRequestsPage extends StatefulWidget {
  const LabRequestsPage({super.key});

  @override
  State<LabRequestsPage> createState() => _LabRequestsPageState();
}

class _LabRequestsPageState extends State<LabRequestsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';
  List<LabRequestModel> _requests = [];
  bool _loading = true;
  String? _error;
  Widget selectPageView=SizedBox();
  late final _pagingController = PagingController<int, LabRequestModel>(
    getNextPageKey: (state) =>
        state.lastPageIsEmpty ? null : state.nextIntPageKey,
    fetchPage: (pageKey) =>
        fetchLabRequests(pageKey, search: _searchText, status: selectedStatus),
  );

  @override
  void initState() {
    super.initState();
    fetchLabRequests(1);
  }

  Future<List<LabRequestModel>> fetchLabRequests(int page,
      {String? search, String? status}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await LabRoutes.getLabRequests(page, search, status);

      if (response.success) {
        final labreqs = LabRequestModel.fromJsonList(response.items);
        setState(() {
          _loading = false;
        });

        return labreqs;
      } else {
        setState(() {
          _error = response.detail;
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }

    return [];
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  List<String> statusList = ["All", "Pending", "Completed"];
  String selectedStatus = "Pending";

  List<LabRequestModel> get _filteredRequests => _requests;

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      endDrawer: Drawer(shape: RoundedRectangleBorder(),child: selectPageView,),
      appBar: width < 600 ? CustomAppBar("Lab Requests".tr, context) : null,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Text("Status:".tr,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.teal[800],
                          fontSize: 15)),
                  Spacer(),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedStatus,
                      items: statusList.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value.tr,
                              style: TextStyle(fontWeight: FontWeight.w500)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedStatus = value;
                          });
                          // Make API call for selected status
                          _pagingController.refresh();
                        }
                      },
                      borderRadius: BorderRadius.circular(10),
                      style: TextStyle(
                          color: Colors.teal[900], fontWeight: FontWeight.w500),
                      dropdownColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Expanded(
              child: PagingListener(
                controller: _pagingController,
                builder: (context, state, fetchNextPage) => PagedListView<int,
                        LabRequestModel>(
                    state: state,
                    fetchNextPage: fetchNextPage,
                    builderDelegate: PagedChildBuilderDelegate(
                        firstPageProgressIndicatorBuilder: (context) =>
                            SizedBox(
                                height: Get.height, child: UserListSkeleton()),
                        itemBuilder: (context, data, index) => Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Builder(
                                builder: (context) {
                                  return InkWell(
                                    onTap:width<600? () async {
                                      if (data.reportID != null) {
                                        Get.to(
                                            () =>
                                                Loadreportbyid(id: data.reportID!),
                                            transition:
                                                Transition.rightToLeftWithFade);
                                  
                                        return;
                                      }
                                      await Get.to(
                                          () => AddReport(
                                                labrequest: data,
                                                userId: data.user!.id,
                                              ),
                                          transition:
                                              Transition.rightToLeftWithFade);
                                      _pagingController.refresh();
                                    }:(){
                                  
                                      Scaffold.of(context).openEndDrawer();
                                  
                                      if (data.reportID != null){
                                  
                                        setState(() {
                                          selectPageView=Loadreportbyid(id: data.reportID!);
                                        });
                                        
                                  
                                      }else{
                                         setState(() {
                                          selectPageView= AddReport(
                                                labrequest: data,
                                                userId: data.user!.id,
                                              );
                                        });
                                  
                                      }
                                  
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              renderUserImage(data.user?.image, 32),
                                              // CircleAvatar(
                                              //   radius: 32,
                                              //   backgroundColor: getPrimaryColor(context).withAlpha(50),
                                              //   child: Icon(Icons.person, color: getPrimaryColor(context), size: 36),
                                              // ),
                                              SizedBox(width: 20),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Icon(Icons.person_outline,
                                                            color: Colors.grey,
                                                            size: 18),
                                                        SizedBox(width: 6),
                                                        Expanded(
                                                          child: Text(
                                                            data.user?.name ??
                                                                '-------',
                                                            overflow: TextOverflow
                                                                .ellipsis,
                                                            style: TextStyle(
                                                                fontSize: 16,
                                                                fontWeight:
                                                                    FontWeight.bold,
                                                                color: Colors
                                                                    .teal[800]),
                                                          ),
                                                        ),
                                                        if ((data.status ?? '')
                                                                .toLowerCase() ==
                                                            'completed') ...[
                                                          Icon(Icons.check_circle,
                                                              color: Colors.green,
                                                              size: 20),
                                                          SizedBox(width: 6),
                                                        ],
                                                        Icon(Icons.calendar_today,
                                                            color: Colors.grey,
                                                            size: 16),
                                                        SizedBox(width: 6),
                                                        Text(
                                                          "${data.createdAt!.day.toString().padLeft(2, '0')}/${data.createdAt?.month.toString().padLeft(2, '0')}/${data.createdAt!.year}",
                                                          style: TextStyle(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight.w500,
                                                              color:
                                                                  Colors.grey[800]),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(height: 8),
                                                    Row(
                                                      children: [
                                                        Icon(Icons.science,
                                                            color: Colors.teal,
                                                            size: 18),
                                                        SizedBox(width: 6),
                                                        Text(
                                                          "Report Need".tr +
                                                              ' : ${data.name}'.tr,
                                                          style: TextStyle(
                                                              fontSize: 15,
                                                              fontWeight:
                                                                  FontWeight.w500,
                                                              color:
                                                                  Colors.teal[900]),
                                                        ),
                                                        Spacer(),
                                                        IconButton(
                                                            onPressed: () {
                                                              Get.to(() =>
                                                                  UserDetail(
                                                                      id: data
                                                                          .user!.id,
                                                                      name: data
                                                                          .user!
                                                                          .name,
                                                                      image: data
                                                                          .user!
                                                                          .image,
                                                                      phone: "----",
                                                                      user: data
                                                                          .user!));
                                                            },
                                                            icon: Icon(Icons.list))
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }
                              ),
                            ))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
