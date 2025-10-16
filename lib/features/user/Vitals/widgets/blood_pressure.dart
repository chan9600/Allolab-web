

import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/features/user/Vitals/selectors/BloodPressureSelector.dart';

class BloodPressureVitalWidget extends StatelessWidget {
  final int? bloodPressureHigh;
  final int? bloodPressureLow;
  final Function(int)? onHighChanged;
  final Function(int)? onLowChanged;
  
  const BloodPressureVitalWidget({
    super.key,
    this.bloodPressureHigh,
    this.bloodPressureLow,
    this.onHighChanged,
    this.onLowChanged,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color accentColor = Theme.of(context).colorScheme.secondary;
    final bool hasSelector = onHighChanged != null && onLowChanged != null;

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
              'assets/vitals/blood-pressure-gauge.png',
              scale: 6,
            ),
            const SizedBox(height: 12),
            Text(
              'Blood Pressure'.tr,
              style: TextStyle(
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '${bloodPressureHigh ?? "_"}/${bloodPressureLow ?? "_"} mmHg',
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
        title: Text('Blood Pressure'.tr),
        content: BloodPressureSelector(
          highOnChanged: onHighChanged!,
          bpHighValue: bloodPressureHigh ?? 120,
          lowOnChanged: onLowChanged!,
          bpLowValue: bloodPressureLow ?? 80,
        ),
      ),
    );
  }
}