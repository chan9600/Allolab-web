 import 'dart:convert';

import 'package:http/http.dart' as http;
 
 Future<List<String>> searchPincode(String pincode) async {
  List<String> areas=[];
  Uri url = Uri.parse("https://api.postalpincode.in/pincode/$pincode");
  final req = await http.get(url);
  if(jsonDecode(req.body)[0]["Status"]=="Error"){
    throw "Invalid Pincode";
  }
  if(req.statusCode==200){

    print(req.body);
    jsonDecode(req.body)[0]["PostOffice"].forEach((val)=>{
      areas.add(val["Name"]),
      areas.add(val["District"])
    });
    return areas;
  }else{
    throw "Fetching Failed";
  }
  }
