import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Chatapi {

  static Future<APIResponse> getUser(String id) async {

    final response = await newGetRequest("/chat/user?id=$id");

    return response; 

  }

      static Future<void> trigger(String message, String reciever, String name,String? image) async {

    final response = await postRequest("/chat/chat-trigger",{
      "message":message,
      "reciver_id":reciever,
      "name":name,
      "image":image
    });

    return response; 

  }


}