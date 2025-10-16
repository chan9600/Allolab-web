class PregnancyRecord {
  final String? id;
  final DateTime lmpDate;
  final DateTime edDate;
  final DateTime? createdAt;
  final DateTime? deliveryDate;
  final String status;

  PregnancyRecord(
      {required this.lmpDate,
      required this.edDate,
      required this.createdAt,
      this.deliveryDate,
      required this.status,
      this.id});

  factory PregnancyRecord.fromJson(Map<String, dynamic> json) {
    return PregnancyRecord(
        lmpDate: DateTime.parse(json['lmpDate']),
        edDate: DateTime.parse(json['edDate']),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : null,
        deliveryDate: json['deliveryDate'] != null
            ? DateTime.parse(json['deliveryDate'])
            : null,
        status: json['status'],
        id: json["id"]);
  }

  static List<PregnancyRecord> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => PregnancyRecord.fromJson(json)).toList();
  }
}
