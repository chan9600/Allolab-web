
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/pregnancy_dashboard/pregnancy_dashboard.dart';

class PregnancyInfoHorizontalTile extends StatelessWidget {
  final PregnancyInfo? pregnancyInfo;
  const PregnancyInfoHorizontalTile({super.key, required this.pregnancyInfo});

  String _getTrimesterText(int trimester) {
    switch (trimester) {
      case 1:
        return '1st'.tr;
      case 2:
        return '2nd'.tr;
      case 3:
        return '3rd'.tr;
      default:
        return '$trimester';
    }
  }

  @override
  Widget build(BuildContext context) {
    Color primaryColor = getPrimaryColor(context);
    if (pregnancyInfo == null) {
      return const SizedBox.shrink();
    }
    int totalDays = DateTime.now().difference(pregnancyInfo!.lmpDate).inDays;
    int weeks = totalDays ~/ 7;
    int days = totalDays % 7;
    String gestationalAge = days > 0 ? "${weeks}w ${days}d" : "${weeks}w";
    String estimatedDueDate = DateFormat("MMM d, yyyy").format(pregnancyInfo!.estimatedDueDate);
    String trimester = _getTrimesterText(pregnancyInfo!.trimesters);
    String risk = pregnancyInfo!.riskStatus;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildInfoColumn(
            icon: Icons.numbers,
            title: gestationalAge,
            subtitle: 'Gestational Age',
            color: primaryColor,
          ),
          const SizedBox(width: 24),
          _buildInfoColumn(
            icon: Icons.sentiment_satisfied_outlined,
            title: risk,
            subtitle: 'Risk Status',
            color: primaryColor,
          ),
          const SizedBox(width: 24),
          _buildInfoColumn(
            icon: Icons.calendar_today_outlined,
            title: estimatedDueDate,
            subtitle: 'Delivery Date',
            color: primaryColor,
          ),
          const SizedBox(width: 24),
          _buildInfoColumn(
            icon: Icons.filter_1_outlined,
            title: trimester,
            subtitle: 'Trimester',
            color: primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: color,
          size: 24,
        ),
        const SizedBox(height: 8.0),
        Text(
          title.tr,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14.0,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          subtitle.tr,
          style: TextStyle(
            fontSize: 12.0,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
