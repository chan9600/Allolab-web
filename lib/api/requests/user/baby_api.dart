

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class BabyApi {

    static Future<APIResponse> getUserBirthRecords(String user_id) async {

      final req = await newGetRequest("/baby/$user_id/birth_records");

      return req;

    }

    static Future<APIResponse> getBabyMileStones(String record_id) async {

      final req = await newGetRequest("/baby/milestones/${record_id}");

      return req;

    }


        static Future<APIResponse> createBabyUser(data) async {

      final req = await newPostRequest("/baby/createbaby/mother", data);

      return req;

    }


    static Future<APIResponse> markMilestoneCompleted( int id, String completedDate) async {
      final data = {
        'id': id,
        'completedDate': completedDate,
      };
      final req = await newPutRequest("/baby/milestones/complete", data);
      return req;
    }




   


}
