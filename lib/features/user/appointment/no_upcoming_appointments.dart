import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NoUpcomingAppointmentsWidget extends StatelessWidget {
  const NoUpcomingAppointmentsWidget({super.key});

  @override
  Widget build(BuildContext context) {


    return Container(
      width: double.infinity,
      // margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.blue.shade100,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.shade100,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.calendar_month_outlined,
              size: 48,
              color: Colors.blue.shade400,
            ),
          ),
          SizedBox(height: 20),
          Text(
            "No Upcoming Appointments".tr,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            "You don't have any scheduled appointments\nat the moment".tr,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          // SizedBox(height: 20),
          // Container(
          //   padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     borderRadius: BorderRadius.circular(25),
          //     border: Border.all(
          //       color: Colors.blue.shade200,
          //       width: 1,
          //     ),
          //   ),
          //   child: Row(
          //     mainAxisSize: MainAxisSize.min,
          //     children: [
          //       Icon(
          //         Icons.add_circle_outline,
          //         size: 16,
          //         color: Colors.blue.shade600,
          //       ),
          //       SizedBox(width: 6),
          //       Text(
          //         "Book your next appointment".tr,
          //         style: TextStyle(
          //           fontSize: 14,
          //           color: Colors.blue.shade600,
          //           fontWeight: FontWeight.w500,
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }
}