import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/features/user/Vitals/selectors/HeartRateSelector.dart';

class HeartRateVitalWidget extends StatelessWidget {
  final int? heartRate;
  final Function(int)? onChanged;
  
  const HeartRateVitalWidget({
    super.key,
    this.heartRate,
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
              'assets/vitals/cardiogram.png',
              scale: 6,
            ),
            const SizedBox(height: 12),
            Text(
              'Heart Rate'.tr,
              style: TextStyle(
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '${heartRate ?? "_"} bpm',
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
        title: Text('Heart Rate'.tr),
        content: HeartRateSelector(
          value: heartRate ?? 70,
          onChanged: onChanged!,
        ),
      ),
    );
  }
}
