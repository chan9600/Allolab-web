import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/user/baby_api.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/main_screen.dart';
import 'package:savemom/features/user/pregnancy_record/create_pregnancy_list.dart';
import 'package:savemom/features/user/pregnancy_record/complete_pregnancy_dialog.dart';
import 'package:savemom/model/pregnancy_record.dart';

class PregnancyRecordViewPage extends StatelessWidget {
  final PregnancyRecord pregnancyRecord;


  const PregnancyRecordViewPage({
    super.key,
    required this.pregnancyRecord,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    return Scaffold(
      appBar: AppBar(
        title: Text('Pregnancy Record'.tr),
      ),
      floatingActionButton: pregnancyRecord.status.toLowerCase() == 'active'
          ? FloatingActionButton.extended(
              backgroundColor: primaryColor,
              icon: const Icon(Icons.check_circle_outline),
              label: Text('Complete Pregnancy'.tr),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => CompletePregnancyDialog(
                    lmpDate: pregnancyRecord.lmpDate,
                    onComplete:({required deliveryDate, required deliveryType, gender, required name}) {
                      
                      Loadingbar.use('Completing Pregnancy'.tr, () async {
                        final req = await PregnancyApi.createBirthRecord(
                          {
                            "motherId": Get.find<GlobalUserController>().user.id,
                            "status": deliveryType.toLowerCase(),
                            "deliveryDate": deliveryDate.toIso8601String(),
                            "gender": gender,
                            "name": name,
                          }
                        );

                        if (req.success) {
                          Get.find<MainController>().loadProfileData();
                          Get.off(()=> MainScreen());
                        }
                        

                    },
                  );
                    }
                  )
                );
              },
            )
          : null,
      body: Container(
        // color: primaryColor.withOpacity(0.04),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusCard(context),
              const SizedBox(height: 16),
              _buildDateInfoCard(),
              const SizedBox(height: 16),
              if(pregnancyRecord.status == "active" || pregnancyRecord.status == "delivered")
              _buildCalculatedInfoCard(),
            ],
          ),
        ),
      ),
    );
  }

  // Removed _showCompletePregnancyDialog; now handled by CompletePregnancyDialog

  Widget _buildStatusCard(BuildContext context) {
    Color statusColor = _getStatusColor(context);
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [statusColor.withOpacity(0.1), statusColor.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Icon(
                _getStatusIcon(),
                size: 48,
                color: statusColor,
              ),
              const SizedBox(height: 12),
              Text(
                pregnancyRecord.status.toUpperCase().tr,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Date Information'.tr,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 16),
            _buildDateRow('Last Menstrual Period', pregnancyRecord.lmpDate, Icons.calendar_today),
            const SizedBox(height: 12),
            _buildDateRow('Expected Delivery Date', pregnancyRecord.edDate, Icons.baby_changing_station),
            const SizedBox(height: 12),
            if (pregnancyRecord.createdAt != null) ...[
            _buildDateRow('Record Created', pregnancyRecord.createdAt!, Icons.add_circle_outline),],
            if (pregnancyRecord.deliveryDate != null) ...[
              const SizedBox(height: 12),
              _buildDateRow('Delivery Date', pregnancyRecord.deliveryDate!, Icons.child_care),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCalculatedInfoCard() {
    int currentWeeks = _calculateCurrentWeeks();
    int totalDays = _calculateTotalDays();
    int remainingDays = _calculateRemainingDays();

    print(currentWeeks);
    print(totalDays);
    print(remainingDays);

    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pregnancy Progress'.tr,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 16),
            if (pregnancyRecord.status.toLowerCase() == 'active') ...[
              _buildProgressRow('Current Week', '$currentWeeks weeks', Icons.schedule),
              const SizedBox(height: 12),
              _buildProgressRow('Days Pregnant', '$totalDays days', Icons.today),
              const SizedBox(height: 12),
              _buildProgressRow('Days Remaining', '$remainingDays days', Icons.hourglass_bottom),
              const SizedBox(height: 16),
              _buildProgressBar(totalDays, 280), // 280 days = 40 weeks
            ] else if (pregnancyRecord.deliveryDate != null) ...[
              _buildProgressRow('Pregnancy Duration', '${pregnancyRecord.deliveryDate!.difference(pregnancyRecord.lmpDate).inDays} days', Icons.timeline),
              const SizedBox(height: 12),
              _buildProgressRow('Delivery Week', '${(pregnancyRecord.deliveryDate!.difference(pregnancyRecord.lmpDate).inDays / 7).floor()} weeks', Icons.child_care),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateRow(String label, DateTime date, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.pink.shade400, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.tr,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                DateFormat('MMM dd, yyyy').format(date),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.pink.shade400, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label.tr,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value.tr,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(int current, int total) {
    double progress = (current / total).clamp(0.0, 1.0);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress'.tr,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.pink.shade400),
          minHeight: 8,
        ),
      ],
    );
  }

  Color _getStatusColor(BuildContext context) {
    switch (pregnancyRecord.status.toLowerCase()) {
      case 'active':
        return getPrimaryColor(context);
      case 'delivered':
        return Colors.green;
      case 'terminated':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon() {
    switch (pregnancyRecord.status.toLowerCase()) {
      case 'active':
        return Icons.hourglass_bottom;
      case 'delivered':
        return Icons.check_circle;
      case 'terminated':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  int _calculateCurrentWeeks() {
    if (pregnancyRecord.status.toLowerCase() != 'active') return 0;
    return DateTime.now().difference(pregnancyRecord.lmpDate).inDays ~/ 7;
  }

  int _calculateTotalDays() {
    if (pregnancyRecord.status.toLowerCase() != 'active') return 0;
    return DateTime.now().difference(pregnancyRecord.lmpDate).inDays;
  }

  int _calculateRemainingDays() {
    if (pregnancyRecord.status.toLowerCase() != 'active') return 0;
    return pregnancyRecord.edDate.difference(DateTime.now()).inDays.clamp(0, 280);
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title:  Text('Delete Record'.tr),
          content:  Text('Are you sure you want to delete this pregnancy record? This action cannot be undone.'.tr),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child:  Text('Cancel'.tr),
            ),
            TextButton(
              onPressed: () {
                Loadingbar.use('Deleting', () async {
                  if(pregnancyRecord.id != null ){
                  final req = await PregnancyApi.deletePregnancyRecord(pregnancyRecord.id!);

                  if(req.success){
                    Navigator.of(context).pop();
                    await Get.find<MainController>().loadProfileData();

                    Get.back();
                  }




                  showToast(req.detail.tr, req.success);

                  }
                });

            
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child:  Text('Delete'.tr),
            ),
          ],
        );
      },
    );
  }
}