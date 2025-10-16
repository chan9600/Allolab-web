import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/features/user/pregnancy_record/pregnancy_record_list.dart';
import 'package:savemom/model/pregnancy_record.dart';

class CreatePregnancyRecordPage extends StatefulWidget {

  final PregnancyRecord? record;

  const CreatePregnancyRecordPage({Key? key , this.record}) : super(key: key);

  @override
  State<CreatePregnancyRecordPage> createState() => _CreatePregnancyRecordPageState();
}

class _CreatePregnancyRecordPageState extends State<CreatePregnancyRecordPage> {
  final _formKey = GlobalKey<FormState>();
  final _healthIdController = TextEditingController();
  
  DateTime? _lmpDate;
  DateTime? _edDate;
  DateTime? _deliveryDate;
  bool _babyDelivered = false;
  bool _isLoading = false;

    @override
  void initState() {
    super.initState();


    if(widget.record!=null){
      final record = widget.record!;
      _lmpDate = record.lmpDate;
      _edDate = record.edDate;
      _deliveryDate = record.deliveryDate;
      _babyDelivered = record.deliveryDate!=null;

      print(record.id);

      print(record);

      setState(() {
        
      });
    }

  }

  @override
  void dispose() {
    _healthIdController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, String dateType) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      helpText: _getDatePickerHelpText(dateType),
    );
    
    if (picked != null) {
      setState(() {
        switch (dateType) {
          case 'lmp':
            _lmpDate = picked;
            // Automatically calculate expected delivery date (280 days from LMP)
            _edDate = picked.add(const Duration(days: 280));
            break;
          case 'ed':
            _edDate = picked;
            break;
          case 'delivery':
            _deliveryDate = picked;
            // If delivery date is set, mark baby as delivered
            _babyDelivered = true;
            break;
        }
      });
    }
  }

  String _getDatePickerHelpText(String dateType) {
    switch (dateType) {
      case 'lmp':
        return 'Select Last Menstrual Period Date';
      case 'ed':
        return 'Select Expected Delivery Date';
      case 'delivery':
        return 'Select Actual Delivery Date';
      default:
        return 'Select Date';
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select Date';
    return "${date.day}/${date.month}/${date.year}";
  }

  Future<void> _savePregnancyRecord() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_lmpDate == null || _edDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select both LMP Date and Expected Delivery Date'.tr),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // If baby is delivered but no delivery date is set, show error
    if (_babyDelivered && _deliveryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select delivery date if baby is delivered'.tr),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Create the pregnancy record object matching your DB schema
    final pregnancyRecord = {
      'lmpDate': _lmpDate!.toIso8601String(),
      'edDate': _edDate!.toIso8601String(),
      'deliveryDate': _deliveryDate?.toIso8601String(),
      "user_id" : Get.find<GlobalUserController>().id!
    };

    

    APIResponse req ;

    if(widget.record==null){
     req = await PregnancyApi.createPregnancyRecord(pregnancyRecord);
    }else{
      pregnancyRecord["id"] = widget.record?.id;
      req = await PregnancyApi.updatePregnancyRecord(pregnancyRecord);
    }

    if(req.success){

          
    ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(
        content: Text(req.detail.tr),
        backgroundColor: Colors.green,
      ),
    );

    Get.off(()=> PregnancyRecordsListPage());
    }else{
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(req.detail.tr),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isLoading = false;
      });

    }

  }

  Widget _buildDateField({
    required String label,
    required DateTime? selectedDate,
    required VoidCallback onTap,
    required IconData icon,
    bool isOptional = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: getPrimaryColor(context)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        label.tr,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      if (isOptional)
                        Text(
                          ' (Optional)'.tr,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(selectedDate),
                    style: TextStyle(
                      fontSize: 16,
                      color: selectedDate == null ? Colors.grey.shade500 : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.calendar_today, color: Colors.grey.shade400, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    String? helperText,
    bool isOptional = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label + (isOptional ? ' (Optional)'.tr : ''),
        helperText: helperText,
        prefixIcon: Icon(icon, color: getPrimaryColor(context)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.pink.shade400, width: 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        widget.record == null ?
         Text('Create Pregnancy Record'.tr):
          Text('Edit Pregnancy Record'.tr)
         ,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // const Text(
            //   'Health Record Information',
            //   style: TextStyle(
            //     fontSize: 20,
            //     fontWeight: FontWeight.bold,
            //     color: Colors.black87,
            //   ),
            // ),
            // const SizedBox(height: 16),
            
            // _buildTextField(
            //   label: 'Health Record ID',
            //   controller: _healthIdController,
            //   icon: Icons.medical_information,
            //   keyboardType: TextInputType.text,
            //   helperText: 'Link this pregnancy record to an existing health record',
            //   isOptional: true,
            // ),
            // const SizedBox(height: 24),
            
            // const Text(
            //   'Pregnancy Dates',
            //   style: TextStyle(
            //     fontSize: 20,
            //     fontWeight: FontWeight.bold,
            //     color: Colors.black87,
            //   ),
            // ),
            // const SizedBox(height: 16),
            
            _buildDateField(
              label: 'Last Menstrual Period (LMP) Date',
              selectedDate: _lmpDate,
              onTap: () => _selectDate(context, 'lmp'),
              icon: Icons.event,
            ),
            const SizedBox(height: 16),
            
            _buildDateField(
              label: 'Expected Delivery Date',
              selectedDate: _edDate,
              onTap: () => _selectDate(context, 'ed'),
              icon: Icons.child_care,
            ),
            
            if (_babyDelivered) ...[
              const SizedBox(height: 16),
              _buildDateField(
                label: 'Actual Delivery Date',
                selectedDate: _deliveryDate,
                onTap: () => _selectDate(context, 'delivery'),
                icon: Icons.baby_changing_station,
              ),
            ],
            
            const SizedBox(height: 24),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.baby_changing_station, color: Colors.pink.shade400),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Baby Delivered'.tr,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        if (_babyDelivered)
                          Text(
                            'Please set the actual delivery date above'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _babyDelivered,
                    onChanged: (bool value) {
                      setState(() {
                        _babyDelivered = value;
                        if (!value) {
                          _deliveryDate = null;
                        }
                      });
                    },
                    activeColor: Colors.pink.shade400,
                  ),
                ],
              ),
            ),
            
            if (_lmpDate != null && _edDate != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.pink.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pregnancy Summary'.tr,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gestational Age: ${DateTime.now().difference(_lmpDate!).inDays ~/ 7} weeks'.tr,
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      'Days until due date: ${_edDate!.difference(DateTime.now()).inDays} days'.tr,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 32),
            
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _savePregnancyRecord,
                style: ElevatedButton.styleFrom(
                  backgroundColor: getPrimaryColor(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    :  Text(
                        'Submit'.tr,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}