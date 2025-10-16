import 'package:get/get.dart';
import 'package:savemom/model/entity.dart';
import 'package:savemom/model/time_slots.dart';

class AppointmentBase {
  final String id;
  final Entity doctor;
  final DateTime appointmentDate;
  final String status;
  final String reason;
  final TimeSlots timing;

  AppointmentBase({
    required this.id,
    required this.doctor,
    required this.appointmentDate,
    required this.status,
    required this.reason,
    required this.timing,
  });

  factory AppointmentBase.fromJson(Map<String, dynamic> json) {
    return AppointmentBase(
      id: json['id'],
      doctor: Entity.fromJson(json['doctor']),
      appointmentDate: DateTime.parse(json['appointment_date']),
      status: json['status'],
      reason: json['reason'] ?? "Reason not provided".tr,
      timing: TimeSlots.fromJson(json['timing']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctor': doctor.toJson(),
      'appointment_date': appointmentDate.toIso8601String(),
      'status': status,
      'reason': reason,
      'timing': timing.toJson(),
    };
  }

  static List<AppointmentBase> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => AppointmentBase.fromJson(json)).toList();
  }
}


