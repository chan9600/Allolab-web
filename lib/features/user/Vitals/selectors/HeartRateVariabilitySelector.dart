import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';

class HeartRateVariabilitySelector extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const HeartRateVariabilitySelector({
    Key? key,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<HeartRateVariabilitySelector> createState() => _HeartRateVariabilitySelectorState();
}

class _HeartRateVariabilitySelectorState extends State<HeartRateVariabilitySelector> {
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
      maxValue: 20,
      onChanged: _onValueChanged,
    );
  }
}
