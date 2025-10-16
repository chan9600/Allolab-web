

class UserModel {
   String name;
   String phone;
  final String id;
   String? image;
   String? email;


  UserModel({
    required this.name,
    required this.phone,
    required this.id,
    this.image,
    this.email

  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'] ?? "",
      phone: json['phone'] ??"",
      image: json['image'] ,
      id: json['id'] as String,
      email: json["email"]

    );
  }

  static List<UserModel> fromJsonArray(json) {

    return json.map((v)=> UserModel.fromJson(v));
  }
}