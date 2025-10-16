import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:numberpicker/numberpicker.dart';

class BloodPressureSelector extends StatefulWidget {
  final Function(int) highOnChanged;
  final int bpHighValue;
  final Function(int) lowOnChanged;
  final int bpLowValue;

  const BloodPressureSelector({
    Key? key,
    required this.highOnChanged,
    required this.bpHighValue,
    required this.lowOnChanged,
    required this.bpLowValue,
  }) : super(key: key);

  @override
  State<BloodPressureSelector> createState() => _BloodPressureSelectorState();
}

class _BloodPressureSelectorState extends State<BloodPressureSelector> {
  late int currentHighValue;
  late int currentLowValue;

  @override
  void initState() {
    super.initState();
    currentHighValue = widget.bpHighValue;
    currentLowValue = widget.bpLowValue;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Text('Systolic (High)'.tr),
                NumberPicker(
                  value: currentHighValue,
                  minValue: 70,
                  maxValue: 250,
                  onChanged: (value) {
                    setState(() {
                      currentHighValue = value;
                    });
                    widget.highOnChanged(value);
                  },
                ),
              ],
            ),
            const Text("/", style: TextStyle(fontSize: 24)),
            Column(
              children: [
                Text('Diastolic (Low)'.tr),
                NumberPicker(
                  value: currentLowValue,
                  minValue: 40,
                  maxValue: 140,
                  onChanged: (value) {
                    setState(() {
                      currentLowValue = value;
                    });
                    widget.lowOnChanged(value);
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}