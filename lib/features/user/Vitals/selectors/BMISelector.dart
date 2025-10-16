import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:numberpicker/numberpicker.dart';

class BMISelector extends StatefulWidget {
  final int height;
  final double weight;
  final ValueChanged<int> onHeightChanged;
  final ValueChanged<double> onWeightChanged;

  const BMISelector({
    Key? key,
    required this.height,
    required this.weight,
    required this.onHeightChanged,
    required this.onWeightChanged,
  }) : super(key: key);

  @override
  State<BMISelector> createState() => _BMISelectorState();
}

class _BMISelectorState extends State<BMISelector> {
  late int _currentHeight;
  late double _currentWeight;

  @override
  void initState() {
    super.initState();
    _currentHeight = widget.height;
    _currentWeight = widget.weight;
  }

  void _onHeightChanged(int newHeight) {
    setState(() {
      _currentHeight = newHeight;
    });
    widget.onHeightChanged(newHeight);
  }

  void _onWeightChanged(double newWeight) {
    setState(() {
      _currentWeight = newWeight;
    });
    widget.onWeightChanged(newWeight);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        Text("Select Height".tr),
        Row(
          children: [
            NumberPicker(
              value: _currentHeight,
              minValue: 50,
              maxValue: 230,
              onChanged: _onHeightChanged,
            ),
            Text("cm"),
          ],
        ),
        Text("Select Weight".tr),
        Row(
          children: [
            DecimalNumberPicker(
              value: _currentWeight,
              minValue: 1,
              maxValue: 200,
              decimalPlaces: 1,
              onChanged: _onWeightChanged,
            ),
            Flexible(child: Text("kg")),
          ],
        ),
      ],
    );
  }
}
