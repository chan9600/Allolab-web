

import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

import 'package:savemom/features/newsfeed/news_feed_card.dart';

class Contentapi {


    static Future<APIResponse> getContentTypes() async{
    var req = await newGetRequest("/content/get-content-type");
    return req;
  }

      static Future<APIResponse> createContent(data) async{

        // print("-----------");
    var req = await newPostRequest("/content/create-content",data);
    return req;
  }

  static Future<List<HomeContent>> getHomeContents()async{
    var req = await newGetRequest("/content/gethome");

    // print(req.items);

    List<HomeContent> ls = [];


    for (var i in req.items){

      ls.add(HomeContent.fromJson(i));
    }
    return ls;
  }


    static Future<List<HomeContent>> getById(id)async{
    var req = await newGetRequest("/content/get?id="+id.toString());

    // print(req.items);

    List<HomeContent> ls = [];



    for (var i in req.items){
      ls.add(HomeContent.fromJson(i));
    }
    return ls;
  }

      static Future<APIResponse> getMyContent()async{
    var req = await newGetRequest("/content/getmycontents");

    return req;
    }

  
}