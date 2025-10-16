
import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class Mapapi {

    static Future<APIResponse> searchUser(String searchValue) async {
    final url = "/user/searchmothers?value=$searchValue";

        var req = await newGetRequest(url);

        return req;


    // return APIResponse(success: true, map: {"items":[{"id":"123","name":"Vijay","image":"https://static.vecteezy.com/system/resources/previews/019/879/186/non_2x/user-icon-on-transparent-background-free-png.png"}]}); 

  }

}
