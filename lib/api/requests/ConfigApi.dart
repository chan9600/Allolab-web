

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Configapi {

    static final String appId = "com.savemom.allolab";


    static Future<APIResponse> getAIResponse() async {

    final response = await newGetRequest("/settings/app/$appId");

    return response; 

  }


}