import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class SelfScreeningApi {

      static Future<APIResponse> getAppointmentSelfScreeningData(String appointmentID) async {
    var req = await newGetRequest("/selfscreening/appointment/${appointmentID.toString()}");

    return req;
  }


    static Future<APIResponse> getHistory(userid,int page, int count) async {
    var req = await newGetRequest("/selfscreening/get?userid=${userid.toString()}");
    return req;
  }


      static Future<APIResponse> createSelfScreening(data) async {
    var req = await newPostRequest("/selfscreening/add", data);

    return req;
  }
}