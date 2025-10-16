import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/api_base.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/show_custom_dialog.dart';
import 'package:savemom/components/skeleton/skeleton_pregnancy_list.dart';
import 'package:savemom/components/snackbar.dart';

 Future<APIResponse> fetchBabyImmunizations(pregnancyId) async {

  final req = await newGetRequest("/immunization/schedule/baby/$pregnancyId");

  return req;

}

 Future<APIResponse> takeMotherImmunizations(data) async {

  final req = await newPostRequest("/immunization/schedule/baby/take_immunization",data);

  return req;

}


class BabyImmunizationList extends StatefulWidget {
  final String baby_record_id;
  final String user_id;
  const BabyImmunizationList({super.key, required this.baby_record_id, required this.user_id });

  @override
  State<BabyImmunizationList> createState() => _MotherImmunizationListState();
}

class _MotherImmunizationListState extends State<BabyImmunizationList> {
  List<MotherImmunization> immunizations = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchImmunizations();
  }

  Future<void> fetchImmunizations() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final response = await fetchBabyImmunizations(widget.baby_record_id);

      if (response.success) {
        setState(() {
          immunizations = MotherImmunization.fromJsonList(response.items);
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load immunizations');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to fetch immunizations: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  String _getDateStatus(MotherImmunization immunization) {
    if (immunization.vaccinationDate != null) {
      return 'Completed';
    }
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(immunization.expectedDate.year, 
                                immunization.expectedDate.month, 
                                immunization.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;
    
    if (difference < 0) {
      return 'Overdue (${difference.abs()} days ago)';
    } else if (difference == 0) {
      return 'Due Today';
    } else {
      return 'Due in $difference days';
    }
  }

  Color _getStatusColor(MotherImmunization immunization, BuildContext context) {
    if (immunization.vaccinationDate != null) {
      return Colors.green;
    }
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(immunization.expectedDate.year, 
                                immunization.expectedDate.month, 
                                immunization.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;
    
    if (difference < 0) {
      return Colors.red;
    } else if (difference == 0) {
      return Colors.orange;
    } else if (difference <= 7) {
      return Colors.amber;
    } else {
      return getPrimaryColor(context);
    }
  }

  IconData _getStatusIcon(MotherImmunization immunization) {
    if (immunization.vaccinationDate != null) {
      return Icons.vaccines;
    }
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(immunization.expectedDate.year, 
                                immunization.expectedDate.month, 
                                immunization.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;
    
    if (difference < 0) {
      return Icons.warning;
    } else if (difference == 0) {
      return Icons.schedule;
    } else {
      return Icons.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Baby Immunizations'.tr,
        ),
      ),
      body: isLoading
          ? SkeletonPregnancyList()
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                      const SizedBox(height: 16),
                      Text('Error'.tr, style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(errorMessage!.tr, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(onPressed: fetchImmunizations, child: const Text('Retry')),
                    ],
                  ),
                )
              : immunizations.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.vaccines_outlined, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text('No immunizations found'.tr, style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          Text('Your immunization schedule will appear here'.tr, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: fetchImmunizations,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: immunizations.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final immunization = immunizations[index];
                          final statusColor = _getStatusColor(immunization, context);
                          final statusIcon = _getStatusIcon(immunization);
                          final statusText = _getDateStatus(immunization);
                          final isCompleted = immunization.vaccinationDate != null;
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                 mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Icon(statusIcon,
                                            color: statusColor, size: 24),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                          children: [
                                            Text(immunization.vaccineName,
                                                style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.black87)),
                                            const SizedBox(height: 2),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Text('Immunization'.tr,
                                                      style: TextStyle(
                                                          fontSize: 13,
                                                          color: Colors.grey[600])),
                                                ),
                                                Column(
                                                  children: [
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                              horizontal: 8,
                                                              vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: statusColor
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            BorderRadius.circular(6),
                                                      ),
                                                      child: Text(
                                                        statusText.tr,
                                                        style: TextStyle(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: statusColor),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today_outlined,
                                          size: 16, color: Colors.grey[600]),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Expected : ${_formatDate(immunization.expectedDate)}'
                                            .tr,
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[800]),
                                      ),
                                    ],
                                  ),
                                  if (isCompleted) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.check_circle,
                                            size: 16, color: Colors.green),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Completed: ${_formatDate(immunization.vaccinationDate!)}'
                                              .tr,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.green,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  if (!isCompleted) ...[
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () =>
                                            _showMarkTakenDialog(immunization),
                                        icon: const Icon(
                                            Icons.check_circle_outline,
                                            size: 18),
                                        label: Text('Mark as Taken'.tr),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: statusColor,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showMarkTakenDialog(MotherImmunization immunization) {
    showCustomDialog(
      context: context,
      title: "Mark Immunization as Taken",
      subtitle: "Are you sure you want to mark '${immunization.vaccineName}' as taken?",
      onActionPressed: () {
        Loadingbar.use("Taking Immunization...".tr, () async {
          final req = await takeMotherImmunizations({
            "user_id": widget.user_id,
            "immunization_id": immunization.id,
            "id": immunization.id,
          });

          showToast(req.detail.tr, req.success);

          if (req.success) {
            Navigator.of(context, rootNavigator: true).pop();
            fetchImmunizations();
          }
        });
      },
    );
  }
}

class MotherImmunization {
  final String id;
  final String vaccineName;
  final DateTime expectedDate;
  final DateTime? vaccinationDate;
  final String? pregnancy_id;

  MotherImmunization({
    required this.id,
    required this.vaccineName,
    required this.expectedDate,
    required this.pregnancy_id,
    this.vaccinationDate,
  });

  factory MotherImmunization.fromJson(Map<String, dynamic> json) {
    return MotherImmunization(
      id: json['id'] as String,
      vaccineName: json['vaccine_name'] as String,
      expectedDate: DateTime.parse(json['expected_date']),
      vaccinationDate: json['vaccination_date'] != null
          ? DateTime.tryParse(json['vaccination_date'])
          : null,
      pregnancy_id: json['pregnancy_id'] as String?,
    );
  }

  static List<MotherImmunization> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => MotherImmunization.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vaccine_name': vaccineName,
      'expected_date': expectedDate.toIso8601String(),
      'vaccination_date': vaccinationDate?.toIso8601String(),
    };
  }
}