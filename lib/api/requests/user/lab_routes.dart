

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class LabRoutes {


 static Future<APIResponse> getMotherReportCheckList(user_id) async {

    final req = await newGetRequest("/lab/mother/checklist/$user_id");

    return req;

  }


   static Future<APIResponse> markMotherReportCheckListTake(checklist_id) async {

    final req = await newPostRequest("/lab/mother/checklist/take",{
      "mother_report_id": checklist_id
    });

    return req;

  }


  static Future<APIResponse> getLabRequests(page, search,status) async {

    String q = "/lab/requests?page=$page";
    if (search != null && search.isNotEmpty) {
      q += "&search=$search";
    }

    if (status != null && status.isNotEmpty) {
      q += "&status=$status";
    }

    final req = await newGetRequest(q);

    return req;
    

  }



  static Future<APIResponse> getUserLabRequests(String userId,[String status = "all"]) async {

    String q = "/lab/requests/$userId?status=$status";


    final req = await newGetRequest(q);

    return req;
    

  }

}