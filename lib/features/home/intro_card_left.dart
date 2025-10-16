import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/controllers/main_controller.dart';

class IntroCardLeft extends StatelessWidget {
  const IntroCardLeft({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      child: GetBuilder<MainController>
      
      (builder:(controller) => SizedBox(
        child: renderUserImage(controller.image, 75)) ),
    );
  }
}