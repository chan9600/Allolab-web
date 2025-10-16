

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class ReportApi {

  
  static Future<APIResponse> getReportData(id) async {
    var d = await newGetRequest("/report/getreport?id=$id");
    return d;
  }


  static Future<APIResponse> addReport(data) async {
    var d = await newPostRequest("/report/add", data);
    return d;
  }


  static Future<APIResponse> getReports(userid) async {
    var d = await newGetRequest("/report/get?userid=$userid");
    print(d.items);
    return d;
  }

  static Future<bool> deleteReport(id) async {
    var d = await newDeleteRequest("/report/delete?id=$id");
    if (d.success) {
      return true;
    } else {
      return false;
    }
  }

  static Future<APIResponse> updateReport(data) async {
    var d = await newPostRequest("/report/update", data);
    return d;
  }



}