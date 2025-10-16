class BabyRecord {
  final String id;
  DateTime deliveryDate;
  final String? condition;
   String? gender;
  final double? weight;
  final String? entityId;
  final List<String>? photo;
  final List<String>? video;
  final String? bloodGroup;
  final String? profilePic;
  String name;
  final String typeOfDelivery;

  BabyRecord({
    required this.id,
    required this.deliveryDate,
    this.condition,
    this.gender,
    this.weight,
    this.entityId,
    this.photo,
    this.video,
    this.bloodGroup,
    required this.name,
    required this.typeOfDelivery,
    this.profilePic,
  });

  factory BabyRecord.fromJson(Map<String, dynamic> json) {
    return BabyRecord(
      id: json['id'],
      deliveryDate: DateTime.parse(json['deliveryDate']),
      condition: json['condition'],
      gender: json['gender'],
      weight: json['weight']?.toDouble(),
      entityId: json['entity_id'],
      photo: json['photo']?.cast<String>(),
      video: json['video']?.cast<String>(),
      bloodGroup: json['blood_group'],
      name: json['name'],
      typeOfDelivery: json['typeOfDelivery'],
      profilePic: json['profilePic'],
    );
  }
}
