


import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class HospitalApi {


    static Future<APIResponse> getCompletedAppointments(String id) async {
      final req = await newGetRequest("/appointment/getallappointments?patient_id=$id");

      return req; 
      }


        static Future<APIResponse> getScheduledAppointments(id) async {

      final req = await newGetRequest("/appointment/getpendingappointments/$id");
      print("----------------------------");
      print(req.items);
      return req;
}






}