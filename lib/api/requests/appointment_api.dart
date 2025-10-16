import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/response.dart';

class AppointmentApi {

  static Future<APIResponse> createAppointment(dynamic data) async {
      final req = await newPostRequest("/appointment/create",data);
      return req;
}


  static Future<APIResponse> deleteAppointment(id) async {
      final req = await newDeleteRequest("/appointment/delete/$id");
      return req;
}

    static Future<APIResponse> getCompleteReport(id) async {
    var d = await newGetRequest("/appointment/report/$id");
    return d;
  }


      static Future<APIResponse> getCompletedAppointments(userid) async {
    var d = await newGetRequest("/appointment/completed/$userid");
    return d;
  }

          static Future<APIResponse> updateAppointment(dynamic data) async {
    var d = await newPutRequest("/appointment/update", data);
    return d;
  }

}