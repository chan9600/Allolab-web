import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/services/firebase.dart';
import 'package:uuid/uuid.dart';

import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';
import 'package:savemom/features/users/controller/users_state.dart';

import 'package:savemom/utils/image_utils.dart';
import 'package:savemom/utils/pincode.dart';

class AddUser extends StatefulWidget {
  AddUser({super.key});

  @override
  State<AddUser> createState() => _AddUserState();
}

class _AddUserState extends State<AddUser> {
  // #region State Variables
  bool loading = false;
  int step = 0;
  bool online = false;
  bool pincodeSearching = false;
  String? imageUrl;
  String? frontImageUrl;
  String? backImageUrl;

  // Text Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final password = TextEditingController();
  final ageController = TextEditingController();
  final genderController = TextEditingController(text: "Female");
  final adline1Controller = TextEditingController();
  final adline2Controller = TextEditingController();
  final cityController = TextEditingController();
  final pincodeController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  final rchIdController = TextEditingController();
  final avgCycleController = TextEditingController();
  final lmpDateController = TextEditingController();
  final edDateController = TextEditingController();

  // Form Keys
  final _formKey = GlobalKey<FormState>();
  final _formKey1 = GlobalKey<FormState>();
  // #endregion

  // #region Controllers/States
  Signupcontroller controller = Get.put(Signupcontroller());
  // #endregion

  // #region Lifecycle Methods
  @override
  void initState() {
    super.initState();
    _checkOnline();
  }

  @override
  void dispose() {
    // Dispose all controllers
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    password.dispose();
    ageController.dispose();
    genderController.dispose();
    adline1Controller.dispose();
    adline2Controller.dispose();
    cityController.dispose();
    pincodeController.dispose();
    heightController.dispose();
    weightController.dispose();
    rchIdController.dispose();
    avgCycleController.dispose();
    lmpDateController.dispose();
    edDateController.dispose();
    super.dispose();
  }
  // #endregion

  // #region Network Check Methods
  Future<bool> _hasInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }

  Future<void> _checkOnline() async {
    final check = await _hasInternet();
    setState(() {
      online = check;
    });
    controller.online = check;
    controller.update();
  }
  // #endregion
  Future<dynamic> askAIJson(String prompt,File image) async {

      dynamic res = json.decode(await OurFirebase.askVertexAi(image, prompt));

      return res;

}

  // #region Image Analysis Methods
  Future<String?> _analyzeImage() async {
    String? imageUrl;
    
    try {
      await Loadingbar.use("Analyzing ID".tr, () async {
        final result = await Imageutils.getImageFromGallery(context);
        
        if (result != null) {
          final image = result[1] as File;
          imageUrl = result[0] as String;
          
          final prompt = _buildAIPrompt();
          final aiResponse = await askAIJson(prompt, image);
          
          if (aiResponse != null) {
            _updateFormWithAIResponse(aiResponse);
          }
        }
      });
    } catch (e) {
      showToast(e.toString(), false);
      return null;
    }
    
    return imageUrl;
  }

  String _buildAIPrompt() {
    return """This is a photo of a mother's government-issued ID. Please extract the data in schema
    {
      'name': string | "",
      'adline1': string | "",
      'adline2': string | "",
      'phone': string | "",
      'city': string | "",
      'pincode': string | "",
      'dob': string (ISO format) | "",
      'validID': boolean (should be valid only if the ID gender is female)
    }
    Return as a JSON object.""";
  }

  void _updateFormWithAIResponse(Map<String, dynamic> response) {
    // Update form fields only if AI response contains non-empty values
    if (response['name']?.isNotEmpty == true) {
      nameController.text = response['name'];
    }
    if (response['adline1']?.isNotEmpty == true) {
      adline1Controller.text = response['adline1'];
    }
    if (response['adline2']?.isNotEmpty == true) {
      adline2Controller.text = response['adline2'];
    }
    if (response['phone']?.isNotEmpty == true) {
      phoneController.text = response['phone'];
    }
    if (response['city']?.isNotEmpty == true) {
      cityController.text = response['city'];
    }
    if (response['pincode']?.isNotEmpty == true) {
      pincodeController.text = response['pincode'];
    }
    
    // Handle date of birth
    if (response['dob']?.isNotEmpty == true) {
      final dob = DateTime.tryParse(response['dob']);
      if (dob != null) {
        final age = ((DateTime.now().difference(dob)).inDays / 365).floor();
        ageController.text = age.toString();
      }
    }
  }
  // #endregion

  // #region Form Submission Methods
  Future<void> _submitForm() async {
    setState(() {
      loading = true;
    });

    try {
      final userData = _buildUserData();
      print('User Data: $userData');
      
      final response = await Userapi.createMothers(userData);
      
      if (response.success) {
        Get.find<UsersState>().fetchUsers();
        Get.back();
      }
      
      showToast(response.detail.tr, response.success);
    } catch (e) {
      showToast(e.toString(), false);
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  Map<String, dynamic> _buildUserData() {
    final random = Random();
    final sixDigitNumber = 100000 + random.nextInt(900000);
    
    return {
      'name': nameController.text,
      'adline1': adline1Controller.text,
      'adline2': adline2Controller.text,
      'image': imageUrl,
      'phone': phoneController.text,
      'email': emailController.text.isEmpty ? null : emailController.text,
      'city': cityController.text,
      'pincode': pincodeController.text,
      'password': sixDigitNumber.toString(),
      'dob': _calculateDateOfBirth(),
      'gender': genderController.text,
      'height': double.tryParse(heightController.text),
      'weight': double.tryParse(weightController.text),
      'rchid': rchIdController.text,
      'averagecyclelength': double.tryParse(avgCycleController.text),
      'lmpdate': _parseLmpDate(),
    };
  }

  String _calculateDateOfBirth() {
    final age = int.tryParse(ageController.text) ?? 18;
    final daysToSubtract = age * 365;
    return DateTime.now()
        .subtract(Duration(days: daysToSubtract))
        .toIso8601String();
  }

  String? _parseLmpDate() {
    if (lmpDateController.text.isEmpty) return null;
    
    try {
      return DateFormat('yyyy-MM-dd')
          .parse(lmpDateController.text)
          .toIso8601String();
    } catch (e) {
      return null;
    }
  }
  // #endregion

  // #region Pincode Search Methods
  Future<void> _onPincodeChanged(String value) async {
    if (value.length == 6) {
      setState(() {
        pincodeSearching = true;
      });

      try {
        final pincodes = await searchPincode(value);
        adline2Controller.text = pincodes.elementAt(0);
        cityController.text = pincodes.elementAt(1);
      } catch (e) {
        showToast(e.toString().tr, false);
        cityController.text = "";
      } finally {
        setState(() {
          pincodeSearching = false;
        });
      }
    }
  }
  // #endregion

  // #region Image Selection Methods
  Future<void> _showImageSelectionBottomSheet() async {
    showModalBottomSheet(
      context: context,
      barrierColor: Colors.transparent,
      builder: (BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 18.0),
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Choose Photo from:".tr,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            _buildImageSourceButton(
              tooltip: "Camera".tr,
              backgroundColor: Colors.amberAccent,
              iconPath: 'assets/General/camera.png',
              onPressed: () => _selectImageFromCamera(),
            ),
            _buildImageSourceButton(
              tooltip: "Gallery".tr,
              backgroundColor: Colors.indigoAccent,
              iconPath: 'assets/General/gallery.png',
              onPressed: () => _selectImageFromGallery(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSourceButton({
    required String tooltip,
    required Color backgroundColor,
    required String iconPath,
    required VoidCallback onPressed,
  }) {
    return FloatingActionButton(
      elevation: 0,
      tooltip: tooltip,
      backgroundColor: backgroundColor,
      onPressed: onPressed,
      child: Image.asset(iconPath, scale: 16),
    );
  }

  Future<void> _selectImageFromCamera() async {
    final result = await Imageutils.getImageFromCamera(context);
    if (result != null) {
      setState(() {
        imageUrl = result[0] as String;
      });
      Navigator.pop(context);
    }
  }

  Future<void> _selectImageFromGallery() async {
    await Loadingbar.use("Uploading".tr, () async {
      final result = await Imageutils.getImageFromGallery(context);
      if (result != null) {
        setState(() {
          imageUrl = result[0] as String;
        });
      }
    });
    Navigator.pop(context);
  }
  // #endregion

  // #region Stepper Control Methods
  void _onStepContinue() async {
    switch (step) {
      case 0:
        setState(() {
          step += 1;
        });
        break;
      case 1:
        if (_formKey.currentState!.validate()) {
          setState(() {
            step += 1;
          });
        }
        break;
      case 2:
        if (_formKey1.currentState!.validate()) {
          await _submitForm();
        }
        break;
    }
  }

  void _onStepCancel() {
    if (step > 0) {
      setState(() {
        step -= 1;
      });
    }
  }

  void _onStepTapped(int index) {
    if (index <= step || _formKey.currentState!.validate()) {
      setState(() {
        step = index;
      });
    }
  }
  // #endregion

  // #region UI Builder Methods
  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: _buildAppBar(),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(
                backgroundColor: Colors.transparent,
              ),
            )
          : _buildStepper(primaryColor),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text("Add Mother".tr),
      actions: [
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: online ? Colors.green : Colors.red,
            borderRadius: BorderRadius.circular(100),
          ),
        ),
        const SizedBox(width: 10),
        Text(online ? "Online".tr : "Offline".tr),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildStepper(Color primaryColor) {
    return Stepper(
      currentStep: step,
      type: StepperType.horizontal,
      controlsBuilder: _buildStepperControls,
      onStepCancel: _onStepCancel,
      onStepContinue: _onStepContinue,
      onStepTapped: _onStepTapped,
      steps: [
        _buildIdStep(primaryColor),
        _buildPersonalStep(),
        _buildAddressStep(),
      ],
    );
  }

  Widget _buildStepperControls(BuildContext context, ControlsDetails details) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          step > 0
              ? OutlinedButton(
                  onPressed: details.onStepCancel,
                  child: Text('CANCEL'.tr),
                )
              : const SizedBox(),
          ElevatedButton(
            onPressed: details.onStepContinue,
            child: Text(step == 2 ? 'SAVE'.tr : 'CONTINUE'.tr),
          ),
        ],
      ),
    );
  }

  Step _buildIdStep(Color primaryColor) {
    return Step(
      isActive: true,
      title: Text("ID".tr),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIdInstructionCard(primaryColor),
          const SizedBox(height: 16),
          _buildIdImageRow(),
          const SizedBox(height: 16),
          _buildMotherImageSection(primaryColor),

          const SizedBox(height: 24),


          _buildPhoneField()
        ],
      ),
    );
  }

  Widget _buildIdInstructionCard(Color primaryColor) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.grey),
      ),
      color: Colors.blueGrey[30],
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Image.asset(
              "assets/icons/scan_aadhar.png",
              height: 100,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Take a Photo of the ID".tr,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                   Text(
                    "Please capture a clear photo of the mother's government-issued ID for verification.".tr,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdImageRow() {
    return Row(
      children: [
        Expanded(
          child: _buildIdImageCard(
            imageUrl: frontImageUrl,
            label: "Front Image".tr,
            onPressed: () async {
              final result = await _analyzeImage();
              if (result != null) {
                setState(() {
                  frontImageUrl = result;
                });
              }
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildIdImageCard(
            imageUrl: backImageUrl,
            label: "Back Image".tr,
            onPressed: () async {
              final result = await _analyzeImage();
              if (result != null) {
                setState(() {
                  backImageUrl = result;
                });
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildIdImageCard({
    required String? imageUrl,
    required String label,
    required VoidCallback onPressed,
  }) {
    return imageUrl == null
        ? Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Colors.grey),
            ),
            color: Colors.blueGrey[30],
            margin: const EdgeInsets.symmetric(vertical: 10),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Center(
                child: TextButton.icon(
                  label: Text(label.tr),
                  icon: const Icon(Icons.add_a_photo),
                  onPressed: onPressed,
                ),
              ),
            ),
          )
        : CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Center(child: const CircularProgressIndicator()),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          );
  }

  Widget _buildMotherImageSection(Color primaryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Capture Mother's Image".tr,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: primaryColor,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.rotationY(pi),
              child: GetBuilder<Signupcontroller>(
                builder: (controller) => renderUserImage(imageUrl, 50),
              ),
            ),
            ElevatedButton(
              onPressed: _showImageSelectionBottomSheet,
              child: Text("Capture Image".tr),
            ),
          ],
        ),

        
      ],
    );
  }

  Step _buildPersonalStep() {
    return Step(
      title: Text("Personal".tr),
      isActive: true,
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNameField(),
            const SizedBox(height: 16),
            _buildPhoneField(),
            const SizedBox(height: 16),
            _buildGenderField(),
            const SizedBox(height: 16),
            _buildAgeField(),
            const SizedBox(height: 16),
            _buildPincodeField(),
          ],
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: nameController,
      decoration: InputDecoration(
        labelText: "Name".tr,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.text,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter name'.tr;
        }
        return null;
      },
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: phoneController,
      maxLength: 10,
      decoration: InputDecoration(
        labelText: "Phone Number".tr,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter phone number'.tr;
        }
        if (value.length != 10) {
          return 'Please enter a valid 10-digit phone number'.tr;
        }
        return null;
      },
    );
  }

  Widget _buildGenderField() {
    return DropdownSearch<String>(
      selectedItem: genderController.text,
      enabled: false,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Please Select Gender".tr;
        }
        return null;
      },
      items: (filter, loadProps) => ["Male", "Female"],
      onChanged: (value) {
        genderController.text = value?.toLowerCase() ?? "";
      },
      decoratorProps: DropDownDecoratorProps(
        decoration: InputDecoration(
          labelText: "Gender".tr,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildAgeField() {
    return TextFormField(
      controller: ageController,
      decoration: InputDecoration(
        labelText: "Age".tr,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter Age'.tr;
        }
        final age = int.tryParse(value);
        if (age == null || age < 10 || age > 100) {
          return 'Please enter a valid age between 10 and 100'.tr;
        }
        return null;
      },
    );
  }

  Widget _buildPincodeField() {
    return TextFormField(
      controller: pincodeController,
      maxLength: 6,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Enter Pincode'.tr;
        }
        if (value.length != 6) {
          return 'Please enter a valid 6-digit pincode'.tr;
        }
        return null;
      },
      decoration: InputDecoration(
        suffix: pincodeSearching
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(),
              )
            : null,
        labelText: "Pincode".tr,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      onChanged: _onPincodeChanged,
    );
  }

  Step _buildAddressStep() {
    return Step(
      title: Text('Address'.tr),
      isActive: true,
      content: Form(
        key: _formKey1,
        child: Column(
          children: [
            _buildAddressField(
              controller: adline1Controller,
              label: "Address Line 1".tr,
            ),
            const SizedBox(height: 16),
            _buildAddressField(
              controller: adline2Controller,
              label: "Address Line 2".tr,
            ),
            const SizedBox(height: 16),
            _buildAddressField(
              controller: cityController,
              label: "City".tr,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label.tr,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.text,
      maxLines: 1,
    );
  }
  // #endregion
}