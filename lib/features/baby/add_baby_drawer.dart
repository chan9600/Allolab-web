import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'dart:io';

import 'package:get/utils.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/baby/baby_record_list.dart';
import 'package:savemom/model/baby_record.dart';
import 'package:savemom/model/entity.dart';
import 'package:savemom/utils/image_utils.dart';

class AddBabyRecordPage extends StatefulWidget {
  BabyRecord? record;
  AddBabyRecordPage({
    Key? key,
    this.record
  }) : super(key: key);

  @override
  _AddBabyRecordPageState createState() => _AddBabyRecordPageState();
}

class _AddBabyRecordPageState extends State<AddBabyRecordPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  
  // Media files
  List<String> _photoUrls = [];
  List<String> _videoUrls = [];
  List<File> _photoFiles = [];
  List<File> _videoFiles = [];

  Entity? selectedUser;

  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _conditionController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  
  // Form values
  DateTime? deliveryDate;
  String? selectedGender;
  String? selectedBloodGroup;
  

  // Gender options
  final List<String> genderOptions = ['Male', 'Female', 'Other'];
  
  // Blood group options
  final List<String> bloodGroupOptions = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  String? typeOfDelivery;


  @override
  void initState(){
    super.initState();

    final record = widget.record;

    if(record!=null){
      deliveryDate = record.deliveryDate;
      selectedGender = record.gender;
      selectedBloodGroup = record.bloodGroup;
      _photoUrls = record.photo ?? [];
      _videoUrls = record.video ?? [];
      typeOfDelivery = record.typeOfDelivery;
      _nameController.text = record.name;
      _conditionController.text  = record.condition??"";
      _weightController.text = record.weight.toString()??"";

      setState(() {
        
      });

    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _conditionController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      try {
        final babyData = {
          'name': _nameController.text,
          'deliveryDate': deliveryDate?.toIso8601String(),
          'condition': _conditionController.text.isNotEmpty ? _conditionController.text : null,
          'gender': selectedGender,
          'weight': _weightController.text.isNotEmpty ? double.tryParse(_weightController.text) : null,
          'blood_group': selectedBloodGroup,
          'photo': _photoUrls,
          'video': _videoUrls,
          'typeOfDelivery': typeOfDelivery,
          'motherId' : selectedUser?.id
        };

        bool update = widget.record!=null;

        APIResponse req ;
        
        if(widget.record==null){
        req = await PregnancyApi.createBirthRecord(babyData);}
        else{
          babyData["id"] = widget.record?.id;
        req = await PregnancyApi.editBirthRecord(babyData);}


        if(req.success){
          _showSuccessSnackBar(req.detail);
          _resetForm();
          Get.back();
          if(update){
            Get.back();
          }
        }else{
          _showErrorSnackBar(req.detail);
          return;
        }

        
        setState(() => _isLoading = false);
      } catch (e) {
        setState(() => _isLoading = false);
        _showErrorSnackBar("Failed to add baby record: ${e.toString()}");
      }
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _conditionController.clear();
    _weightController.clear();
    setState(() {
      deliveryDate = null;
      selectedGender = null;
      selectedBloodGroup = null;
      _photoUrls.clear();
      _videoUrls.clear();
      _photoFiles.clear();
      _videoFiles.clear();
    });
  }

  Future<void> _pickFile(String type) async {
    try {
      if (type == "photo") {
        final img = await Imageutils.getImageFromGallery(context);
        if (img != null) {
          setState(() {
            _photoUrls.add(img[0] as String);
            _photoFiles.add(img[1] as File);
          });
        }
      } else if (type == "video") {
        final video = await Imageutils.getVideoFromGallery();
        if (video != null) {
          setState(() {
            _videoUrls.add(video[0] as String);
            _videoFiles.add(video[1] as File);
          });
        }
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick $type: ${e.toString()}');
    }
  }

  void _removeMedia(String type, int index) {
    setState(() {
      if (type == "photo") {
        _photoUrls.removeAt(index);
        _photoFiles.removeAt(index);
      } else if (type == "video") {
        _videoUrls.removeAt(index);
        _videoFiles.removeAt(index);
      }
    });
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.tr),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.tr),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }



  @override
  Widget build(BuildContext context) {

      final edit = widget.record != null;


    return Scaffold(
      appBar: AppBar(
        title:!edit ? Text('Add Baby Record'.tr):
        Text('Edit Baby Record'.tr)
        ,
        actions: [
          if(!edit)
          IconButton(
            icon: Icon(Icons.list),
            onPressed: () => Get.to(()=>BabyRecordList()),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMediaUploaders(),
            const SizedBox(height: 24),
            _buildForm(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildMediaUploaders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload Media'.tr,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildFileUploader(
                title: 'Photos'.tr,
                icon: Icons.image,
                type: 'photo',
                fileUrls: _photoUrls,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _buildFileUploader(
                title: 'Videos'.tr,
                icon: Icons.video_library,
                type: 'video',
                fileUrls: _videoUrls,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        _buildUploadedMediaList(),
      ],
    );
  }

  Widget _buildFileUploader({
    required String title,
    required IconData icon,
    required String type,
    required List<String> fileUrls,
  }) {
    return GestureDetector(
      onTap: () => _pickFile(type),
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40),
            SizedBox(height: 8),
            Text(
              'Upload $title'.tr,
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            if (fileUrls.isNotEmpty)
              Container(
                margin: EdgeInsets.only(top: 4),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${fileUrls.length}'.tr,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadedMediaList() {
    List<Widget> mediaWidgets = [];
    
    // Add photos
    for (int i = 0; i < _photoUrls.length; i++) {
      mediaWidgets.add(_buildMediaPreview(_photoUrls[i], 'photo', i));
    }
    
    // Add videos
    for (int i = 0; i < _videoUrls.length; i++) {
      mediaWidgets.add(_buildMediaPreview(_videoUrls[i], 'video', i));
    }
    
    if (mediaWidgets.isEmpty) {
      return SizedBox.shrink();
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Uploaded Media'.tr,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8),
        GridView.count(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 1,
          children: mediaWidgets,
        ),
      ],
    );
  }

  Widget _buildMediaPreview(String url, String type, int index) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (type == "photo")
              CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey.shade200,
                  child: Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey.shade200,
                  child: Icon(Icons.error),
                ),
              )
            else
              Container(
                color: Colors.black87,
                child: Center(
                  child: Icon(Icons.video_file, size: 32, color: Colors.white),
                ),
              ),
            Positioned(
              top: 4,
              right: 4,
              child: _buildRemoveButton(() => _removeMedia(type, index)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemoveButton(VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.close, size: 12, color: Colors.white),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Baby Details'.tr,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),

            if(widget.record==null)
              DropdownSearch<Entity>(
                validator: (value) {
                  if(value==null){
                    return "Select a Mother".tr;
                  }

                  return null;
                },
    selectedItem: selectedUser,
    compareFn: (item1, item2) => true,
    popupProps: PopupProps.modalBottomSheet(
      modalBottomSheetProps: const ModalBottomSheetProps(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      showSearchBox: true,
      searchFieldProps: TextFieldProps(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          hintText: "Search doctor...".tr,
          hintStyle: const TextStyle(color: Colors.grey),
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: getPrimaryColor(context), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
      itemBuilder: (context, item, isDisabled, isSelected) {
        return ListTile(
          title: Text(
            item.name.tr,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Theme.of(context).primaryColor : null,
            ),
          ),
          selected: isSelected,
          selectedTileColor: Theme.of(context).primaryColor.withOpacity(0.1),

          leading: CircleAvatar(
            
            child: renderUserImage(item.image,null),

          ),
        );
      },
      searchDelay: const Duration(milliseconds: 300),
      title: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          "Select Mother".tr,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
    dropdownBuilder: (context, selectedItem) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          selectedItem?.name ?? "".tr,
          style: const TextStyle(fontSize: 16),
        ),
      );
    },
    decoratorProps: DropDownDecoratorProps(
      decoration: InputDecoration(
 
        labelText: "Select Mother".tr,
        // labelStyle: const TextStyle(color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    ),
    items:(filter, loadProps) async {

      final req = await Userapi.getPregnantMothers();

      return req.success
          ? Entity.fromJsonArray(req.items)
          : [];
    } ,
    onChanged: (value) {
      if (value != null) {
        selectedUser = value;

      }
    },
  ),


          SizedBox(height: 16),


                    DropdownSearch<String>(
                      selectedItem: typeOfDelivery,
            onChanged: (value) {
              typeOfDelivery = value;
            },
            items: (filter, infiniteScrollProps) => 
            ["Normal", "Sicarian"]
            ,
            decoratorProps: DropDownDecoratorProps(
              decoration: InputDecoration(
                labelText: "Type of Delivery".tr,
                border: OutlineInputBorder(),
              ),
            ),
            popupProps: PopupProps.menu(
              fit: FlexFit.loose,
              constraints: BoxConstraints(),
            ),

            validator: (value) {
              if(value==null || value.isEmpty){
                return "Select Type of Delivery".tr;
              }
              return null;
            },
          ),

          SizedBox(height: 16),


            DropdownSearch<String>(
              selectedItem: _conditionController.text,
            onChanged: (value) {
              _conditionController.text = value??"";
            },
            items: (filter, infiniteScrollProps) => 
            ["Alive", "Dead"]
            ,
            decoratorProps: DropDownDecoratorProps(
              decoration: InputDecoration(
                labelText: "Birth Condition".tr,
                border: OutlineInputBorder(),
              ),
            ),
            popupProps: PopupProps.menu(
              fit: FlexFit.loose,
              constraints: BoxConstraints(),
            ),
                        validator: (value) {
              if(value==null || value.isEmpty){
                return "Select Baby Birth Condition".tr;
              }
              return null;
            },
          ),

          SizedBox(height: 16),

          
          // Name field
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Baby Name'.tr,
              hintText: 'Enter baby\'s name'.tr,
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 16),

          // Delivery Date
          FormBuilderDateTimePicker(
            initialValue: deliveryDate,
            name: "deliveryDate",
            format: DateFormat("dd MMM yyyy - hh:mm"),
            onChanged: (value) => deliveryDate = value,
            validator: (value) {
              if (value == null) {
                return "Delivery date is required".tr;
              }
              return null;
            },
            lastDate: DateTime.now(),
            decoration: InputDecoration(
              labelText: 'Delivery Date & Time'.tr,
              hintText: 'Select delivery date and time'.tr,
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 16),

          // Gender dropdown
          DropdownSearch<String>(
            selectedItem: selectedGender,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select gender'.tr;
              }
              return null;
            },
            onChanged: (value) {
              selectedGender = value;
            },
            items: (filter, infiniteScrollProps) => genderOptions,
            decoratorProps: DropDownDecoratorProps(
              decoration: InputDecoration(
                labelText: "Gender".tr,
                border: OutlineInputBorder(),
              ),
            ),
            popupProps: PopupProps.menu(
              fit: FlexFit.loose,
              constraints: BoxConstraints(),
            ),
          ),
          SizedBox(height: 16),

          // Weight field
          TextFormField(
            controller: _weightController,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Weight (kg)'.tr,
              hintText: 'Enter baby\'s weight'.tr,
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a valid weight'.tr;
              }
              return null;
            },
          ),
          SizedBox(height: 16),

          // Blood Group dropdown
          DropdownSearch<String>(
            onChanged: (value) {
              selectedBloodGroup = value;
            },
            items: (filter, infiniteScrollProps) => bloodGroupOptions,
            decoratorProps: DropDownDecoratorProps(
              decoration: InputDecoration(
                labelText: "Blood Group".tr,
                border: OutlineInputBorder(),
              ),
            ),
            popupProps: PopupProps.menu(
              fit: FlexFit.loose,
              constraints: BoxConstraints(),
            ),
          ),
          SizedBox(height: 16),

          // // Condition field
          // TextFormField(
          //   controller: _conditionController,
          //   maxLines: 3,
          //   decoration: InputDecoration(
          //     labelText: 'Medical Condition'.tr,
          //     hintText: 'Enter any medical conditions (optional)'.tr,
          //     border: OutlineInputBorder(),
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _isLoading ? null : () {
                if (!(_formKey.currentState?.validate() ?? false)) {
                  return;
                }
                _submitForm();
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text('Submitting...'.tr),
                      ],
                    )
                  : Text( 'Submit'.tr),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: OutlinedButton(
              onPressed: _resetForm,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text('Reset'.tr, style: TextStyle(color: Colors.red)),
            ),
          ),
        ],
      ),
    );
  }
}

// Extension method to capitalize first letter of string
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1)}";
  }
}