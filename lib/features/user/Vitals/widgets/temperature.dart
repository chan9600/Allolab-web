import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/features/user/Vitals/selectors/TemperatureSelector.dart';

class TemperatureVitalWidget extends StatelessWidget {
  final double? temperature;
  final String? temperatureUnit;
  final Function(double)? onTemperatureChanged;
  final Function(String)? onUnitChanged;
  
  const TemperatureVitalWidget({
    super.key,
    this.temperature,
    this.temperatureUnit,
    this.onTemperatureChanged,
    this.onUnitChanged,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color accentColor = Theme.of(context).colorScheme.secondary;
    final bool hasSelector = onTemperatureChanged != null && onUnitChanged != null;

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
              'assets/vitals/thermometer.png',
              scale: 6,
            ),
            const SizedBox(height: 12),
            Text(
              'Temperature'.tr,
              style: TextStyle(
                color: primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '${temperature ?? "_"} °${temperatureUnit ?? "C"}',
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
        title: Text('Temperature'.tr),
        content: TemperatureSelector(
          value: temperature ?? 30.0,
          onChanged: onTemperatureChanged!,
          unit: temperatureUnit ?? 'C',
          unitChanged: onUnitChanged!,
        ),
      ),
    );
  }
}