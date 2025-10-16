class Contact {
  final String id;
  final String name;
  final String? image;

  Contact({required this.id, required this.name, this.image});

  fromJson(json) {
    return Contact(id: json["id"], name: json["name"], image: json["image"]);
  }
}

class Template {
  final String id;
  final String name;
  final String title;
  final String message;
  final List<dynamic> inputs;

  Template({
    required this.id, 
    required this.name, 
    required this.message, 
    required this.inputs, 
    required this.title
  });

  static fromJson(json) {
    return Template(
      id: json["id"], 
      name: json["name"], 
      message: json["message"],
      inputs: json["inputs"],
      title: json["title"]
    );
  }
}
