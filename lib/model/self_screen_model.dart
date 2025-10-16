import 'dart:convert';

import 'package:savemom/utils/date_time.dart';





class SelfScreeningModel {
  String? id;
  Map<String, dynamic> params = {};
  String? hemoglobinId;
  String? urineTestId;
  String? glucoseId;
  String? fetalTestId;
  String? ultrasoundId;
  DateTime? createdAt;
  String? HealthDataID;
  DateTime? updatedAt;

  SelfScreeningModel({
    this.id,
    required this.params,
    this.hemoglobinId,
    this.urineTestId,
    this.glucoseId,
    this.fetalTestId,
    this.ultrasoundId,
    this.createdAt,
    this.HealthDataID,
    this.updatedAt,
  });

  // From JSON
  factory SelfScreeningModel.fromJson(Map<String, dynamic> json) {
    return SelfScreeningModel(
      id: json['id'],
      params: json['params'],
      hemoglobinId: json['hemoglobinId'],
      urineTestId: json['urineTestId'],
      glucoseId: json['glucoseId'],
      fetalTestId: json['fetalTestId'],
      ultrasoundId: json['ultrasoundId'],
      createdAt: formatDateTime(json['createdAt']), // Parse created as DateTime
      HealthDataID: json['HealthDataID'],
      updatedAt: json['updated']!=null?formatDateTime(json['updated']):null, // Parse updated as DateTime
    );
  }

  // From JSON List
  static List<SelfScreeningModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => SelfScreeningModel.fromJson(json)).toList();
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,

      'hemoglobinId': hemoglobinId,
      'urineTestId': urineTestId,
      'glucoseId': glucoseId,
      'fetalTestId': fetalTestId,
      'ultrasoundId': ultrasoundId,
      'createdAt': createdAt?.toIso8601String(), // Convert DateTime to ISO string
      'HealthDataID': HealthDataID,
      'updated': updatedAt?.toIso8601String(), // Convert DateTime to ISO string
    };
  }
}
