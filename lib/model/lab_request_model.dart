

import 'package:savemom/model/entity.dart';
import 'package:savemom/model/recent_user.dart';

class LabRequestModel {

  final String? id;
  final String? healthID;
  final String? reason;
  final String? priority;
   String? status;
  final String? entityID;
  final String? toUserID;
  final String? appointmentID;
  String? reportID;
  final String? requestType;
  final String? name;
  final DateTime? createdAt;

  final UserModel? user;

  LabRequestModel({
    this.id,
    this.healthID,
    this.reason,
    this.priority,
    this.status,
    this.entityID,
    this.toUserID,
    this.appointmentID,
    this.reportID,
    this.requestType,
    this.name,
    this.createdAt,
    this.user,
  });

  factory LabRequestModel.fromJson(Map<String, dynamic> json) {
    // print("LabRequestModel.fromJson: $json");
    return LabRequestModel(
      id: json['id'] as String?,
      healthID: json['healthID'] as String?,
      reason: json['reason'] as String?,
      priority: json['priority'] as String?,
      status: json['status'] as String?,
      entityID: json['entityID'] as String?,
      toUserID: json['toUserID'] as String?,
      appointmentID: json['appointmentID'] as String?,
      reportID: json['reportID'] as String?,
      requestType: json['requestType'] as String?,
      name: json['name'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      user: json['user'] != null ? UserModel.fromJson(json['user'] as Map<String, dynamic>) : null,
    );
  }


  static List<LabRequestModel> fromJsonList(List<dynamic> jsonList) {
    print("LabRequestModel.fromJsonList: $jsonList");
    return jsonList.map((json) => LabRequestModel.fromJson(json as Map<String, dynamic>)).toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'healthID': healthID,
      'reason': reason,
      'priority': priority,
      'status': status,
      'entityID': entityID,
      'toUserID': toUserID,
      'appointmentID': appointmentID,
      'reportID': reportID,
      'requestType': requestType,
      'name': name,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}