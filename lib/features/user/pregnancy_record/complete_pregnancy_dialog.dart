import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:intl/intl.dart';
import 'package:savemom/controllers/globla_user_controller.dart';

class CompletePregnancyDialog extends StatefulWidget {
  final DateTime lmpDate;
  final void Function({required String name, required DateTime deliveryDate, required String deliveryType, String? gender}) onComplete;

  const CompletePregnancyDialog({
    super.key,
    required this.lmpDate,
    required this.onComplete,
  });

  @override
  State<CompletePregnancyDialog> createState() => _CompletePregnancyDialogState();
}

class _CompletePregnancyDialogState extends State<CompletePregnancyDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController(text: "${Get.find<GlobalUserController>().user.name}'s Baby");
  DateTime? _selectedDate;
  String? _selectedDeliveryType = "Delivered";
  String? _selectedGender;

  final List<String> _deliveryTypes = [
    'Delivered',
    'Aborted',
    'Miscarriage',
  ];

  final List<String> _genders = ['Male', 'Female'];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title:  Text('Complete Pregnancy'.tr),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedDeliveryType,
                items: _deliveryTypes
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.tr),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDeliveryType = value;
                  });
                },
                decoration:  InputDecoration(
                  labelText: 'Status'.tr,
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null ? 'Please select Status'.tr : null,
              ),
              if (_selectedDeliveryType == 'Delivered') ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration:  InputDecoration(
                    labelText: 'Baby Name'.tr,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter baby name' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  items: _genders
                      .map((gender) => DropdownMenuItem(
                            value: gender,
                            child: Text(gender.tr),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = value;
                    });
                  },
                  decoration:  InputDecoration(
                    labelText: 'Gender'.tr,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null ? 'Please select gender'.tr : null,
                ),
                const SizedBox(height: 16),
                 Text('Delivery Date'.tr),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate!,
                      firstDate: widget.lmpDate,
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() => _selectedDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_month_outlined),
                            const SizedBox(width: 8),
                            Text(
                              DateFormat('dd-MM-yyyy').format(_selectedDate!),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child:  Text('Cancel'.tr),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              if (_selectedDeliveryType == 'Delivered') {
                widget.onComplete(
                  name: _nameController.text.trim(),
                  deliveryDate: _selectedDate!,
                  deliveryType: _selectedDeliveryType!,
                  gender: _selectedGender,
                );
              } else {
                widget.onComplete(
                  name: '',
                  deliveryDate: DateTime.now(),
                  deliveryType: _selectedDeliveryType!,
                  gender: null,
                );
              }
              Navigator.of(context).pop();
            }
          },
          child:  Text('Complete'.tr),
        ),
      ],
    );
  }
}
