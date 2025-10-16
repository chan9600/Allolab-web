import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/features/user/Vitals/selectors/BloodSaturationSelector.dart';

class BloodSaturationVitalWidget extends StatelessWidget {
  final double? bloodSaturation;
  final Function(double)? onChanged;
  
  const BloodSaturationVitalWidget({
    super.key,
    this.bloodSaturation,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color accentColor = Theme.of(context).colorScheme.secondary;
    final bool hasSelector = onChanged != null;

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
              'assets/vitals/blood.png',
              scale: 6,
            ),
            const SizedBox(height: 12),
            AutoSizeText(
              'Blood Saturation'.tr,
              maxFontSize: 16,
              maxLines: 1,
              style: TextStyle(
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '${bloodSaturation ?? "_"} %',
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
        title: Text('Blood Saturation'.tr),
        content: BloodSaturationSelector(
          value: bloodSaturation ?? 95.0,
          onChange: onChanged!,
        ),
      ),
    );
  }
}