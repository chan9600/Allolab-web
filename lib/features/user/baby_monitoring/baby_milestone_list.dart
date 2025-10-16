import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/user/baby_api.dart';
import 'package:savemom/components/skeleton/skeleton_pregnancy_list.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/Config/Colors.dart';

// Milestone model class
class BabyMilestone {
  final int id;
  final DateTime expectedDate;
  final String milestone;
  final String description;
  final DateTime? completed;

  BabyMilestone({
    required this.id,
    required this.expectedDate,
    required this.milestone,
    required this.description,
    this.completed,
  });

  factory BabyMilestone.fromJson(Map<String, dynamic> json) {
    return BabyMilestone(
      id: json['id'] as int,
      expectedDate: DateTime.parse(json['expected_date']),
      milestone: json['milestone'] as String? ?? '',
      description: json['description'] as String? ?? '',
      completed: json['completed'] != null ? DateTime.parse(json['completed']) : null,
    );
  }

  static List<BabyMilestone> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => BabyMilestone.fromJson(json)).toList();
  }
}

class BabyMilestoneList extends StatefulWidget {
  final String birthId;
  const BabyMilestoneList({super.key, required this.birthId});

  @override
  State<BabyMilestoneList> createState() => _BabyMilestoneListState();
}

class _BabyMilestoneListState extends State<BabyMilestoneList> {
  List<BabyMilestone> milestones = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchMilestones();
  }

  Future<void> fetchMilestones() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final response = await BabyApi.getBabyMileStones(widget.birthId);

      if (response.success) {
        setState(() {
          milestones = BabyMilestone.fromJsonList(response.items);
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load milestones');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to fetch milestones: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  String _getDateStatus(BabyMilestone milestone) {
    if (milestone.completed != null) {
      return 'Completed';
    }
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(milestone.expectedDate.year, 
                                milestone.expectedDate.month, 
                                milestone.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;
    
    if (difference < 0) {
      return 'Overdue (${difference.abs()} days ago)';
    } else if (difference == 0) {
      return 'Due Today';
    } else {
      return 'Due in $difference days';
    }
  }

  Color _getStatusColor(BabyMilestone milestone) {
    if (milestone.completed != null) {
      return Colors.green;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(milestone.expectedDate.year, 
                                milestone.expectedDate.month, 
                                milestone.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;
    if (difference < 0) {
      return Colors.red;
    } else if (difference == 0) {
      return Colors.orange;
    } else if (difference <= 7) {
      return Colors.amber;
    } else {
      // Use app primary color instead of blue
      return getPrimaryColor(context);
    }
  }

  IconData _getStatusIcon(BabyMilestone milestone) {
    if (milestone.completed != null) {
      return Icons.celebration;
    }
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(milestone.expectedDate.year, 
                                milestone.expectedDate.month, 
                                milestone.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;
    
    if (difference < 0) {
      return Icons.warning;
    } else if (difference == 0) {
      return Icons.schedule;
    } else {
      return Icons.pending;
    }
  }

  void _showMarkCompletedDialog(BabyMilestone milestone) {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    ).then((selectedDate) {
      if (selectedDate != null) {
        _markMilestoneCompleted(milestone, selectedDate);
      }
    });
  }

  Future<void> _markMilestoneCompleted(BabyMilestone milestone, DateTime completedDate) async {
    try {
      
      final req = await BabyApi.markMilestoneCompleted(
        milestone.id,
        completedDate.toIso8601String()
      );

      if(req.success){
          fetchMilestones();
      }


      showToast(req.detail.tr, req.success);


    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to mark milestone: $e'.tr)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text('Baby Milestones'.tr),
      ),
      body: isLoading
          ? const SkeletonPregnancyList()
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
                      ElevatedButton(onPressed: fetchMilestones, child: const Text('Retry')),
                    ],
                  ),
                )
              : milestones.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.child_care, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text('No milestones found'.tr, style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          Text('Your baby\'s milestone schedule will appear here'.tr, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: fetchMilestones,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: milestones.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final milestone = milestones[index];
                          final statusColor = _getStatusColor(milestone);
                          final statusIcon = _getStatusIcon(milestone);
                          final statusText = _getDateStatus(milestone);
                          final isCompleted = milestone.completed != null;
                          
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
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(statusIcon, color: statusColor, size: 24),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              milestone.milestone.isNotEmpty ? milestone.milestone : 'Milestone ${milestone.id}',
                                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                                            ),
                                            const SizedBox(height: 2),
                                            Text('Development Milestone'.tr, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          statusText.tr,
                                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: statusColor),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (milestone.description.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      milestone.description.tr,
                                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                    ),
                                  ],
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey[600]),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Expected: ${_formatDate(milestone.expectedDate)}'.tr,
                                        style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                                      ),
                                    ],
                                  ),
                                  if (isCompleted) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.check_circle, size: 16, color: Colors.green),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Completed: ${_formatDate(milestone.completed!)}'.tr,
                                          style: const TextStyle(fontSize: 14, color: Colors.green, fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (!isCompleted) ...[
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () => _showMarkCompletedDialog(milestone),
                                        icon: const Icon(Icons.check_circle_outline, size: 18),
                                        label: const Text('Mark as Completed'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: statusColor,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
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
}