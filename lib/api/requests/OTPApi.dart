import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Otpapi {
  static Future<APIResponse> sendOtp(String phone, String countryCode)async{
    var req = await newPostRequest("/otp/generate-otp", {
      "phone":phone,
      "country_code" : countryCode
      });
    print(req);
    return req;
  }


  static Future<APIResponse> verifyOTP(otp,id) async {
    var d = {
      "otp_code":otp,
      "otp_id":id
    };

    print(d);

    var req = await newPostRequest("/otp/verify-otp", d);

    return req;

  }



}