import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Languageapi {
      static Future<APIResponse> getLanguages() async {
    final response = await newGetRequest("/settings/languages");
    return response; 
  }


          static Future<APIResponse> searchLanguage(str) async {
    final response = await newGetRequest("/settings/langs?name=$str");
    return response; 
  }


        static Future<APIResponse> getTranslationForLanguage(code) async {
    final response = await newGetRequest("/settings/translations/$code");
    return response; 
  }
}
