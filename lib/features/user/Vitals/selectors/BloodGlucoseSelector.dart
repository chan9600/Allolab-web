
import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:savemom/Config/Colors.dart';

class BloodGlucoseSelector extends StatefulWidget {
  final double value;
  final String unit;
  final ValueChanged<double> onValueChanged;
  final ValueChanged<String> onUnitChanged;

  const BloodGlucoseSelector({
    super.key,
    required this.value,
    required this.unit,
    required this.onValueChanged,
    required this.onUnitChanged,
  });

  @override
  State<BloodGlucoseSelector> createState() => _BloodGlucoseSelectorState();
}

class _BloodGlucoseSelectorState extends State<BloodGlucoseSelector> {
  late double _value;
  late String _unit;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
    _unit = widget.unit;
  }

  @override
  Widget build(BuildContext context) {
    bool isMgDl = _unit == "mg/dL";
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        Column(
          children: [
            Column(
              children: [
                Row(
                  children: [
                    const Text("mg/dL"),
                    Switch(
                      activeColor: PrimaryColor,
                      value: isMgDl,
                      onChanged: (newValue) {
                        setState(() {
                          _unit = newValue ? "mg/dL" : "mmol/L";
                        });
                        widget.onUnitChanged(_unit);
                      },
                    ),
                    const Text("mmol/L"),
                  ],
                ),
                Row(
                  children: [
                    DecimalNumberPicker(
                      value: _value,
                      minValue: 20,
                      maxValue: 700,
                      decimalPlaces: 1,
                      onChanged: (newVal) {
                        setState(() {
                          _value = newVal;
                        });
                        widget.onValueChanged(_value);
                      },
                    ),
                    Flexible(
                      child: Text(isMgDl ? "mg/dL" : "mmol/L"),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
