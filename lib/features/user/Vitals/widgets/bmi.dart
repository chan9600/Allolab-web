import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/features/user/Vitals/selectors/BMISelector.dart';

class BMIVitalWidget extends StatelessWidget {
  final int? height;
  final double? weight;
  final Function(int)? onHeightChanged;
  final Function(double)? onWeightChanged;
  
  const BMIVitalWidget({
    super.key,
    this.height,
    this.weight,
    this.onHeightChanged,
    this.onWeightChanged,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color accentColor = Theme.of(context).colorScheme.secondary;
    final bool hasSelector = onHeightChanged != null && onWeightChanged != null;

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
              'assets/vitals/bmi.png',
              scale: 6,
            ),
            const SizedBox(height: 12),
            Text(
              'BMI'.tr,
              style: TextStyle(
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _calculateBMI(height ?? 10000, weight ?? 0),
            ),
          ],
        ),
      ),
    );
  }

        String _calculateBMI(int heightCm, double weightKg) {
    double heightM = heightCm / 100.0;
    if (heightM <= 0) return "_";
    return ((weightKg / (heightM * heightM)).toPrecision(1)).toString();
  }

  void _showSelectorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('BMI'.tr),
        content: BMISelector(
          height: height ?? 170,
          weight: weight ?? 70,
          onHeightChanged: onHeightChanged!,
          onWeightChanged: onWeightChanged!,
        ),
      ),
    );



}
}