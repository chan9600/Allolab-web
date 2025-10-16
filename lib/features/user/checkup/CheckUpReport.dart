
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/features/user/checkup/waiting_for_doctor.dart';

class CheckUpReport extends StatelessWidget {
  dynamic data;
  CheckUpReport({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    List<vitals> vitalsList = [];
    String risk=data["healthStatus"];
    List<String> ls = [];
    List<String> labrequests = [];
    List<dynamic> items = [];

    final PrimaryColor = getPrimaryColor(context);

    if (data["prescription"] != null) {
      items = data["prescription"];
    }

    if (data["symptoms"] != null) {
      data["symptoms"].forEach((value) {
        ls.add(value);
      });
    }

    if (data["labrequest"] != null) {
      data["labrequest"].forEach((value) {
        labrequests.add(value);
      });
    }

    if (data["vitals"] != null) {
      vitalsList = [
        vitals(
          title: 'Blood Pressure',
          image: 'assets/blood-pressure-gauge.png',
          value: "${data["vitals"]["bloodPressureL"]}/${data["vitals"]["bloodPressureH"]}",
        ),
        vitals(
          title: 'Temperature',
          image: 'assets/thermometer.png',
          value: "${data["vitals"]["temperature"]} ${data["vitals"]["temperatureMetric"]}",
        ),
        vitals(
          title: 'Blood Saturation',
          image: 'assets/blood.png',
          value: "${data["vitals"]["bloodSaturationBW"]} | ${data["vitals"]["bloodSaturationAW"]}",
        ),
        vitals(
          title: 'Heart Rate',
          image: 'assets/cardiogram.png',
          value: "${data["vitals"]["heartRateBW"]} | ${data["vitals"]["heartRateAW"]}",
        ),
        vitals(
          title: 'Blood Glucose',
          image: 'assets/glucose-meter.png',
          value: "${data["vitals"]["bloodGlucoseBF"]} | ${data["vitals"]["bloodGlucoseAF"]}",
        ),
        vitals(
          title: 'BMI',
          image: 'assets/bmi.png',
          value: "${data["vitals"]["bmiHeight"]} H" +
              " - " +
              "${data["vitals"]["bmiWeight"]} W",
        ),
        vitals(
          title: 'Respiratory Rate',
          image: 'assets/peak-flow-meter.png',
          value: "${data["vitals"]["respiratoryRate"]}",
        ),
        vitals(
          title: 'HB',
          image: 'assets/computer.png',
          value: "${data["vitals"]["hB"]}",
        )
      ];
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Checkup Details".tr,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        elevation: 0,
        // backgroundColor: PrimaryColor.withOpacity(0.1),
        actions: [
          // if (data["checkup_date"] != null)
          //   Container(
          //     // margin: const EdgeInsets.only(right: 12),
          //     child: TextButton.icon(
          //       onPressed: () {
          //         // Get.to(() => CheckupReportGenerator(
          //         //   id: data["id"],
          //         //   reportDetails: data,
          //         // ));
          //       },
          //       icon: Icon(Icons.file_copy, color: PrimaryColor),
          //       label: Text(
          //         "Report",
          //         style: TextStyle(
          //           color: PrimaryColor,
          //           fontWeight: FontWeight.w600,
          //         ),
          //       ),
          //       style: TextButton.styleFrom(
          //         // backgroundColor: PrimaryColor.withOpacity(0.1),
          //         shape: RoundedRectangleBorder(
          //           borderRadius: BorderRadius.circular(20),
          //         ),
          //       ),
          //     ),
          //   )


],
      ),
      body: data == null
          ? Center(
              child: Text(
                "Checkup Details Not Available".tr,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            )
          : Container(
             
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (data["checkup_date"] == null) const WaitingForDoctorWidget(),
                      if (data["checkup_date"] != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                spreadRadius: 1,
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Doctor Name".tr,
                                      style: TextStyle(
                                        color: PrimaryColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 8.0),
                                    Text(
                                      data["doctor"]["name"],
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 16.0),
                                    RichText(
                                      text: TextSpan(
                                        text: "Date:  ".tr,
                                        style: TextStyle(
                                          color: PrimaryColor,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: DateFormat('dd-MM-yyyy').format(
                                              DateTime.parse(data["checkup_date"]),
                                            ),
                                            style: const TextStyle(
                                              color: Black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Column(
                                  children: [
                                    data["healthStatus"] == null
                                        ? const Text("")
                                        : Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                          
                                              shape: BoxShape.circle,
                                            ),
                                            child: Image.asset(
                                              'assets/risk/${risk.toLowerCase()}.png',
                                              scale: 4,
                                            ),
                                          ),
                                    // const SizedBox(height: 8.0),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                 
                                      ),
                                      child: SizedBox(width: 200,
                                        child: AutoSizeText(
                                          "Health Status: ".tr +
                                              (data["healthStatus"] ?? "Waiting for Input"),
                                              maxLines: 1,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      const SizedBox(height: 20.0),
                      if (data["summary"] != null)
                        _buildSectionCard(
                          title: "Case Summary".tr,
                          child: Text(
                            "${data["summary"]}".tr,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              height: 1.6,
                              letterSpacing: 0.15,
                            ),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                      const SizedBox(height: 20.0),
                      if (data["prescription"] != null)
                        _buildSectionCard(
                          title: "Prescription".tr,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Theme(
                              data: Theme.of(context).copyWith(
                                dividerColor: PrimaryColor.withOpacity(0.1),
                              ),
                              child: DataTable(
                                headingRowColor: MaterialStateColor.resolveWith(
                                  (states) => PrimaryColor,
                                ),
                                headingTextStyle: const TextStyle(
                                  color: White,
                                  fontWeight: FontWeight.bold,
                                ),
                                dataRowColor: MaterialStateColor.resolveWith(
                                  (states) => Colors.white,
                                ),
                                border: TableBorder.all(
                                  color: PrimaryColor.withOpacity(0.2),
                                  width: 1,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                columns: [
                                  DataColumn(
                                    label: Text('Tablets'.tr),
                                  ),
                                  DataColumn(
                                    label: Text('Units'.tr),
                                  ),
                                  DataColumn(
                                    label: Text('Timing'.tr),
                                  ),
                                ],
                                rows: items
                                    .map(
                                      (e) => DataRow(
                                        cells: <DataCell>[
                                          DataCell(
                                            Text(
                                              e["medicine"],
                                              style: const TextStyle(fontWeight: FontWeight.w500),
                                            ),
                                          ),
                                          DataCell(
                                            Text(
                                              e["units"].toString().tr,
                                              style: const TextStyle(fontWeight: FontWeight.w500),
                                            ),
                                          ),
                                          DataCell(
                                            Text(
                                              e["Timings"].toString().tr,
                                              style: const TextStyle(fontWeight: FontWeight.w500),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 20.0),
                      if (data["nextAppointmentDate"] != null)
                        _buildSectionCard(
                          title: "Next Appointment Time".tr,
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                color: PrimaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                DateFormat('dd-MM-yyyy').format(
                                  DateTime.parse(data["nextAppointmentDate"]),
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20.0),
                      if (data["labrequest"] != null)
                        _buildSectionCard(
                          title: "Lab Requests".tr,
                          child: Wrap(
                            spacing: 12.0,
                            runSpacing: 12.0,
                            children: List.generate(
                              labrequests.length,
                              (index) {
                                return Chip(
                                  // backgroundColor: PrimaryColor.withOpacity(0.1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                    
                                  ),
                                  label: Text("${labrequests[index]}".tr),
                                  labelStyle: TextStyle(
                                    color: Get.isDarkMode ? White : PrimaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      const SizedBox(height: 20.0),
                      if (data["symptoms"] != null)
                        _buildSectionCard(
                          title: "Symptoms".tr,
                          child: Wrap(
                            spacing: 12.0,
                            runSpacing: 12.0,
                            children: List.generate(
                              ls.length,
                              (index) {
                                return Chip(
                                  // backgroundColor: Colors.red.withOpacity(0.1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                  label: Text("${ls[index]}".tr),
                                  labelStyle: TextStyle(
                                    color: Get.isDarkMode ? White : PrimaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      const SizedBox(height: 20.0),
                      if (data["vitals"] != null)
                        _buildSectionCard(
                          title: "Vitals".tr,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          child: GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 12.0,
                            mainAxisSpacing: 12.0,
                            childAspectRatio: 1.5,
                            children: List.generate(vitalsList.length, (index) {
                              return Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: PrimaryColor.withOpacity(0.1),
                                      spreadRadius: 1,
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          vitalsList[index].image,
                                          height: 24,
                                          width: 24,
                                          color: PrimaryColor,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          vitalsList[index].title.tr,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      vitalsList[index].value.tr,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: PrimaryColor,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: PrimaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Text(
                  title.tr,
                  style: TextStyle(
                    color: PrimaryColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}

class vitals {
  String title;
  String image;
  String value;
  vitals({required this.title, required this.image, required this.value});
}