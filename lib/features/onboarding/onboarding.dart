import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/features/main_screen.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  int selectPage = 0;
  PageController controller = PageController();
  Timer? timer;

  @override
  void initState() {
    super.initState();
    autoScroll();
    controller.addListener(() {
      setState(() {
        selectPage = controller.page?.floor() ?? 0;
      });
    });
  }

   void autoScroll() {
    timer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (selectPage < 3) {
        controller.nextPage(
            duration: Duration(milliseconds: 600), curve: Curves.linear);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color PrimaryColor = Theme.of(context).primaryColor;

    List pageList = [
      {
        "title": "AI-Powered\nReports",
        "subTitle":
            "Upload patient lab results instantly\nAI auto-summarizes for you",
        "image": "assets/onboarding/onboarding1.png",
      },
      {
        "title": "Secure Team\nChat",
        "subTitle":
            "Chat instantly with doctors, nurses,\nand patients no more errors",
        "image": "assets/onboarding/onboarding2.png",
      },
      {
        "title": "Streamline Your\nLab Workflow",
        "subTitle":
            "Smart dashboards to track\nappointments, reports, and patient stats",
        "image": "assets/onboarding/onboarding3.png",
      },
    ];
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
              onPressed: () {Get.offAll(()=> MainScreen());},
              child: Text("Skip",
                  style: TextStyle(fontSize: 16, color: Colors.grey)))
        ],
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          PageView.builder(
            controller: controller,
            itemCount: pageList.length,
            itemBuilder: (context, index) {
              var pageObject = pageList[index] as Map? ?? {};
              return Column(
                children: [
                 // SizedBox(height: 50),
                  Container(
                    alignment: Alignment.center,
                    child: Image.asset(
                      pageObject["image"].toString(),
                      width: 215,
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: 25),
                  Text(
                    pageObject['title'].toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 20),
                  Text(
                    pageObject['subTitle'].toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                ],
              );
            },
          ),
          Positioned(
            top: 455,
            child: Center(
              child: SmoothPageIndicator(
                  controller: controller,
                  count: 3,
                  effect: ScrollingDotsEffect(
                      spacing: 10,
                      dotWidth: 11,
                      dotHeight: 11,
                      dotColor: PrimaryColor.withOpacity(0.5),
                      fixedCenter: true,
                      activeDotColor: PrimaryColor.withOpacity(0.9))),
            ),
          ),
          Positioned(
              top: 495,
              child: Center(
                  child: ElevatedButton(
                      onPressed: () {
                        if (selectPage >= 2) {
                          Get.offAll(()=> MainScreen());
                        } else {
                          setState(() {
                            selectPage = selectPage + 1;
                          });
                          controller.animateToPage(
                            selectPage,
                            duration: (const Duration(milliseconds: 300)),
                            curve: Curves.linear,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.all(0),
                          shape: RoundedRectangleBorder(),
                          fixedSize: Size(150, 40)),
                      child: Text(
                        "Get Started",
                        style: TextStyle(fontSize: 16),
                      )))),
        ],
      ),
    );
  }
}
