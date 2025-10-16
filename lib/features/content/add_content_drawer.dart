import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'dart:io';

import 'package:get/utils.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/components/snackbar.dart';

import 'package:savemom/features/analytics/contentAnalysis.dart';
import 'package:savemom/features/analytics/content_list_page.dart';
import 'package:savemom/features/live/all_live_stream.dart';
import 'package:savemom/features/live/create_live.dart';
import 'package:savemom/utils/image_utils.dart';

class ContentType {
  final int id;
  final String contentType;

  ContentType({required this.id, required this.contentType});

  factory ContentType.fromJson(Map<String, dynamic> json) {
    return ContentType(
      id: json['id'],
      contentType: json['contentType'],
    );
  }
}

class AddContentListDrawer extends StatefulWidget {
  const AddContentListDrawer({
    Key? key,
  }) : super(key: key);

  @override
  _AddContentListDrawerState createState() => _AddContentListDrawerState();
}

class _AddContentListDrawerState extends State<AddContentListDrawer> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  List<ContentType> _contentTypes = [];
  String? _imageUrl;
  String? _videoUrl;
  File? _imageFile;
  File? _videoFile;


  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  final TextEditingController _viewTypeController = TextEditingController();

  ContentType? selectedContentType;
  
  final actionText = TextEditingController();
  final actionUrl = TextEditingController();

  DateTime? expirationDateTime;


  @override
  void initState() {
    super.initState();
    _fetchContentTypes();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _fetchContentTypes() async {
    setState(() => _isLoading = true);
    
    try {
      final req = await Contentapi.getContentTypes();

      if(req.success){

        List<ContentType> ls = [];

        req.items.forEach((v){
          ls.add(ContentType.fromJson(v));
        });

        _contentTypes = ls;

        setState(() {
          
        });

      }else{

        showToast("Failed to Fetch Content Types", false);


      }
        _isLoading = false;

    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to load content types');
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      
      try {

        

        
        final contentData = {
          'title': _titleController.text,
          'description': _descriptionController.text,
          'category': _categoryController.text,
          'imageurl': _imageUrl,
          'videoUrl': _videoUrl,
          'typeid': selectedContentType?.id,
          'viewType': _viewTypeController.text.toLowerCase(),
          'action_text':actionText.text,
          'action_url':actionUrl.text,
          'expiration':expirationDateTime?.toIso8601String()
        };

        // print(contentData);

        final req = await Contentapi.createContent(contentData);

        if(req.success){
        _showSuccessSnackBar(req.detail);


        _resetForm();



        }else{

        _showErrorSnackBar(req.detail);


        }
        
        setState(() => _isLoading = false);
      } catch (e) {
        setState(() => _isLoading = false);
        _showErrorSnackBar("Failed to add content");

      }
    }
  }


  void _resetForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _descriptionController.clear();
    _categoryController.clear();
    _viewTypeController.clear();
    setState(() {
      _imageUrl = null;
      _videoUrl = null;
      _imageFile = null;
      _videoFile = null;
    });
  }

  Future<void> _pickFile(String type) async {
    try {
      if(type=="image"){

        final img = await Imageutils.getImageFromGallery(context);

        if(img!=null){
        _imageUrl = img[0] as String;
        _imageFile = img[1] as File;

        }
        

      }else{

                final img = await Imageutils.getVideoFromGallery();

        if(img!=null){
        _videoUrl = img[0] as String;
        _videoFile = img[1] as File;

        }


      }

      setState(() {
        
      });
    } catch (e) {
      _showErrorSnackBar('Failed to pick $type: ${e.toString()}');
    }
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

    final primaryColor = Theme.of(context).primaryColor;

      return  Scaffold(
          appBar: AppBar(
            title: Text('Content'.tr),
            // actions: [
            //   TextButton.icon(onPressed: (){

            //     Get.to(()=>MediaAnalyticsPage());

            //   }, icon: Icon(Icons.analytics_outlined),

            //   label: Text("My Content".tr),
              
            //   ),

            //        TextButton.icon(onPressed: (){

            //     Get.to(()=>BroadcasterLiveStreamsPage());

            //   }, icon: Icon(Icons.live_tv),

            //   label: Text("Live".tr),
              
            //   ),
            // ],
          ),
          body: _isLoading && _contentTypes.isEmpty
              ? Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFileUploaders(),
                      const SizedBox(height: 24),
                      _buildForm(),
                    ],
                  ),
                ),
          bottomNavigationBar: _buildBottomBar(),
        );
  }

  Widget _buildFileUploaders() {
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
                title: 'Video'.tr,
                icon: Icons.video_library,
                type: 'video',
                fileUrl: _videoUrl,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _buildFileUploader(
                title: 'Image'.tr,
                icon: Icons.image,
                type: 'image',
                fileUrl: _imageUrl,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFileUploader({
    required String title,
    required IconData icon,
    required String type,
    String? fileUrl,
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
        child: fileUrl != null
            ? _buildFilePreview(fileUrl, type)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 40, ),
                  SizedBox(height: 8),
                  Text(
                    'Upload $title'.tr,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFilePreview(String url, String type) {
    if (type == 'image') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
            ),
            Positioned(
              top: 8,
              right: 8,
              child: _buildRemoveButton(() {
                setState(() {
                  _imageUrl = null;
                  _imageFile = null;
                });
              }),
            ),
          ],
        ),
      );
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              color: Colors.black87,
              child: Center(
                child: Icon(Icons.video_file, size: 40, color: Colors.white),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: _buildRemoveButton(() {
                setState(() {
                  _videoUrl = null;
                  _videoFile = null;
                });
              }),
            ),
          ],
        ),
      );
    }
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
            'Content Details'.tr,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          TextFormField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: 'Title'.tr,
              hintText: 'Enter the title'.tr
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a title'.tr;
              }
              return null;
            },
          ),
          SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: 'Description'.tr,
              hintText: 'Enter the description'.tr,

            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a description'.tr;
              }
              if (value.length < 10) {
                return 'Description must be at least 10 characters'.tr;
              }
              return null;
            },
          ),
          // SizedBox(height: 16),
          // TextFormField(
          //   controller: _categoryController,
          //   decoration: InputDecoration(
          //     labelText: 'Category',
          //     hintText: 'Enter the category',
          //   ),
          //   validator: (value) {
          //     if (value == null || value.isEmpty) {
          //       return 'Please enter a category';
          //     }
          //     return null;
          //   },
          // ),
          SizedBox(height: 16),
          // TextFormField(
          //   controller: _contentTypeController,
          //   decoration: InputDecoration(
          //     labelText: 'Content Type',
          //     hintText: 'Select content type',
          //     suffixIcon: PopupMenuButton<String>(
          //       icon: Icon(Icons.arrow_drop_down),
          //       onSelected: (String value) {
          //         _contentTypeController.text = value;
          //       },
          //       itemBuilder: (BuildContext context) {
          //         return _contentTypes.map<PopupMenuItem<String>>((ContentType type) {
          //           return PopupMenuItem(
          //             value: type.contentType,
          //             child: Text(type.contentType),
          //           );
          //         }).toList();
          //       },
          //     ),
          //   ),
          //   readOnly: true,
          //   validator: (value) {
          //     if (value == null || value.isEmpty) {
          //       return 'Please select a content type';
          //     }
          //     return null;
          //   },
          // ),
          

                  DropdownSearch<ContentType>(
                    validator: (value) {

                      if (selectedContentType == null ) {
                        return 'Please enter a description'.tr;
                      }
                      
                      return null;
                    },
                                          
                  // key: dropDownKey,
                  onChanged:(value) {
                    selectedContentType = value;
                  },
                  items: (filter, infiniteScrollProps) =>
                      _contentTypes,
                      compareFn: (item1, item2) => item1.id == item2.id,
                  decoratorProps: DropDownDecoratorProps(
                    decoration: InputDecoration(
                      labelText: "Category Type".tr,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  popupProps: PopupProps.menu(
                      fit: FlexFit.loose, constraints: BoxConstraints(),
                      itemBuilder: (context, item, isDisabled, isSelected) => 
                      ListTile(title: Text(item.contentType.tr))
                      ),
                      dropdownBuilder: (context, selectedItem) {
                        return Text(selectedItem?.contentType??"".tr);
                      },
                ),
          
          SizedBox(height: 16),

                              DropdownSearch<String>(
                  onChanged: (value) {
                    if(value!=null){
                  _viewTypeController.text = value;
                  }

                  },
                  items: (filter, infiniteScrollProps) =>
                      ['Avatar', 'Banner', 'Reels', "Status","Live"],
                  decoratorProps: DropDownDecoratorProps(
                    decoration: InputDecoration(
                      labelText: "Card Type".tr,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  popupProps: PopupProps.menu(
                      fit: FlexFit.loose, constraints: BoxConstraints()),
                ),
                  
          
          SizedBox(height: 16),

              FormBuilderDateTimePicker(name: "dateTimePicker",
              format: DateFormat(("dd MM yyyy - hh:mm")),
              onChanged: (value) => expirationDateTime = value,
              validator: (value) {

                if((_viewTypeController.text=="Reels" || _viewTypeController.text=="Live")
                && (value==null))
                {return "Expiration Date and Time Required".tr;}
                return null;
              },

              firstDate: DateTime.now(),

            decoration: InputDecoration(
              labelText: 'Expiration DateTime'.tr,
              hintText: 'Select the Expiration Date and Time'.tr,

            ),
              ),


          SizedBox(height: 16),


          if (_imageFile == null && _videoFile == null)
            ...[Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'Please upload at least one media file (image or video)'.tr,
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          SizedBox(height: 16),
            
            ],



                    Text(
            'Action Details'.tr,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),



                             TextFormField(
            controller: actionText,
            decoration: InputDecoration(
              labelText: 'Action Text'.tr,
              hintText: 'Enter the Action Text'.tr
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a text'.tr;
              }
              return null;
            },
          ),


          SizedBox(height: 16),



                                       TextFormField(
            controller: actionUrl,
            decoration: InputDecoration(
              labelText: 'Action URL'.tr,
              hintText: 'Enter the Action URL'.tr
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a url';
              }
              return null;
            },
          ),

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
                // Check if form is valid first
                if (!(_formKey.currentState?.validate() ?? false)) {
                  return;
                }
                
                // Check for media uploads
                if (_imageFile == null && _videoFile == null) {
                  _showErrorSnackBar('Please upload at least one media file');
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
                  : Text('Submit'.tr),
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