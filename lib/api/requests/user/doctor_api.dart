

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class DoctorApi {


  static Future<APIResponse> getDoctorsByHospital(String? hospitalId) async {
    

    final req = await newGetRequest("/doctor/hospital/$hospitalId");

    return req;

  }

  static Future<APIResponse> getDoctorTimeSlots(String doctorID,DateTime date) async {
    
    final req = await newPostRequest("/doctor/gettimeslots",{
      "doctorId": doctorID,
      "date": date.toIso8601String()
    });

    return req;

  }



      static Future<APIResponse> getDoctorsPaginated(String? hospitalId, page,search) async {
    String query = "/doctor/hospital/paginated/$hospitalId?page=$page";

    if(search!=null){
      query += "&search=$search";
    }

    final req = await newGetRequest(query);

    return req;

  }

}