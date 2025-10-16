import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/features/user/Vitals/selectors/HBSelectorSelector.dart';

class HBVitalWidget extends StatelessWidget {
  final double? hbValue;
  final Function(double)? onChanged;
  
  const HBVitalWidget({
    super.key,
    this.hbValue,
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
              'assets/vitals/computer.png',
              scale: 6,
            ),
            const SizedBox(height: 12),
            Text(
              'HB'.tr,
              style: TextStyle(
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '${hbValue ?? "_"} g/dl',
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
        title: Text('HB'.tr),
        content: HBSelector(
          value: hbValue ?? 12.0,
          onChanged: onChanged!,
        ),
      ),
    );
  }
}