import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NoDataPlaceholder extends StatelessWidget {

  final String img;
  final String title;

  const NoDataPlaceholder({super.key, required this.title, this.img = "none.webp"});

  @override
  Widget build(BuildContext context) {
    return Center(

      child: Column(
        children: [

          SizedBox(
            width: 200,
            height: 200,
            child: Image.asset("assets/dummy/placeholder/$img")),

          Text(title.tr,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16
          ),
          ),
        ],
      ),
    );
  }
}
