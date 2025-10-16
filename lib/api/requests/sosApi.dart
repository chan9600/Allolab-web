import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class SosApi {

  static Future<APIResponse> getReceived() async {

    final response = await newGetRequest("/sos/received");
    print((response.items));
    return response; 

  }


}