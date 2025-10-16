import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/features/user/Vitals/selectors/BloodGlucoseSelector.dart';

class BloodGlucoseVitalWidget extends StatelessWidget {
  final double? bloodGlucose;
  final String? bloodGlucoseUnit;
  final Function(double)? onValueChanged;
  final Function(String)? onUnitChanged;
  
  const BloodGlucoseVitalWidget({
    super.key,
    this.bloodGlucose,
    this.bloodGlucoseUnit,
    this.onValueChanged,
    this.onUnitChanged,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color accentColor = Theme.of(context).colorScheme.secondary;
    final bool hasSelector = onValueChanged != null && onUnitChanged != null;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8.0),
        highlightColor: hasSelector ? accentColor.withValues(alpha: 0.1) : null,
        splashColor: hasSelector ? accentColor.withValues(alpha: 0.8) : null,
        onTap: hasSelector ? () => _showSelectorDialog(context) : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/vitals/glucose-meter.png',
              scale: 6,
            ),
            const SizedBox(height: 12),
            Text(
              'Blood Glucose'.tr,
              style: TextStyle(
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '${bloodGlucose ?? "_"} ${bloodGlucoseUnit ?? ""}',
            ),
          ],
        ),
      ),
    );
  }

  void _showSelectorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Blood Glucose'.tr),
        content: BloodGlucoseSelector(
          value: bloodGlucose ?? 100.0,
          unit: bloodGlucoseUnit ?? "mg/dL",
          onValueChanged: onValueChanged!,
          onUnitChanged: onUnitChanged!,
        ),
      ),
    );
  }
}