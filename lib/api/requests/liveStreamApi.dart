import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Liveapi {


    static Future<APIResponse> allLiveStreams() async {
    var req = await newGetRequest("/agora/mylives");
    return req;
  }

      static Future<APIResponse> getAgoraToken(name) async {
    var req = await newGetRequest("/agora/generateToken?cname=$name");
    return req;
  }


  static Future<APIResponse> createLiveStream(Map<String, dynamic> data) async {
    var req = await newPostRequest("/agora/createLiveStream", data);
    return req;
  }

  static Future<APIResponse> changeStreamStatus(String id, String status) async {
    var req = await newPutRequest("/agora/changestatus", {
      "id": id,
      "status": status,
    });
    return req;
  }

  static Future<APIResponse> editLiveStream(String id, {String? title, String? description}) async {
    final body = {
      "id": id,
      if (title != null) "title": title,
      if (description != null) "description": description,
    };
    var req = await newPostRequest("/agora/editLiveStream", body);
    return req;
  }
}
