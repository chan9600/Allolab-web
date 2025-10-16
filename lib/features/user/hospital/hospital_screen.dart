import 'dart:convert';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/Config/image_assets.dart';
import 'package:savemom/features/user/hospital/hospital_list.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/user/hospital_api.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/main_screen.dart';
import 'package:savemom/model/hospital.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HospitalScreen extends StatefulWidget {
  final HospitalModel? hospital;
  const HospitalScreen({super.key, this.hospital});

  @override
  State<HospitalScreen> createState() => _HospitalScreenState();
}

class _HospitalScreenState extends State<HospitalScreen> {
  HospitalModel? _hospital;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyHospital();
  }

  Future<void> _fetchMyHospital() async {
    if (widget.hospital != null) {
      setState(() {
        _hospital = widget.hospital;
        _isLoading = false;
      });
      return;
    }

    final response = await HospitalApi.getMyHopital();

    if (!mounted) return;

    final data = response.item;

    if (data == null) {
      //  final res = await  Get.off(() => const HospitalList());

      //  if(res == true){
      //   setState(() {

      //   });
      //  }
    } else {
      setState(() {
        _hospital = HospitalModel.fromJson(data);

        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildSkeletonLoader();
    }

    // After loading, _hospital is guaranteed to be non-null here.
    final hospital = _hospital!;
    final screenHeight = MediaQuery.of(context).size.height;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: screenHeight * 0.4,
            pinned: true,
            floating: false,
            stretch: true,
            backgroundColor: primaryColor,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Get.back(),
                  tooltip: 'Back',
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: widget.hospital == null
                        ? (_hospital?.image != null &&
                                _hospital!.image!.isNotEmpty
                            ? _hospital!.image!.first
                            : "")
                        : (widget.hospital?.image != null &&
                                widget.hospital!.image!.isNotEmpty
                            ? widget.hospital!.image!.first
                            : ""),
                    fit: BoxFit.cover,
                    errorWidget: (context, error, stackTrace) {
                      // return Container(
                      //   color: Colors.grey[300],
                      //   child: const Center(
                      //     child: Icon(
                      //       Icons.local_hospital,
                      //       color: Colors.grey,
                      //       size: 100,
                      //     ),
                      //   ),
                      // );

                      return Image.asset(
                        ImageAssets.hospitalPlaceholder,
                        fit: BoxFit.cover,
                      );
                    },
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.2),
                          Colors.black.withOpacity(0.7),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Use hospital data from state
                        Text(
                          hospital.name.tr, // Display dynamic hospital name
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                offset: const Offset(0, 2),
                                blurRadius: 4,
                                color: Colors.black.withOpacity(0.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((_hospital!.latitude != "0.0") &&
                        (_hospital!.longitude != "0.0"))
                      _buildInfoCard(
                        context: context,
                        icon: Icons.location_on,
                        title: 'Location'.tr,
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (hospital.adressline1 != null &&
                                hospital.adressline1!.isNotEmpty)
                              Text(hospital.adressline1!.tr,
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.grey)),
                            if (hospital.adressline2 != null &&
                                hospital.adressline2!.isNotEmpty)
                              Text(hospital.adressline2!.tr,
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.grey)),
                            if (hospital.city != null &&
                                hospital.city!.isNotEmpty)
                              Text(hospital.city!.tr,
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.grey)),
                            if (hospital.pincode != null &&
                                hospital.pincode!.isNotEmpty)
                              Text(hospital.pincode!.tr,
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.grey)),
                          ],
                        ),
                        action: ElevatedButton(
                          onPressed: () async {
                            final lat = hospital.latitude;
                            final lng = hospital.longitude;

                            String? query;
                            if (lat != null &&
                                lng != null &&
                                lat.isNotEmpty &&
                                lng.isNotEmpty) {
                              query =
                                  'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
                            } else {
                              // fallback to address string
                              final address = [
                                hospital.adressline1,
                                hospital.adressline2,
                                hospital.city,
                                hospital.pincode
                              ]
                                  .where((e) => e != null && e.isNotEmpty)
                                  .join(", ");
                              query =
                                  'https://www.google.com/maps/search/?api=1&query=' +
                                      Uri.encodeComponent(address);
                            }
                            if (await canLaunchUrl(Uri.parse(query))) {
                              await launchUrl(Uri.parse(query),
                                  mode: LaunchMode.externalApplication);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[50],
                            foregroundColor: Colors.blue[700],
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text('View on Map'.tr),
                        ),
                      ),
                    const SizedBox(height: 16),
                    _buildInfoCard(
                      context: context,
                      icon: Icons.access_time,
                      title: 'Working Hours'.tr,
                      content: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mon-Sun: 24 Hours'.tr, // Example working hours
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Open Now'.tr,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.green[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildContactCard(context, hospital.contact),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      // floatingActionButton:widget.hospital!=null ? null : ElevatedButton.icon(
      //   onPressed: () {

      //     Get.to(() => const HospitalList());
      //   },
      //   icon: const Icon(Icons.refresh, size: 20),
      //   label: Text(
      //     'Change Default'.tr,
      //     style: const TextStyle(
      //       fontSize: 14,
      //       fontWeight: FontWeight.w600,
      //     ),
      //   ),
      //   style: ElevatedButton.styleFrom(
      //     backgroundColor: primaryColor,
      //     foregroundColor: Colors.white,
      //     shape: RoundedRectangleBorder(
      //       borderRadius: BorderRadius.circular(12),
      //     ),
      //   ),
      // ),
    );
  }

  Widget _buildSkeletonLoader() {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  // Helper widget for building reusable info cards.
  Widget _buildInfoCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Widget content,
    Widget? action,
  }) {
    // ... (This method remains unchanged)
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context).primaryColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.tr,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                content,
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 12),
            action,
          ],
        ],
      ),
    );
  }

  Widget _buildContactCard(BuildContext context, String phoneNumber) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.phone,
                color: Theme.of(context).primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Contact Information'.tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.phone_outlined, color: Colors.pink[300], size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  phoneNumber.isEmpty ? "-----------" : phoneNumber,
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
              ),
              // if (phoneNumber.isNotEmpty)
              //   ElevatedButton(
              //     onPressed: () async {
              //       final uri = Uri.parse('tel:$phoneNumber');
              //       if (await canLaunchUrl(uri)) {
              //         await launchUrl(uri);
              //       }
              //     },
              //     style: ElevatedButton.styleFrom(
              //       backgroundColor: Theme.of(context).primaryColor,
              //       foregroundColor: Colors.white,
              //       padding: const EdgeInsets.symmetric(
              //           horizontal: 24, vertical: 12),
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(8),
              //       ),
              //     ),
              //     child: Text('Call Now'.tr),
              //   ),
            ],
          ),
          const SizedBox(height: 12),
          if (_hospital!.website != null && _hospital!.website!.isNotEmpty)
            Row(
              children: [
                Icon(Icons.language, color: Colors.pink[300], size: 20),
                const SizedBox(width: 12),
                SizedBox(
                  width: 200,
                  child: AutoSizeText(
                    _hospital!.website ?? "-----------",
                    maxFontSize: 16,
                    maxLines: 1,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
