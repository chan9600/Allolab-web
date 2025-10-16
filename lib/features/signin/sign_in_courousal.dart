import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/utils.dart';
import 'package:savemom/Config/Colors.dart';

class SignInCarousel extends StatelessWidget {
  const SignInCarousel({super.key});


  

  @override
  Widget build(BuildContext context) {

final List<Map<String, String>> onboardingData = [
  {
    "text": "Helps you to consult patient Virtually",
    "image": "assets/onboarding/image12.png"
  },
  {
    "text": "Engage with patient through video and audio",
    "image": "assets/onboarding/image13.png"
  },
  {
    "text": "Keep on track your patient Health",
    "image": "assets/onboarding/image14.png"
  },
];


    final primaryColor = Theme.of(context).primaryColor;

    return PageView(
      children: 

              onboardingData.map((data) {
          return _buildCarouselPage(
            context,
            imagePath: data['image']!,
            containerColor: primaryColor,
            text: data['text']!,
            textFontSize: 22,
          );
        }).toList(),
      
      
      // [



      //   _buildCarouselPage(
      //     context,
      //     imagePath: "assets/onboarding/image12.png",

      //     imageFit: BoxFit.contain,
      //     imageColor: Colors.white,
      //     containerColor: primaryColor,
      //     text: 'Helps you to consult patient Virtually'.tr,
      //     textFontSize: 22,
      //   ),
      //   _buildCarouselPage(
      //     context,
      //     imagePath: "assets/onboarding/image12.png",

      //     containerColor: primaryColor,
      //     text: 'Helps you to consult Doctor Virtually'.tr,
      //     textFontSize: 22,
      //   ),
      //   _buildCarouselPage(
      //     context,
      //     imagePath: "assets/onboarding/image13.png",

      //     containerColor: PrimaryColor,
      //     text: 'Engage with Doctor through video and audio'.tr,
      //     textFontSize: 22,
      //   ),
      //   _buildCarouselPage(
      //     context,
      //     imagePath: "assets/onboarding/image14.png",

      //     containerColor: PrimaryColor,
      //     text: 'Keep on track your Health'.tr,
      //     textFontSize: 22,
      //   ),
      // ],
    );
  }

  Widget _buildCarouselPage(
    BuildContext context, {
    required String imagePath,

    BoxFit imageFit = BoxFit.contain,
    Color? imageColor,
    required Color containerColor,
    required String text,
    required double textFontSize,
    bool useHalfHeight = false,
  }) {
    return Column(
      children: [
        Expanded(
          child: Container(
            height: useHalfHeight ? MediaQuery.of(context).size.height / 2 : null,
            width: double.infinity,
            color: containerColor,
            padding: useHalfHeight ? null : const EdgeInsets.all(50),
            child: Image.asset(
              imagePath,
              width: Get.width,
              fit: imageFit,
              color: imageColor,
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: FittedBox(
            child: Text(
              text.tr,
              style: TextStyle(
                color: darkGrey3,
                fontSize: textFontSize,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
