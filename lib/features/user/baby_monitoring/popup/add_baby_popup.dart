import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/user/baby_api.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';

class AddBabyPopup extends StatefulWidget {
  final Function onBabyAdded;
  const AddBabyPopup({super.key, required this.onBabyAdded});

  @override
  State<AddBabyPopup> createState() => _AddBabyPopupState();
}

class _AddBabyPopupState extends State<AddBabyPopup> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  DateTime? _birthDate;
  String? _gender;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(Icons.cancel_outlined, size: 25, color: Color(0xff474A57)),
                        ),
                      ],
                    ),
                    Text(
                      'Hello, Parent!'.tr,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Please provide your baby\'s details to get personalized care'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Baby's Name".tr),
                      SizedBox(height: 5),
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.person_outline, color: primaryColor),
                          contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                          hintText: 'Enter baby\'s name'.tr,
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xff969BAB)),
                            borderRadius: BorderRadius.circular(10)),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xff969BAB)),
                            borderRadius: BorderRadius.circular(10)),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Please enter a name'.tr : null,
                      ),
                      SizedBox(height: 16),
                      Text("Birth Date".tr),
                      SizedBox(height: 5),
                      InkWell(
                        onTap: _selectBirthDate,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                          decoration: BoxDecoration(
                            border: Border.all(color: Color(0xff969BAB)),
                            borderRadius: BorderRadius.circular(10),
                            color: theme.colorScheme.surface,
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today_outlined, color: Color(0xffFF626F)),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _birthDate == null ? 'dd-mm-yyyy'.tr : _formatDate(_birthDate!),
                                  style: TextStyle(
                                    color: _birthDate == null ? theme.colorScheme.onSurface.withOpacity(0.5) : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text("The day your baby was born".tr, style: TextStyle(color: Color(0xff969BAB), fontSize: 12)),
                      SizedBox(height: 16),
                      Text("Gender".tr),
                      SizedBox(height: 5),
                      DropdownButtonFormField<String>(
                        value: _gender,
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.wc, color: primaryColor),
                          contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                          hintText: 'Select gender'.tr,
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xff969BAB)),
                            borderRadius: BorderRadius.circular(10)),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xff969BAB)),
                            borderRadius: BorderRadius.circular(10)),
                        ),
                        items: [
                          _buildDropdownItem('Male', Icons.male),
                          _buildDropdownItem('Female', Icons.female),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _gender = value;
                          });
                        },
                        validator: (value) => value == null ? 'Please select a gender'.tr : null,
                      ),
                      SizedBox(height: 40),
                      Center(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _addBaby,
                          style: ElevatedButton.styleFrom(
                            fixedSize: Size(250, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 2,
                          ),
                          child: _isLoading
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text('Add Baby'.tr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        child,
      ],
    );
  }

  DropdownMenuItem<String> _buildDropdownItem(String value, IconData icon) {
    return DropdownMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(value.tr),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _selectBirthDate() async {
    // Dismiss keyboard first
    FocusScope.of(context).unfocus();
    
    await Future.delayed(const Duration(milliseconds: 100));
    
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(Duration(days: 365 * 3)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Theme.of(context).primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
      });
    }
  }

  void _addBaby() async {
    // Dismiss keyboard first
    FocusScope.of(context).unfocus();
    
    if (_formKey.currentState!.validate() && _birthDate != null) {
      setState(() {
        _isLoading = true;
      });

      try {
        await Loadingbar.use("Adding Baby".tr, () async {
          final response = await BabyApi.createBabyUser(
            {
              'name': _nameController.text,
              'deliveryDate': _birthDate!.toIso8601String(),
              'gender': _gender!.toLowerCase(),
            }
          );

          if (response.success) {
            Navigator.of(context).pop();
            widget.onBabyAdded();
          }

            showToast(response.detail.tr,response.success);

        });
        
    
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else if (_birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:  Text('Please select a birth date'.tr),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 10,
            left: 10,
            right: 10,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}