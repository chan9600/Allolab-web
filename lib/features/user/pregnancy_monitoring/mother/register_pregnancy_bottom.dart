import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/controllers/main_controller.dart';

class RegisterPregnancyBottom extends StatefulWidget {
  const RegisterPregnancyBottom({super.key});

  @override
  State<RegisterPregnancyBottom> createState() =>
      _RegisterPregnancyBottomState();
}

class _RegisterPregnancyBottomState extends State<RegisterPregnancyBottom> {
  DateTime? lmpDate;
  DateTime? eddDate;

  Future<void> _selectLmpDate(BuildContext context) async {
    DateTime now = DateTime.now();
    DateTime minSelectable = now.subtract(const Duration(days: 305));
    DateTime maxSelectable = now.subtract(const Duration(days: 30));
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: maxSelectable,
      firstDate: minSelectable,
      lastDate: maxSelectable,
    );
    if (picked != null && picked != lmpDate) {
      setState(() {
        lmpDate = picked;
        eddDate = lmpDate!.add(const Duration(days: 280));
      });
    }
  }

  void _registerPregnancy() async {
    if (lmpDate != null) {
      print("LMP Date: $lmpDate, EDD: $eddDate");

      final pregnancyRecord = {
        'lmpDate': lmpDate!.toIso8601String(),
        'edDate': eddDate!.toIso8601String(),
        'deliveryDate': null,
        "user_id":  Get.find<GlobalUserController>().user.id,
        "rch_id":""
      };

      Loadingbar.use("Registering Pregnancy...".tr, () async {
        final req = await PregnancyApi.createPregnancyRecord(pregnancyRecord);

        if (req.success) {
          showToast("Pregnancy Registered Successfully".tr, true);
          await Get.find<MainController>().loadProfileData();
          Navigator.pop(context);
        } else {
          showToast(req.detail.tr, false);
        }
      });
    } else {
      showToast("Please Enter LMP Date".tr, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                            onPressed: () {
                              Get.back();
                            },
                            icon: Icon(
                              Icons.cancel_outlined,
                              size: 25,
                              color: Color(0xff474A57),
                            ))
                      ],
                    ),
                    Text(
                      'Hello, Mom-to-be'.tr,
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Column(
                      children: [
                        Text(
                          'Please Provide your pregnancy details to get'.tr
                              .tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14),
                        ),
                        Text(
                          'personalized care'.tr
                              .tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14),
                        )
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Last Menstrual Peroid (LMP) Date".tr),
                    SizedBox(
                      height: 5,
                    ),
                    SizedBox(
                      height: 45,
                      child: TextField(
                        readOnly: true,
                        onTap: () => _selectLmpDate(context),
                        decoration: InputDecoration(
                          suffixIcon: Icon(
                            Icons.calendar_today_outlined,
                            color: Color(0xffFF626F),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 20),
                          hintText: lmpDate == null
                              ? 'dd-mm-yyyy'.tr
                              : '${lmpDate!.toLocal().toString().split(' ')[0]}'
                                  .split("-")
                                  .reversed
                                  .join("-"),
                          focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xff969BAB)),
                              borderRadius: BorderRadius.circular(10)),
                          enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xff969BAB)),
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Text(
                      "The first day of your last period".tr,
                      style: TextStyle(color: Color(0xff969BAB), fontSize: 12),
                    ),
                    if (eddDate != null) ...[
                      SizedBox(height: 10),
                      Text(
                        "Estimated Due Date (EDD):".tr+" ${eddDate!.toLocal().toString().split(' ')[0].split("-").reversed.join("-")}".tr,
                        style: TextStyle(
                          color: Color(0xffFF626F),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _registerPregnancy();
                },
                style: ElevatedButton.styleFrom(
                    fixedSize: Size(250, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10))),
                child: Text('Register Now'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
