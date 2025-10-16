import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';

import 'package:savemom/features/user/appointment/create_appointment.dart';
import 'package:savemom/features/user/appointment/edit_appointment.dart';
import 'package:savemom/model/appointment/appointment_base.dart';
import 'package:savemom/model/entity.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:savemom/components/skeleton/skeleton_card_list.dart';

class AncCalendar extends StatefulWidget {
  final String userId;
  const AncCalendar({super.key, required this.userId});

  @override
  State<AncCalendar> createState() => _AncCalendarState();
}

class _AncCalendarState extends State<AncCalendar> {
  Widget selectPageView = SizedBox();
  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      endDrawer: Drawer(
        shape: RoundedRectangleBorder(),
        child: selectPageView,
      ),
      appBar: AppBar(
        actions: [Container()],
        title: Text("ANC Calendar".tr),
      ),
      backgroundColor: Colors.grey[50],
      body: FutureBuilder(
        future: PregnancyApi.getAncCalendar(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SkeletonCardList(isCircleAvatar: true);
          }
          if (snapshot.hasError || snapshot.data == null) {
            return Center(child: Text('Failed to load appointments'.tr));
          }

          final items = AncAppointment.fromJsonList(snapshot.data!.items);

          return items.isEmpty
              ? _buildEmptyState(context)
              : _buildAppointmentsList(items, context, width);
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              'No Appointments Found'.tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your ANC calendar is currently empty.'.tr,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentsList(
      List<AncAppointment> appointments, BuildContext context, double width) {
    final now = DateTime.now();
    appointments.sort((a, b) => a.date.compareTo(b.date));

    return ListView.separated(
      padding: const EdgeInsets.all(16.0),
      itemCount: appointments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final ancAppointment = appointments[index];
        final appointment = ancAppointment.appointment;
        final bool isBooked = appointment != null;
        final bool isCompleted = isBooked && appointment.checkup_date != null;
        final bool isMissed = !isCompleted && ancAppointment.date.isBefore(now);

        return _buildAppointmentCard(
            context, ancAppointment, isBooked, isCompleted, isMissed, width);
      },
    );
  }

  Widget _buildAppointmentCard(
      BuildContext context,
      AncAppointment ancAppointment,
      bool isBooked,
      bool isCompleted,
      bool isMissed,
      double width) {
    final appointment = ancAppointment.appointment;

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
      child: GestureDetector(
        onTap: () {
          // if(ancAppointment.appointment!=null){
          //   Get.to(()=> AppointmentTabs(), transition: Transition.rightToLeft);
          // }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with doctor info and status
              Row(
                children: [
                  // Doctor avatar
                  renderUserImage(appointment?.doctor?.image, 18),
                  const SizedBox(width: 12),

                  // Doctor info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isBooked && appointment!.doctor != null
                              ? appointment!.doctor!.name.tr
                              : 'ANC Checkup'.tr,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Prenatal Care'.tr,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Status badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(
                              isCompleted, isMissed, isBooked, context)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _getStatusText(isCompleted, isMissed, isBooked).tr,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: _getStatusColor(
                            isCompleted, isMissed, isBooked, context),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Date and time info
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('EEEE, dd MMMM').format(ancAppointment.date),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),

              if (isCompleted && appointment!.checkup_date != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.check_circle, size: 16, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      'Completed on ${DateFormat('dd MMM yyyy').format(appointment!.checkup_date!)}'
                          .tr,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 16),

              if (isBooked &&
                  !isCompleted &&
                  appointment?.status == "scheduled") ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: Builder(
                    builder: (context) {
                      return ElevatedButton.icon(
                        icon: const Icon(Icons.edit),
                        label: Text('Edit Appointment'.tr),
                        onPressed: width < 600
                            ? () async {
                                await Get.to(() => EditAppointment(
                                      appointmentId: appointment?.id ?? '',
                                      selectedDoctor: appointment?.doctor,
                                      ancid: ancAppointment.id,
                                      date: appointment?.appointment_date,
                                      summary: '',
                                    ));
                                setState(() {}); // Refresh after edit
                              }
                            : () {
                                Scaffold.of(context).openEndDrawer();
                                setState(() {
                                  selectPageView = EditAppointment(
                                    appointmentId: appointment?.id ?? '',
                                    selectedDoctor: appointment?.doctor,
                                    ancid: ancAppointment.id,
                                    date: appointment?.appointment_date,
                                    summary: '',
                                  );
                                });
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: getPrimaryColor(context),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      );
                    }
                  ),
                ),
              ],

              if (!isBooked)
                SizedBox(
                  width: double.infinity,
                  child: Builder(
                    builder: (context) {
                      return ElevatedButton(
                        onPressed:width<600? () async {
                          await Get.to(() => CreateAppointment(
                              date: ancAppointment.date, ancid: ancAppointment.id));
                          setState(() {}); // Refresh after booking
                        }:(){
                          Scaffold.of(context).openEndDrawer();
                          setState(() {
                            selectPageView=CreateAppointment(
                              date: ancAppointment.date, ancid: ancAppointment.id);
                          });
                      
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _getButtonColor(
                              isCompleted, isMissed, isBooked, context),
                          foregroundColor:
                              _getButtonTextColor(isCompleted, isMissed, isBooked),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getButtonIcon(isCompleted, isMissed, isBooked),
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _getButtonText(isCompleted, isMissed, isBooked).tr,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(
      bool isCompleted, bool isMissed, bool isBooked, BuildContext context) {
    if (isCompleted) return Colors.green;
    if (isMissed) return Colors.red;
    if (isBooked) return Colors.blue;
    return Colors.amber[600]!;
  }

  String _getStatusText(bool isCompleted, bool isMissed, bool isBooked) {
    if (isBooked && !isCompleted) return "Appointment Pending";

    if (isCompleted) return 'Confirmed';
    if (isMissed) return 'Missed';
    if (isBooked) return 'Scheduled';
    return 'Pending';
  }

  Color _getButtonColor(
      bool isCompleted, bool isMissed, bool isBooked, BuildContext context) {
    if (isCompleted) return Colors.grey[100]!;
    if (isMissed) return Colors.red;
    if (isBooked) return Colors.grey[100]!;
    return getPrimaryColor(context);
  }

  Color _getButtonTextColor(bool isCompleted, bool isMissed, bool isBooked) {
    if (isCompleted) return Colors.grey[600]!;
    if (isMissed) return Colors.white;
    if (isBooked) return Colors.grey[700]!;
    return Colors.white;
  }

  IconData _getButtonIcon(bool isCompleted, bool isMissed, bool isBooked) {
    if (isCompleted) return Icons.check;
    if (isMissed) return Icons.edit_calendar;
    if (isBooked) return Icons.edit_calendar;
    return Icons.add;
  }

  String _getButtonText(bool isCompleted, bool isMissed, bool isBooked) {
    if (isCompleted) return 'Completed';
    if (isMissed) return 'Reschedule';
    if (isBooked) return 'Reschedule';
    return 'Book Appointment';
  }

  //==================== Helper Methods ====================//
  // Status, Button, and Icon helpers for appointment cards
  //========================================================//
}

// Model classes remain the same
class AppointmentANCModel {
  final DateTime appointment_date;
  final String? id;
  final DateTime? checkup_date;
  final Entity? doctor;
  final String? status;

  AppointmentANCModel({
    required this.appointment_date,
    this.id,
    this.checkup_date,
    this.doctor,
    this.status,
  });

  factory AppointmentANCModel.fromJson(Map<String, dynamic> json) {
    print(json);
    return AppointmentANCModel(
      appointment_date: DateTime.parse(json['appointment_date']),
      id: json['id'] as String?,
      checkup_date: json['checkup_date'] != null
          ? DateTime.parse(json['checkup_date'])
          : null,
      doctor: json['doctor'] != null ? Entity.fromJson(json['doctor']) : null,
      status: json['status'] as String?,
    );
  }
}

class AncAppointment {
  final DateTime date;
  final AppointmentANCModel? appointment;
  final String? id;

  AncAppointment({
    required this.date,
    this.appointment,
    this.id,
  });

  factory AncAppointment.fromJson(Map<String, dynamic> json) {
    return AncAppointment(
      date: DateTime.parse(json['date']),
      appointment: json['appointment'] != null
          ? AppointmentANCModel.fromJson(json['appointment'])
          : null,
      id: json['id'] as String?,
    );
  }

  static List<AncAppointment> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => AncAppointment.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
