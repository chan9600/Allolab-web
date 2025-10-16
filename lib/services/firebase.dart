import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/call_api.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/Call/CallView.dart';

class OurFirebase {

  static final db = FirebaseFirestore.instance;

static final storageRef = FirebaseStorage.instance.ref();

  static FirebaseMessaging messaging = FirebaseMessaging.instance;

    static Future<String?> getToken() async {
      String? token = await messaging.getToken();
      // print("FCM Token: $token");
      return token;
    }


        static Future<void> deleteMessagingToken() async {
      await messaging.deleteToken();
    }




  static Future<String> uploadImageToFirebase(String filename,File image) async {



  final spaceRef = OurFirebase.storageRef.child("/app/profilepic/$filename");

  print(spaceRef.bucket);

  try {
    await spaceRef.putFile(image);
    String path =  await spaceRef.getDownloadURL();
     return path;
    } catch (e) {
      return "Error";
    }
  }






  //   static setStatus(bool status) async {
  // final id = Storage.getUserUID();
  // print(id.toString());

  //    DatabaseReference ref = FirebaseDatabase.instance.ref("online/${id.toString()}");
  //    await  ref.set(status);
  //   }
    


      static Future<String?> getConversationId(String user1Uid, String user2Uid) async {

        try {
          final querySnapshot = await db
              .collection('conversations')
              .where('participants', arrayContains: user1Uid)
              .get();

          for (var doc in querySnapshot.docs) {
            List<dynamic> participants = doc['participants'];
            if (participants.contains(user2Uid) && participants.length == 2) {
              return doc.id; // This is the conversation ID
            }
          }

          return null; // No matching conversation found
        } catch (e) {
          print('Error fetching conversation: $e');
          return null;
        }
      }

    static final ai =
      FirebaseAI.googleAI().generativeModel(
        model: 'gemini-2.0-flash',
        generationConfig: GenerationConfig(
          responseMimeType: "application/json"
        )
      );

         static Future<String> askVertexAi(File img , String promp) async{

      final prompt = TextPart(promp);
final image = await img.readAsBytes();
final imagePart = InlineDataPart('image/jpeg', image);

    final response = await ai.generateContent([
      Content.multi([prompt,imagePart])
    ]);
        // print(response.text);
        return response.text??"";
    }


              static Future<bool>  cutCall(String path) async {
            print(path);
      try {
      DatabaseReference ref = FirebaseDatabase.instance.ref("calls/$path");
     await  ref.set({
      "call":false
      });

      return true;
      
      } catch (e) {
        print(e);

        return false;
      }
    }


            static Future<void>  createCall(String p2,String type) async {
          final p1 = Userapi.getUserID() ?? "unknown";
      final token = await CallApi.getCallToken(p1);
      if(token==null){
        Get.snackbar("Call Failed", "Error Making Call");
        return;
      }
      try {
      DatabaseReference ref = FirebaseDatabase.instance.ref("calls/$p2");
     await  ref.set({
      "call":true, 
      "callerName": Get.find<MainController>().name.text,
      "p1":p1,
      "p2":p2,
      "token":token,
      "type":type
      });
      Get.dialog(Callview(channel: p1,token: token,path: p2,));
      // Get.to(()=>Callview(channel: p1,token: token,path: p2,));
      } catch (e) {
        print(e);
      }
    }


}