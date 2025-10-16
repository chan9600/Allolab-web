
class APIResponse {

  bool success = false;

  String detail = "";
  dynamic id;

  dynamic items = [];

  int itemCount = 0;

  dynamic item = null;

  bool networkError = false;


  APIResponse({ required this.success ,required dynamic map , this.networkError = false}){

    fromJson(map);

  }



  fromJson(map){
    
    detail = map["detail"]?? "No Response";
    id = map["id"] ;
    items = map["items"] ?? [];
    itemCount = map["itemCount"] ?? 0;
    item = map["item"] ?? null;
  }


}