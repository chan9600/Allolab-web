import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DropDownCustom extends StatelessWidget {
  final List<String> options;
  final String label;
  final Function(String?) onChanged;
  final String? value;


  const DropDownCustom({super.key,required this.options, required this.label,required this.onChanged,required this.value});

  @override
  Widget build(BuildContext context) {
    return DropdownSearch<String>(
      selectedItem: value,
      items: (filter, loadProps) => options,
      compareFn: (item1, item2) => false,
      decoratorProps: DropDownDecoratorProps(
        decoration: InputDecoration(labelText: label.tr),
      ),

      popupProps: PopupProps.menu(
          fit: FlexFit.tight,
          constraints: BoxConstraints(maxHeight: (70*options.length).toDouble())
      ),


      onChanged:(value) => onChanged(value),
      
    );
  }
}