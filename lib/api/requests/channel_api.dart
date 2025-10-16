import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/response.dart';

class ChannelApi {

  static Future<APIResponse> getTemplates(String type) async {

    final response = await newGetRequest("/channel/templates/$type");

    return response; 

  }


    static Future<APIResponse> sendEmail(json) async {

    final response = await newPostRequest("/channel/send-email",json);

    return response; 

  }

      static Future<APIResponse> sendPushMessage(json) async {

    final response = await newPostRequest("/channel/send-push",json);

    return response; 

  }


        static Future<APIResponse> sendWhatsappMessage(json) async {

    final response = await newPostRequest("/channel/send_whatsapp",json);

    return response; 

  }


          static Future<List<SentMessage>> getSentMessages(type) async {

    final response = await newGetRequest("/message/getsentmessages/$type");

    List<SentMessage> ls = [];

    response.items.forEach((v)=> ls.add(SentMessage.fromJson(v)));

    return ls; 

  }


}



class SentMessage {
  final String title;
  final String body;
  final String to;
  final DateTime createdAt;

  SentMessage({
    required this.title,
    required this.body,
    required this.to,
    required this.createdAt,
  });

  factory SentMessage.fromJson(json) {
    return SentMessage(
      title: json['title'],
      body: json['body'],
      to: json['to'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

