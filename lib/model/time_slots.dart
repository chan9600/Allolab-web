import 'package:intl/intl.dart';

class TimeSlots {
  final DateTime availableFrom;
  final String? duration;
  final int? availableDay;
  final String? id;
  final String? doctorId;
  final DateTime availableTo;
  final DateTime? createdAt;

  final String? formattedAvailableFrom;
  final String? formattedAvailableTo;

  TimeSlots({
    required this.availableFrom,
    required this.duration,
    required this.availableDay,
    required this.id,
    required this.doctorId,
    required this.availableTo,
    required this.createdAt,

    this.formattedAvailableFrom,
    this.formattedAvailableTo,
  });

  factory TimeSlots.fromJson(Map<String, dynamic> json) {
    return TimeSlots(
      availableFrom: DateTime.parse(json['available_from']),
      duration: json['duration'],
      availableDay: json['available_day'],
      id: json['id'],
      doctorId: json['doctorId'],
      availableTo: DateTime.parse(json['available_to']),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      formattedAvailableFrom: DateFormat("hh:mm a").format(DateTime.parse(json['available_from'])),
      formattedAvailableTo: DateFormat("hh:mm a").format(DateTime.parse(json['available_to'])),
    );
  }

  static List<TimeSlots> fromJsonArray(List<dynamic> list) {
    return List<TimeSlots>.from(list.map((item) => TimeSlots.fromJson(item)));
  }

  Map<String, dynamic> toJson() {
    return {
      'available_from': availableFrom.toIso8601String(),
      'duration': duration,
      'available_day': availableDay,
      'id': id,
      'doctorId': doctorId,
      'available_to': availableTo.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
