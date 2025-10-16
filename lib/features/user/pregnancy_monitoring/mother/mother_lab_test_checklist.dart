import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/user/lab_routes.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/skeleton/skeleton_card_list.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/user/Report/LoadReportByID.dart';
import 'package:savemom/features/user/Report/add_report.dart';

class MotherLabTestChecklist extends StatefulWidget {
  final String user_id;
  final bool showAppBar;
  const MotherLabTestChecklist(
      {super.key, required this.user_id, this.showAppBar = true});

  @override
  State<MotherLabTestChecklist> createState() => _MotherLabTestChecklistState();
}

class _MotherLabTestChecklistState extends State<MotherLabTestChecklist> {
  Widget selectPageView = SizedBox();
  List<LabTestChecklistItem> checkLists = [];
  bool isLoading = true;
  String filterType = 'All'; // 'All', 'Required', 'Optional'

  @override
  void initState() {
    super.initState();
    _loadChecklistData();
  }

  void _loadChecklistData() async {
    try {
      final result = await LabRoutes.getMotherReportCheckList(widget.user_id);

      if (result.success) {
        final List<dynamic> responseData = result.items;
        setState(() {
          checkLists = responseData.map((v) {
            return LabTestChecklistItem.fromJson(v);
          }).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
      print(result.items);
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error loading checklist: $e'.tr);
    }
  }

  String _getDateStatus(LabTestChecklistItem item) {
    if (item.completedDate != null) {
      return 'Completed';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(
        item.expectedDate.year, item.expectedDate.month, item.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;

    if (difference < 0) {
      return 'Missed (${difference.abs()} days ago)';
    } else if (difference == 0) {
      return 'Due Today';
    } else {
      return 'Due in $difference days';
    }
  }

  Color _getStatusColor(LabTestChecklistItem item, BuildContext context) {
    if (item.completedDate != null) {
      return Colors.green;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(
        item.expectedDate.year, item.expectedDate.month, item.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;

    if (difference < 0) {
      return Colors.red;
    } else if (difference == 0) {
      return Colors.orange;
    } else if (difference <= 7) {
      return Colors.amber[600]!;
    } else {
      return getPrimaryColor(context);
    }
  }

  IconData _getStatusIcon(LabTestChecklistItem item) {
    if (item.completedDate != null) {
      return Icons.check_circle;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(
        item.expectedDate.year, item.expectedDate.month, item.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;

    if (difference < 0) {
      return Icons.error;
    } else if (difference == 0) {
      return Icons.schedule;
    } else {
      return Icons.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    // Filtering logic
    List<LabTestChecklistItem> filteredChecklists = checkLists;
    if (filterType == 'Required') {
      filteredChecklists = checkLists.where((i) => i.required == true).toList();
    } else if (filterType == 'Optional') {
      filteredChecklists =
          checkLists.where((i) => i.required == false).toList();
    }

    return Scaffold(
      endDrawer: Drawer(
        shape: RoundedRectangleBorder(),
        child: selectPageView,
      ),
      backgroundColor: Colors.grey[50],
      appBar: widget.showAppBar
          ? AppBar(
            actions: [Container()],
              title: Text('Mother Lab Test Checklist'.tr),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 1,
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Text('Filter: '.tr,
                    style: TextStyle(fontWeight: FontWeight.w500)),
                DropdownButton<String>(
                  value: filterType,
                  items: [
                    DropdownMenuItem(value: 'All', child: Text('All'.tr)),
                    DropdownMenuItem(
                        value: 'Required', child: Text('Required Only'.tr)),
                    DropdownMenuItem(
                        value: 'Optional', child: Text('Optional Only'.tr)),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => filterType = val);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? const SkeletonCardList()
                : filteredChecklists.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.assignment_outlined,
                                  size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 24),
                              Text('No lab tests found'.tr,
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[800])),
                              const SizedBox(height: 8),
                              Text(
                                  'Your lab test checklist will appear here'.tr,
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.grey[600]),
                                  textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          setState(() {
                            isLoading = true;
                          });
                          _loadChecklistData();
                        },
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: filteredChecklists.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = filteredChecklists[index];
                            final statusColor = _getStatusColor(item, context);
                            final statusIcon = _getStatusIcon(item);
                            final statusText = _getDateStatus(item);
                            final isCompleted = item.completedDate != null;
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          // Icon/avatar
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color:
                                                  statusColor.withOpacity(0.1),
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
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        item.reportName.tr,
                                                        style: const TextStyle(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                Colors.black87),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    item.required
                                                        ? Row(
                                                            children: [
                                                              Icon(Icons.star,
                                                                  color: Colors
                                                                      .orange,
                                                                  size: 16),
                                                              const SizedBox(
                                                                  width: 2),
                                                              Text(
                                                                  'Required'.tr,
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                          12,
                                                                      color: Colors
                                                                          .orange,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500)),
                                                            ],
                                                          )
                                                        : Row(
                                                            children: [
                                                              Icon(
                                                                  Icons
                                                                      .info_outline,
                                                                  color: Colors
                                                                      .blue,
                                                                  size: 16),
                                                              const SizedBox(
                                                                  width: 2),
                                                              Text(
                                                                  'Optional'.tr,
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                          12,
                                                                      color: Colors
                                                                          .blue,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500)),
                                                            ],
                                                          ),
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
                                                Text('Lab Test'.tr,
                                                    style: TextStyle(
                                                        fontSize: 13,
                                                        color:
                                                            Colors.grey[600])),
                                              ],
                                            ),
                                          ),
                                          // Status badge
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color:
                                                  statusColor.withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              statusText.tr,
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w500,
                                                  color: statusColor),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                  Icons.calendar_today_outlined,
                                                  size: 16,
                                                  color: Colors.grey[600]),
                                              const SizedBox(width: 8),
                                              Text(
                                                  'Expected :'.tr +
                                                      ' ${_formatDate(item.expectedDate)}'
                                                          .tr,
                                                  style: TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.grey[800])),
                                            ],
                                          ),
                                          if (isCompleted) ...[
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Icon(Icons.check_circle,
                                                    size: 16,
                                                    color: Colors.green),
                                                const SizedBox(width: 8),
                                                Text(
                                                    '${_formatDate(item.completedDate!)}',
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.green,
                                                        fontWeight:
                                                            FontWeight.w500)),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      if (item.report_id != null &&
                                          item.report_id!.isNotEmpty)
                                        Row(
                                          children: [
                                            Expanded(
                                              child: ElevatedButton.icon(
                                                onPressed: width < 600
                                                    ? () {
                                                        Get.to(() =>
                                                            Loadreportbyid(
                                                                id: item
                                                                    .report_id!));
                                                      }
                                                    : () {
                                                        Scaffold.of(context)
                                                            .openEndDrawer();
                                                        setState(() {
                                                          selectPageView =
                                                              Loadreportbyid(
                                                                  id: item
                                                                      .report_id!);
                                                        });
                                                      },
                                                icon: const Icon(
                                                    Icons.visibility,
                                                    size: 18),
                                                label: Text('View Report'.tr),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: statusColor,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 12),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (!isCompleted)
                                        Row(
                                          children: [
                                            Expanded(
                                              child: ElevatedButton.icon(
                                                onPressed: width < 600
                                                    ? () async {
                                                        await Get.to(
                                                            () => AddReport(
                                                                  checklistId:
                                                                      item.id,
                                                                  checklistName:
                                                                      item.reportName,
                                                                  userId: widget
                                                                      .user_id,
                                                                ));
                                                        _loadChecklistData();
                                                      }
                                                    : () {
                                                        Scaffold.of(context)
                                                            .openEndDrawer();
                                                        setState(() {
                                                          selectPageView =
                                                              AddReport(
                                                            checklistId:
                                                                item.id,
                                                            checklistName:
                                                                item.reportName,
                                                            userId:
                                                                widget.user_id,
                                                          );
                                                        });
                                                      },
                                                icon: const Icon(Icons.upload,
                                                    size: 18),
                                                label: Text('Upload Report'.tr),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: statusColor,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 12),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ));
                          },
                        ),
                      ),
          )
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showMarkCompleteDialog(LabTestChecklistItem item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Mark as Complete'.tr),
          content: Text('Mark "${item.reportName}" as completed?'.tr),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancel'.tr),
            ),
            ElevatedButton(
              onPressed: () {
                Loadingbar.use("Marking as taken".tr, () async {
                  final req =
                      await LabRoutes.markMotherReportCheckListTake(item.id);

                  if (req.success) {
                    _loadChecklistData();
                    Navigator.of(context).pop();

                    showToast(req.detail.tr, req.success);
                  } else {
                    showTextToast(req.detail.tr, req.success, context);
                  }
                });
              },
              child: Text('Mark Complete'.tr),
            ),
          ],
        );
      },
    );
  }
}

class LabTestChecklistItem {
  final String id;
  final String reportName;
  final DateTime expectedDate;
  final DateTime? completedDate;
  final String? report_id;
  final bool required;

  LabTestChecklistItem({
    required this.id,
    required this.reportName,
    required this.expectedDate,
    this.completedDate,
    this.report_id,
    required this.required,
  });

  factory LabTestChecklistItem.fromJson(Map<String, dynamic> json) {
    return LabTestChecklistItem(
      id: json['id'] as String,
      reportName: json['reportName'] as String,
      expectedDate: DateTime.parse(json['expected_date'] as String),
      completedDate: json['completed_date'] != null
          ? DateTime.tryParse(json['completed_date'] as String)
          : null,
      report_id: json['report_id'] as String?,
      required: json['required'] ?? true,
    );
  }
}
