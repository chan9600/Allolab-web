import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/api_routes.dart';
import 'package:savemom/api/requests/ConfigApi.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

class ConfigController extends GetxController {

  String baseUrl = Apiroutes().baseUrl;
  RxInt? newsfeedId = 50.obs;
  RxInt? awarenessId = 50.obs;

  RxString homePageTitle = "Provider".obs;

  RxString chatPageTitle = "Allobot".obs;


  RxString termslink = "".obs;



  RxString privacyLink = "Allobot".obs;



  bool loading = true;

  ThemeData? theme;

   ThemeData generateTheme(Color PrimaryColor, Color SecondaryColor , Color accentColor){


    final White = Colors.white;
    final Black = Colors.black;

    final Black800 = Colors.black.withValues(alpha: 0.8);


        return ThemeData().copyWith(
          

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: PrimaryColor,
        foregroundColor: White,
        elevation: 0,
               shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
      )
    ),
    scaffoldBackgroundColor: White,

        textSelectionTheme: TextSelectionThemeData(
        cursorColor: PrimaryColor),

            appBarTheme: AppBarTheme(
              // backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              shadowColor: Colors.grey,
              // elevation: 1,
      // brightness: Brightness.light,
      titleTextStyle: TextStyle(
              color: Black, fontSize: 24, fontWeight: FontWeight.w600),
      // color: White,
      iconTheme: IconThemeData(
        color: Black,
      ),
    ),


    tabBarTheme: TabBarThemeData(
      indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: PrimaryColor, width: 2.0)),
      labelColor: PrimaryColor,
      unselectedLabelColor: Black,
      indicatorSize: TabBarIndicatorSize.label,
    ),





      brightness: Brightness.light,
    primaryColor: PrimaryColor,
    iconTheme:  IconThemeData(color: PrimaryColor),

        // primaryColorBrightness: Brightness.light,
    primaryIconTheme: IconThemeData(color: PrimaryColor),

    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderSide: BorderSide()
      )
    ),

    


        timePickerTheme: TimePickerThemeData(
        dialHandColor: PrimaryColor,
        entryModeIconColor: PrimaryColor,
        backgroundColor: White),
        
        colorScheme:  ColorScheme(
        primary: PrimaryColor,
        secondary: accentColor,
        surface: White,
        error: Colors.red,
        onPrimary: White,
        onSecondary: Black,
        onSurface: Black,
        onError: Colors.red,
        brightness: Brightness.light,

        secondaryContainer: SecondaryColor
        ).copyWith(secondary: accentColor,primary: PrimaryColor),


  );
  }


  @override
  void onInit(){
    super.onInit();

        Configapi.getAIResponse().then((v){

      if(v.item!=null){

        print(v.item);
      final primaryColor = v.item["theme"]["primaryColor"];
      final secondaryColor = v.item["theme"]["secondaryColor"];


      homePageTitle.value = v.item?["homepagetitle"] ?? homePageTitle.value;
      chatPageTitle.value = v.item?["chatpagetitle"] ?? chatPageTitle.value;


      termslink.value = v.item?["termslink"] ?? termslink.value;

      privacyLink.value = v.item?["links"]?["privacy"] ?? privacyLink.value;

      update();


      theme = generateTheme(Color(hexToColor(primaryColor)), 
      Color(hexToColor(secondaryColor)), 
      Color(0xffffcfd3));


      loading = false;

      update();


      }

    });

      FlutterNativeSplash.remove();



  }
}

int hexToColor(String hexColor) {
  // Remove the "#" if it's there
  hexColor = hexColor.replaceAll('#', '');

  // If it's only 6 characters (RGB), add FF for full opacity
  if (hexColor.length == 6) {
    hexColor = 'FF$hexColor';
  }

  // Parse the string to an integer
  return int.parse('0x$hexColor');
}
