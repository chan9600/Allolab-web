

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/model/hospital.dart';

class HospitalApi {


 static Future<APIResponse> getHospitals() async {

    final req = await newGetRequest("/hospital/get");

    return req;

  }
  static Future<APIResponse> getMyHopital() async {

    final req = await newGetRequest("/hospital/getmyhospital");

    return req;

  }

            static Future<List<HospitalModel>> getHospitalsPaginated(page,search,[limit])async{
          // "/user/list_all_users"
        String url = "/hospital/get?page=$page";

        if(search!=null){
          url+="&search=$search";
        }

        if(limit!=null){
          url+="&limit=$limit";
        }

    var req = await newGetRequest(url);
    if(!req.success) return [];

            List<HospitalModel> data = [];
        req.items.forEach((v) {
          data.add(HospitalModel.fromJson(v));
        });
    return data;
  }


}