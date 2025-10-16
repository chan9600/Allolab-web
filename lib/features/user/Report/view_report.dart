import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:savemom/api/requests/report_api.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/show_custom_dialog.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/features/user/Report/EditReport.dart';
import 'package:savemom/features/user/selfscreening/list_self_screening.dart';

class ViewReport extends StatelessWidget {
  final Map<String, dynamic> reportDetails;

  const ViewReport({super.key, required this.reportDetails});

  void deleteReport() async {
    bool req = await ReportApi.deleteReport(reportDetails["id"]);

    if (req) {
      Get.back();
      Get.back();
      showToast("Deleted Successfully !".tr, true);
    } else {
      showToast("Unable to Delete !".tr, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> details = reportDetails["detail"] ?? {};

    return Scaffold(
      appBar: AppBar(
        title: Text('Report Details'.tr),
        elevation: 0,
        actions: [
          IconButton(
              onPressed: () async {
                await showCustomDialog(
                    context: context,
                    title: "Delete Report".tr,
                    subtitle: "Are you sure to delete this report ?".tr,
                    onActionPressed: () async {
                      await Loadingbar.use("Deleting Report".tr, deleteReport);
                      Navigator.of(context).pop();
                    });
              },
              icon: const Icon(Icons.delete)),
          IconButton(
              onPressed: () => Get.to(() => EditReport(
                    reportDetails: reportDetails,
                  )),
              icon: const Icon(Icons.edit)),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            GestureDetector(
              onTap: () => _showFullScreenImage(context),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                ),
                child: Stack(
                  children: [
                    Center(
                      child: CachedNetworkImage(
                        imageUrl: reportDetails['imageUrl'] ?? "",
                        fit: BoxFit.cover,
                        errorWidget: (context, error, stackTrace) =>
                            Icon(Icons.error, size: 40, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.zoom_in, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Details Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Report Type
                  Text(
                    "${reportDetails['report_type']}".tr ??
                        'Unknown Report Type'.tr,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),

                  // Date and Phone
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.calendar_today,
                          title: 'Date'.tr,
                          content: _formatDate(reportDetails['createdAt']),
                        ),
                      ),
                      SizedBox(width: 16),
                      // Expanded(
                      //   child: _buildInfoCard(
                      //     icon: Icons.phone,
                      //     title: 'Phone',
                      //     content: reportDetails['phone'] ?? 'N/A',
                      //   ),
                      // ),
                    ],
                  ),
                  SizedBox(height: 16),

                  // Description
                  _buildSection(
                    title: 'Description'.tr,
                    content: reportDetails['description'] == null ||
                            reportDetails['description'] == ""
                        ? 'No description available'.tr
                        : reportDetails['description'],
                  ),
                  SizedBox(height: 16),

                  // Details
                  if (details.isNotEmpty) ...[
                    Text(
                      'Test Results'.tr,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    ...details.entries
                        .map((entry) => _buildDetailItem(
                              key: entry.key,
                              value: entry.value.toString(),
                            ))
                        .toList(),
                    SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  title.tr,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Text(
              content.tr,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.tr,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Text(
          content.tr,
          style: TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildDetailItem({required String key, required String value}) {
    // Convert the key to a more readable format
    String formattedKey = key
        .split(RegExp('(?=[A-Z])'))
        .map((word) => word.toUpperCase())
        .join(' ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              formattedKey.tr,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value.tr,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  void _showFullScreenImage(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog.fullscreen(
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(
                child: reportDetails['imageUrl'] != null
                    ? CachedNetworkImage(imageUrl: reportDetails['imageUrl'])
                    : Text("Image Not Uploaded".tr),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: IconButton(
                icon: Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Report'.tr),
        content: Text('Are you sure you want to delete this report?'.tr),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('CANCEL'.tr),
          ),
          TextButton(
            onPressed: () {
              // Implement delete functionality
              Navigator.pop(context);
            },
            child: Text('DELETE'.tr, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1)}";
  }
}
