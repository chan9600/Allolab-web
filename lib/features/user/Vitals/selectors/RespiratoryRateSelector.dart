import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';

class RespiratoryRateWidgetSelector extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const RespiratoryRateWidgetSelector({
    Key? key,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<RespiratoryRateWidgetSelector> createState() => _RespiratoryRateWidgetSelectorState();
}

class _RespiratoryRateWidgetSelectorState extends State<RespiratoryRateWidgetSelector> {
  late int _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
  }

  void _onValueChanged(int newValue) {
    setState(() {
      _currentValue = newValue;
    });
    widget.onChanged(newValue);
  }

  @override
  Widget build(BuildContext context) {
    return NumberPicker(
      value: _currentValue,
      minValue: 5,
      maxValue: 40,
      onChanged: _onValueChanged,
    );
  }
}
