import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/reusable/summary_card_modern.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/data/weekly_summart.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/pregnancy_dashboard/pregnancy_dashboard.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/pregnancy_info_horizontal_tile.dart';
import 'package:savemom/utils/date_time.dart';

class BabyPregnancyView extends StatelessWidget {
  final PregnancyInfo? pregnancyInfo;
  const BabyPregnancyView({super.key, this.pregnancyInfo});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          spacing: 20,
          children: [
            SizedBox(
              height: 0,
            ),
            buildBabyInfo(context, pregnancyInfo!.lmpDate),
      
            PregnancyInfoHorizontalTile(pregnancyInfo: pregnancyInfo),
      
            SummaryCardModern(
                      title: "Pregnancy Summary".tr,
                      desc: pregnancyInfo != null
                          ? weeklysummary[calculateWeekDifference(pregnancyInfo!.lmpDate)]
                          : "",
                      tip: "Weekly Tip".tr,
                    ),
          ],
        ),
      ),
    );
  }
}


  Widget buildBabyInfo(BuildContext context, DateTime datetime) {
    return Center(
      child: Column(
        children: [
          SizedBox(
              width: 180,
              child: Image.asset(
                "assets/info/baby.png",
              )),
          Text(
            getPregnancyDuration(datetime).tr,
            style: TextStyle(
                fontSize: 20,
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
