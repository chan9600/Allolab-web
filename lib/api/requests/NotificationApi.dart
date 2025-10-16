import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Notificationapi {



    static Future<APIResponse> getNotifications() async {

    final response = await newGetRequest("/notification/me");
    

    return response; 

  }

      static Future<APIResponse> deleteNotification(dynamic id) async {

    final response = await newDeleteRequest("/notification/delete?id=${id.toString()}");
    

    return response; 

  }


}

