
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/features/settings/url_checker_bottom_sheet.dart';


class AppInfo extends StatefulWidget {
  @override
  State<AppInfo> createState() => _AppInfoState();
}

class _AppInfoState extends State<AppInfo> {

  int count = 0;

  @override
  Widget build(BuildContext context) {

    final PrimaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "App Info".tr,
        ),
        leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
            ),
            onPressed: () => Navigator.pop(context)),
        elevation: 0,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: MediaQuery.of(context).size.height / 2,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  count++;
                });

                                if(count > 5){

                  showModalBottomSheet(context: context, builder:(context) {
                    return UrlCheckerBottomSheet();
                  },);
                }
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/logo.png',
                    scale: 3,
                  ),
                  SizedBox(
                    height: 8,
                  ),
                  Text(
                    "Version"+ " : 1.0".tr,
                    style: TextStyle(color: PrimaryColor, fontSize: 18),
                  )
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: Column(
              children: [
                Text("Last Updated on"+ " 18-Aug-2025".tr),
                SizedBox(
                  height: 20,
                ),
                // ElevatedButton.icon(
                //   style: ElevatedButton.styleFrom(minimumSize: Size(50, 40)),
                //   onPressed: () {},
                //   icon: Icon(Icons.arrow_forward),
                //   label: Text("CHECK FOR UPDATES"),
                // ),
                // SizedBox(
                //   height: 16,
                // ),
                Text(
                  'from'.tr,
                  style: TextStyle(color: Colors.grey),
                ),
                SizedBox(
                  height: 8,
                ),
                Text(
                  'SAVEMOM PRIVATE LIMITED'.toUpperCase().tr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
