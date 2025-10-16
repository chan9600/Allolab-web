import 'package:flutter/cupertino.dart';
import 'package:numberpicker/numberpicker.dart';

class BloodSaturationSelector extends StatefulWidget {
  final double value;
  final Function(double) onChange;

  const BloodSaturationSelector({
    Key? key,
    required this.value,
    required this.onChange,
  }) : super(key: key);

  @override
  State<BloodSaturationSelector> createState() => _BloodSaturationSelectorState();
}

class _BloodSaturationSelectorState extends State<BloodSaturationSelector> {
  late double _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        Row(
          children: [
            DecimalNumberPicker(
              value: _currentValue,
              minValue: 40,
              itemHeight: 32,
              maxValue: 100,
              decimalPlaces: 1,
              onChanged: (val) {
                setState(() {
                  _currentValue = val;
                });
                widget.onChange(val);
              },
            ),
            const Flexible(child: Text("%")),
          ],
        ),
      ],
    );
  }
}
