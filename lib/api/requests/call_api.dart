

import 'package:savemom/api/api_base.dart';

class CallApi {

   static Future<String?> getCallToken(String cname) async {
    try {
    final req = await newGetRequest("/agora/generateToken?cname=$cname");
    return req.id; 
    } catch (e) {
        return null;
    }
  }



}