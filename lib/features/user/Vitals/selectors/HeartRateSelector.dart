import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';

class HeartRateSelector extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const HeartRateSelector({
    Key? key,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<HeartRateSelector> createState() => _HeartRateSelectorState();
}

class _HeartRateSelectorState extends State<HeartRateSelector> {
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
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        Row(
          children: [
            NumberPicker(
              value: _currentValue,
              minValue: 30,
              itemHeight: 32,
              maxValue: 150,
              onChanged: _onValueChanged,
            ),
            const Flexible(child: Text("BPM")),
          ],
        ),
      ],
    );
  }
}
