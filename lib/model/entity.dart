class Entity {
  String id;
  String name;
  String? image;

  Entity({required this.id, required this.name, this.image});

  factory Entity.fromJson(Map<String, dynamic> json) {
    return Entity(
      id: json['id'],
      name: json['name'],
      image: json['image'],
    );

  }

  static List<Entity> fromJsonArray(list){
    return List<Entity>.from(list.map((item) => Entity.fromJson(item)));
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['image'] = this.image;
    return data;
  }
}