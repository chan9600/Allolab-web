import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/controllers/self_screening_controller.dart';
import 'package:savemom/features/user/Vitals/widgets/blood_glucose.dart';
import 'package:savemom/features/user/Vitals/widgets/blood_pressure.dart';
import 'package:savemom/features/user/Vitals/widgets/blood_saturation.dart';
import 'package:savemom/features/user/Vitals/widgets/bmi.dart';
import 'package:savemom/features/user/Vitals/widgets/hb.dart';
import 'package:savemom/features/user/Vitals/widgets/heart_rate.dart';
import 'package:savemom/features/user/Vitals/widgets/respiratory_rate.dart';
import 'package:savemom/features/user/Vitals/widgets/temperature.dart';


class VitalsScreen extends StatelessWidget {
  VitalsScreen({super.key});

  final Selfscreeningcontroller controller = Get.put(Selfscreeningcontroller());

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Vitals".tr,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 15),


            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 8.0,
              mainAxisSpacing: 10.0,
              children: [
                // Blood Pressure Widget
                GetBuilder<Selfscreeningcontroller>(
                  builder: (controller) => BloodPressureVitalWidget(
                    bloodPressureHigh: controller.vitalsData["bloodPressureH"],
                    bloodPressureLow: controller.vitalsData["bloodPressureL"],
                    onHighChanged: (value) => controller.updateVitals("bloodPressureH", value),
                    onLowChanged: (value) => controller.updateVitals("bloodPressureL", value),
                  ),
                ),
                
                // Temperature Widget
                GetBuilder<Selfscreeningcontroller>(
                  builder: (controller) => TemperatureVitalWidget(
                    temperature: controller.vitalsData["temperature"]?.toDouble(),
                    temperatureUnit: controller.vitalsData["temperatureMetric"],
                    onTemperatureChanged: (value) => controller.updateVitals("temperature", value),
                    onUnitChanged: (unit) => controller.updateVitals("temperatureMetric", unit),
                  ),
                ),
                
                // Blood Saturation Widget
                GetBuilder<Selfscreeningcontroller>(
                  builder: (controller) => BloodSaturationVitalWidget(
                    bloodSaturation: controller.vitalsData["bloodSaturation"]?.toDouble(),
                    onChanged: (value) => controller.updateVitals("bloodSaturation", value),
                  ),
                ),
                
                // Heart Rate Widget
                GetBuilder<Selfscreeningcontroller>(
                  builder: (controller) => HeartRateVitalWidget(
                    heartRate: controller.vitalsData["heartRate"],
                    onChanged: (value) => controller.updateVitals("heartRate", value),
                  ),
                ),
                
                // BMI Widget
                GetBuilder<Selfscreeningcontroller>(
                  builder: (controller) => BMIVitalWidget(
                    height: controller.vitalsData["bmiHeight"],
                    weight: controller.vitalsData["bmiWeight"]?.toDouble(),
                    onHeightChanged: (value) => controller.updateVitals("bmiHeight", value),
                    onWeightChanged: (value) => controller.updateVitals("bmiWeight", value),
                  ),
                ),
                
                // Respiratory Rate Widget
                GetBuilder<Selfscreeningcontroller>(
                  builder: (controller) => RespiratoryRateVitalWidget(
                    respiratoryRate: controller.vitalsData["respiratoryRate"],
                    onChanged: (value) => controller.updateVitals("respiratoryRate", value),
                  ),
                ),
                
                // HB Widget
                GetBuilder<Selfscreeningcontroller>(
                  builder: (controller) => HBVitalWidget(
                    hbValue: controller.vitalsData["hB"]?.toDouble(),
                    onChanged: (value) => controller.updateVitals("hB", value),
                  ),
                ),
                
                // Blood Glucose Widget
                GetBuilder<Selfscreeningcontroller>(
                  builder: (controller) => BloodGlucoseVitalWidget(
                    bloodGlucose: controller.vitalsData["bloodGlucose"]?.toDouble(),
                    bloodGlucoseUnit: controller.vitalsData["bloodGlucoseUnit"],
                    onValueChanged: (value) => controller.updateVitals("bloodGlucose", value),
                    onUnitChanged: (unit) => controller.updateVitals("bloodGlucoseUnit", unit),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Loadingbar.use("Submitting Vitals".tr, controller.submitVitals);
                  },
                  child: Text("Save".tr),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}