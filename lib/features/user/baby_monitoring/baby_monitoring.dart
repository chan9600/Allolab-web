import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/components/reusable/list_tile.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/user/baby_monitoring/baby_immunization_list.dart';
import 'package:savemom/features/user/baby_monitoring/baby_milestone_list.dart';
import 'package:savemom/features/user/baby_monitoring/popup/add_baby_popup.dart';
import 'package:savemom/features/user/pregnancy_monitoring/baby/baby_info_horizontal_tile.dart';
import 'package:savemom/model/baby_record.dart';
import 'package:savemom/utils/image_utils.dart';
import 'package:savemom/features/user/baby_monitoring/no_baby_records_page.dart';
import 'package:localstorage/localstorage.dart';

class BabyMonitoring extends StatefulWidget {
  final String userId;
  final String? selectedBabyId;
  const BabyMonitoring({super.key, required this.userId, this.selectedBabyId});

  @override
  State<BabyMonitoring> createState() => _BabyMonitoringState();
}

class _BabyMonitoringState extends State<BabyMonitoring> {
  List<BabyRecord> _babyRecords = [];
  bool _isLoading = true;
  BabyRecord? _selectedBaby;

  static const String _selectedBabyIdKey = 'selected_baby_id';

  @override
  void initState() {
    super.initState();
    if (widget.selectedBabyId != null && widget.selectedBabyId!.isNotEmpty) {
      _fetchBabyRecords(selectedId: widget.selectedBabyId);
    } else {
      _restoreSelectedBabyId();
    }
  }

  Future<void> _restoreSelectedBabyId() async {
    final storedId = localStorage.getItem(_selectedBabyIdKey);
    await _fetchBabyRecords(selectedId: storedId);
  }

  Future<void> _fetchBabyRecords({String? selectedId}) async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await PregnancyApi.getBirthRecords(widget.userId);
      if (response.success) {
        final List<dynamic> items = response.items ?? [];
        final records = items.map((item) => BabyRecord.fromJson(item)).toList();
        BabyRecord? selected;
        if (selectedId != null && selectedId.isNotEmpty) {
          selected = records.firstWhereOrNull((r) => r.id == selectedId);
        }
        setState(() {
          _babyRecords = records;
          _selectedBaby =
              selected ?? (records.isNotEmpty ? records.last : null);
          _isLoading = false;
        });
      } else {
        setState(() {
          _babyRecords = [];
          _selectedBaby = null;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateBabyPhoto(String imageUrl) async {
    if (_selectedBaby == null) return;

    try {
      // Update the baby record with new photo
      final response = await PregnancyApi.editBirthRecord({
        'id': _selectedBaby!.id,
        'profilePic': imageUrl, // Assuming profilePic is a list of strings
      });

      if (response.success) {
        // Update local state
        setState(() {
          _selectedBaby = BabyRecord(
            id: _selectedBaby!.id,
            deliveryDate: _selectedBaby!.deliveryDate,
            condition: _selectedBaby!.condition,
            gender: _selectedBaby!.gender,
            weight: _selectedBaby!.weight,
            entityId: _selectedBaby!.entityId,
            photo: _selectedBaby!.photo,
            video: _selectedBaby!.video,
            bloodGroup: _selectedBaby!.bloodGroup,
            name: _selectedBaby!.name,
            typeOfDelivery: _selectedBaby!.typeOfDelivery,
            profilePic: imageUrl, // Update profilePic with new image URL
          );
        });
        showToast("Baby photo updated successfully!".tr, true);
      } else {
        showToast("Failed to update baby photo".tr, false);
      }
    } catch (e) {
      showToast("Error updating photo: ${e.toString()}".tr, false);
    }
  }

  Future<void> _updateBabyInfo(
      String name, String gender, DateTime birthDate) async {
    if (_selectedBaby == null) return;

    try {
      // Update the baby record with new info
      final response = await PregnancyApi.editBirthRecord({
        'id': _selectedBaby!.id,
        'name': name,
        'gender': gender,
        'deliveryDate': birthDate.toIso8601String(),
      });

      if (response.success) {
        // Update local state
        setState(() {
          _selectedBaby = BabyRecord(
            id: _selectedBaby!.id,
            deliveryDate: birthDate,
            condition: _selectedBaby!.condition,
            gender: gender,
            weight: _selectedBaby!.weight,
            entityId: _selectedBaby!.entityId,
            photo: _selectedBaby!.photo,
            video: _selectedBaby!.video,
            bloodGroup: _selectedBaby!.bloodGroup,
            name: name,
            typeOfDelivery: _selectedBaby!.typeOfDelivery,
            profilePic: _selectedBaby!.profilePic,
          );
        });
        showToast("Baby information updated successfully!".tr, true);
      } else {
        showToast("Failed to update baby information".tr, false);
      }
    } catch (e) {
      showToast("Error updating information: ${e.toString()}".tr, false);
    }
  }

  void _showEditBabyDialog(BuildContext context) {
    if (_selectedBaby == null) return;

    final TextEditingController nameController =
        TextEditingController(text: _selectedBaby!.name);
    String selectedGender = _selectedBaby!.gender?.toLowerCase() ?? 'male';
    DateTime selectedDate = _selectedBaby!.deliveryDate;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Edit Baby Information'.tr),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Name field
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Baby Name'.tr,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Gender selection
                    DropdownButtonFormField<String>(
                      value: selectedGender.capitalizeFirst,
                      decoration: InputDecoration(
                        labelText: 'Gender'.tr,
                        border: OutlineInputBorder(),
                      ),
                      items: ['Male', 'Female'].map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value.tr),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setDialogState(() {
                            selectedGender = newValue.toLowerCase();
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    // Birth date selection
                    InkWell(
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null && picked != selectedDate) {
                          setDialogState(() {
                            selectedDate = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Birth Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'
                                  .tr,
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Icon(Icons.calendar_today),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel'.tr),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) {
                      showToast("Please enter a name".tr, false);
                      return;
                    }
                    Navigator.of(context).pop();
                    await _updateBabyInfo(
                      nameController.text.trim(),
                      selectedGender,
                      selectedDate,
                    );
                  },
                  child: Text('Update'.tr),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _onAddBaby() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      isDismissible: true,
      useSafeArea: true,
      builder: (context) {
        return AddBabyPopup(
          onBabyAdded: () async {
            await _fetchBabyRecords();
          },
        );
      },
    );
  }

  int selectAppBarTap = 0;
  PageStorageBucket storageBucket = PageStorageBucket();
  Widget selectPageView = SizedBox();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        
        title: Text('Baby Monitoring'.tr),
        actions: [
          Container(),
          if (_selectedBaby != null && _babyRecords.length > 1)
            TextButton.icon(
              icon: const Icon(Icons.switch_account),
              label: Text('Switch Baby'.tr),
              onPressed: () => _showSwitchBabyDialog(),
            ),
        ],
      ),
      endDrawer: Drawer(
        shape: RoundedRectangleBorder(),
        child: PageStorage(bucket: storageBucket, child: selectPageView!),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _selectedBaby == null
              ? noBabyPage(context, _fetchBabyRecords)
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        _buildBabyProfileImageSection(context),
                        const SizedBox(height: 20),
                        BabyInfoHorizontalTile(
                          birthDate: _selectedBaby!.deliveryDate,
                          gender: _selectedBaby!.gender!,
                          age: _calculateBabyAge(_selectedBaby!.deliveryDate),
                        ),
                        const SizedBox(height: 20),
                        Builder(builder: (context) {
                          return buildStandardTile(
                            "icons/immunization.png",
                            "Vaccine",
                            "View Baby's Immunization List",
                            Get.width < 600
                                ? () {
                                    Get.to(() => BabyImmunizationList(
                                          baby_record_id: _selectedBaby!.id,
                                          user_id: widget.userId,
                                        ));
                                  }
                                : () {
                                    Scaffold.of(context).openEndDrawer();
                                   setState(() {
                                      selectPageView = BabyImmunizationList(
                                      baby_record_id: _selectedBaby!.id,
                                      user_id: widget.userId,
                                    );
                                   });
                                  },
                            context,
                          );
                        }),
                        // const SizedBox(height: 10),
                        // Builder(
                        //   builder: (context) {
                        //     return buildStandardTile(
                        //       "icons/achieve.png",
                        //       "Milestones",
                        //       "View Baby's Regular Milestones",
                        //       Get.width < 600
                        //             ? () {
                        //         Get.to(() =>
                        //             BabyMilestoneList(birthId: _selectedBaby!.id));
                        //       }: () {
                        //                 Scaffold.of(context).openEndDrawer();
                        //                setState(() {
                        //                   selectPageView = BabyMilestoneList(birthId: _selectedBaby!.id);
                        //                });
                        //               },
                        //       context,
                        //     );
                        //   }
                        // ),
                      ],
                    ),
                  ),
                ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: _onAddBaby,
      //   icon: const Icon(Icons.add),
      //   label: const Text('Add Baby'),
      //   backgroundColor: Theme.of(context).primaryColor,
      // ),
    );
  }

  Widget _buildBabyProfileImageSection(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Stack(
            alignment: AlignmentDirectional.bottomEnd,
            children: [
              GestureDetector(
                onTap: () => _showImagePreview(context),
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(64),
                    border: Border.all(
                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                      width: 3,
                    ),
                  ),
                  child: ClipOval(
                    child: _selectedBaby?.profilePic != null
                        ? CachedNetworkImage(
                            imageUrl: _selectedBaby!.profilePic!,
                            width: 128,
                            height: 128,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              width: 128,
                              height: 128,
                              color: Colors.grey[200],
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              width: 128,
                              height: 128,
                              color: Colors.grey[200],
                              child: Image.asset(
                                "assets/General/baby.png",
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        : Container(
                            width: 128,
                            height: 128,
                            color: Colors.grey[200],
                            child: Image.asset(
                              "assets/General/baby.png",
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: IconButton(
                  icon: const Icon(Icons.camera_alt_rounded,
                      color: Colors.white, size: 20),
                  onPressed: () => _showImageUploadOptions(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _selectedBaby?.name ?? 'Baby'.tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showEditBabyDialog(context),
                child: Icon(
                  Icons.edit,
                  size: 20,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showImagePreview(BuildContext context) {
    if (_selectedBaby?.profilePic != null &&
        _selectedBaby!.profilePic!.isNotEmpty) {
      showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: "Close",
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (context, animation, secondaryAnimation) {
          return GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              color: Colors.black.withOpacity(0.95),
              width: double.infinity,
              height: double.infinity,
              child: Center(
                child: Hero(
                  tag: "baby_profile_pic",
                  child: CachedNetworkImage(
                    imageUrl: _selectedBaby!.profilePic!,
                    fit: BoxFit.contain,
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height,
                    placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[200],
                      child: Image.asset(
                        "assets/General/baby.png",
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
  }

  void _showImageUploadOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Update Baby Photo".tr,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    FloatingActionButton(
                      elevation: 0,
                      backgroundColor: Colors.amberAccent,
                      onPressed: () async {
                        // Navigator.pop(context);
                        await _uploadImageFromCamera();
                      },
                      child: Image.asset(
                        'assets/General/camera.png',
                        scale: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text("Camera".tr, style: TextStyle(fontSize: 12)),
                  ],
                ),
                Column(
                  children: [
                    FloatingActionButton(
                      elevation: 0,
                      backgroundColor: Colors.indigoAccent,
                      onPressed: () async {
                        // Navigator.pop(context);
                        await _uploadImageFromGallery();
                      },
                      child: Image.asset(
                        'assets/General/gallery.png',
                        scale: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text("Gallery".tr, style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _uploadImageFromCamera() async {
    try {
      final result = await Imageutils.getImageFromCamera(context);
      if (result != null && result.isNotEmpty) {
        final imageUrl = result[0] as String;
        await _updateBabyPhoto(imageUrl);
      }
    } catch (e) {
      showToast("Error uploading image: ${e.toString()}".tr, false);
    }
  }

  Future<void> _uploadImageFromGallery() async {
    try {
      await Loadingbar.use("Uploading Photo".tr, () async {
        final result = await Imageutils.getImageFromGallery(context);
        if (result != null && result.isNotEmpty) {
          final imageUrl = result[0] as String;
          await _updateBabyPhoto(imageUrl);
        }
      });
    } catch (e) {
      showToast("Error uploading image: ${e.toString()}".tr, false);
    }
  }

  void _showSwitchBabyDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Switch Baby'.tr),
          content: SizedBox(
            width: 100,
            height: 200,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _babyRecords.length,
              itemBuilder: (context, index) {
                final record = _babyRecords[index];
                return ListTile(
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundImage: record.profilePic != null &&
                            record.profilePic!.isNotEmpty
                        ? CachedNetworkImageProvider(record.profilePic!)
                        : AssetImage("assets/General/baby.png")
                            as ImageProvider,
                  ),
                  title: Text(record.name.tr,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Row(
                    children: [
                      if (record.gender != null)
                        Row(
                          children: [
                            Icon(
                              record.gender!.toLowerCase() == 'male'
                                  ? Icons.male
                                  : Icons.female,
                              color: record.gender!.toLowerCase() == 'male'
                                  ? Colors.blue
                                  : Colors.pink,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              record.gender!.capitalizeFirst ?? '',
                              style: TextStyle(
                                color: record.gender!.toLowerCase() == 'male'
                                    ? Colors.blue
                                    : Colors.pink,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  trailing: _selectedBaby?.id == record.id
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : null,
                  onTap: () async {
                    setState(() {
                      _selectedBaby = record;
                    });
                    // Store selected baby ID in local storage
                    localStorage.setItem(_selectedBabyIdKey, record.id);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'.tr),
            ),
          ],
        );
      },
    );
  }

  String _calculateBabyAge(DateTime birthDate) {
    final now = DateTime.now();
    final duration = now.difference(birthDate);
    final years = duration.inDays ~/ 365;
    final months = (duration.inDays % 365) ~/ 30;
    final days = (duration.inDays % 365) % 30;
    if (years > 0) {
      return '$years yr${years > 1 ? 's' : ''} $months mo';
    } else if (months > 0) {
      return '$months mo $days d';
    } else {
      return '$days d';
    }
  }
}
