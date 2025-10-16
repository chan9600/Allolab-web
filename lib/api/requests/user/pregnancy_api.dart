

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class PregnancyApi {

  static Future<APIResponse> getPregnancyRecords(String userId) async {

    final res = await newGetRequest("/pregnancy/records/$userId");

    return res;
  }


    static Future<APIResponse> createPregnancyRecord(data) async {

    final res = await newPostRequest("/pregnancy/records/create", data);

    return res;
  }



      static Future<APIResponse> updatePregnancyRecord(data) async {

    final res = await newPutRequest("/pregnancy/records/update", data);

    return res;
  }

        static Future<APIResponse> deletePregnancyRecord(String id) async {

    final res = await newDeleteRequest("/pregnancy/records/delete/$id");

    return res;
  }


      static Future<APIResponse> createBirthRecord(data) async {

    final res = await newPostRequest("/baby/birthrecord/create", data);

    return res;
  }


      static Future<APIResponse> editBirthRecord(data) async {

    final res = await newPutRequest("/baby/birthrecord/update", data);

    return res;
  }

          static Future<APIResponse> deleteBirthRecord(String id) async {

    final res = await newDeleteRequest("/baby/birthrecord/delete/$id");

    return res;
  }


        static Future<APIResponse> listBirthRecords() async {

    final res = await newGetRequest("/baby/birthrecord/created");

    return res;
  }


            static Future<APIResponse> getBirthRecords(user_id) async {

    final res = await newGetRequest("/baby/birthrecord/user/$user_id");

    return res;
  }


    static Future<APIResponse> getAncCalendar(String userId) async {
    final res = await newGetRequest("/pregnancy/getcheckupdates?user_id=$userId");
    print(res.items);
    return res;

  }

  
}