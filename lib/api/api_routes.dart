  import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';

class Apiroutes extends GetxController {
  //  String baseUrl = "http://10.0.2.2:8000";
    // String baseUrl = "https://admin-savemom-api-108368903839.asia-east1.run.app";
    // String baseUrl = "https://demoapi.savemom.app";
     String baseUrl = "https://api.savemom.app";


      static checkUser () {
    if(localStorage.getItem("jwt")==null){
      return false;
    }
    return true;
  }
  }