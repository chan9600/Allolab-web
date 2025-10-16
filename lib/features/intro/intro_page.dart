import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:get/route_manager.dart';
import 'package:savemom/components/language_dialog.dart';
import 'package:savemom/features/signin/Signin.dart';



class IntroPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          
          children: [


            GestureDetector(
              onTap: () {
                languageSelectDialog(context);
              },
              child: Align(
                alignment: Alignment.topCenter,
                child: IconButton(onPressed: (){
                languageSelectDialog(context);
                }, icon: Icon(Icons.translate_rounded)),
              ),
            ),


            Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: Center(
                    child: Image.asset(
                      height: double.infinity,
                      'assets/intro.png',
                      fit: BoxFit.cover, // Ensure the image is added in your assets
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                               
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: EdgeInsets.all(6),
                              child: Image.asset(
                                width: 30,
                                "assets/logo.png"),
                            ),
                            SizedBox(width: 16),
                            Text(
                              'Savemom'.tr,
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Smart Care Begins with You and Your Baby in Mind'.tr,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Supporting Every Step of Motherhood\nFrom pregnancy to parenthood we’re here for you.'.tr,
                       
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                                    SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.0),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                      ),
                      onPressed: () {
                        // languageSelectDialog(context);
                        Get.to(()=>Signinview());
                      },
                      child: Text(
                        'Get Started'.tr,
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}