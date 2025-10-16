import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';

class TemperatureSelector extends StatefulWidget {
  final double value;
  final String unit;
  final Function(double)? onChanged;
  final Function(String)? unitChanged;

  const TemperatureSelector({
    Key? key,
    required this.value,
    required this.unit,
    this.onChanged,
    this.unitChanged,
  }) : super(key: key);

  @override
  State<TemperatureSelector> createState() => _TemperatureSelectorState();
}

class _TemperatureSelectorState extends State<TemperatureSelector> {
  late double _currentValue;
  late String _currentUnit;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
    _currentUnit = widget.unit;
  }

  void _onUnitChanged(bool isFahrenheit) {
    setState(() {
      _currentUnit = isFahrenheit ? 'F' : 'C';
      _currentValue = isFahrenheit ? 96.0 : 30.0;
    });
    widget.unitChanged?.call(_currentUnit);
    widget.onChanged?.call(_currentValue);
  }

  void _onValueChanged(double val) {
    setState(() {
      _currentValue = val;
    });
    widget.onChanged?.call(_currentValue);
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    return Wrap(
      children: [
        Wrap(
          children: [
            Row(
              children: [
                const Text("°C"),
                Switch(
                  activeColor: primaryColor,
                  value: _currentUnit == 'F',
                  onChanged: _onUnitChanged,
                ),
                const Text("F"),
              ],
            ),
            DecimalNumberPicker(
              value: _currentValue,
              minValue: _currentUnit == 'C' ? 20 : 68,
              maxValue: _currentUnit == 'C' ? 44 : 110,
              decimalPlaces: 1,
              onChanged: _onValueChanged,
            ),
          ],
        ),
      ],
    );
  }
}
