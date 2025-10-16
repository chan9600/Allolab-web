import 'package:flutter/material.dart';
import 'package:get/get.dart';


Future<void> showCustomDialog({
  required BuildContext context,
  required String title,
  required String subtitle,
  required VoidCallback onActionPressed,
  Color? titleColor,
  Color? subtitleColor,
  Color? actionColor,
}) async {
 await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(
          title.tr,
          style: TextStyle(
            color: titleColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          subtitle.tr,
          style: TextStyle(
            color: subtitleColor,
          ),
        ),
        actions: <Widget>[





          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child:  Text(
              "CANCEL".tr,
 
            ),
          ),

                    TextButton(
            onPressed: onActionPressed ,
            child: Text(
              "OK".tr,
  
            ),
          ),
        ],
      );
    },
  );
}