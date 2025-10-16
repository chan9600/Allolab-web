import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';

class BabyInfoHorizontalTile extends StatelessWidget {
  final DateTime birthDate;
  final String gender;
  final String age;
  const BabyInfoHorizontalTile({super.key, required this.birthDate, required this.gender, required this.age});


  @override
  Widget build(BuildContext context) {
    Color primaryColor = getPrimaryColor(context);
    String birthDateStr = DateFormat("MMM d, yyyy").format(birthDate);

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
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildInfoColumn(
            icon: Icons.child_care,
            title: age,
            subtitle: 'Age',
            color: primaryColor,
          ),
          _buildInfoColumn(
            icon: gender.toLowerCase() == 'male' ? Icons.male : Icons.female,
            title: gender.capitalize!,
            subtitle: 'Gender',
            color: primaryColor,
          ),
          _buildInfoColumn(
            icon: Icons.cake,
            title: birthDateStr,
            subtitle: 'Birth Date',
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
