import 'package:flutter/foundation.dart';

class HospitalModel {
  final String id;
  final String name;
  final String contact;
  final String? logoImage;
  final String email;
  final String? website;
  final List<String>? image;
  final String? adressline1;
  final String? adressline2;
  final String? pincode;
  final String? city;
  final String? state;
  final String? country;
  final String? latitude;
  final String? longitude;
  final int hours;

  HospitalModel({
    required this.id,
    required this.name,
    required this.contact,
    this.logoImage,
    required this.email,
    this.website,
    this.image,
    this.adressline1,
    this.adressline2,
    this.pincode,
    this.city,
    this.state,
    this.country,
    this.latitude,
    this.longitude,
    required this.hours,
  });

  factory HospitalModel.fromJson(Map<String, dynamic> json) {


    return HospitalModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      contact: json['contact'] ?? '',
      logoImage: json['logoImage'],
      email: json['email'] ?? '',
      website: json['website'],
      image: json['image'] != null ? List<String>.from(json['image']) : null,
      adressline1: json['adressline1'],
      adressline2: json['adressline2'],
      pincode: json['pincode'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      hours: json['hours'] ?? 0,
    );


  }

  static List<HospitalModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => HospitalModel.fromJson(json)).toList();
  }


      Map<String, dynamic> toJson() {
      return {
        'id': id,
        'name': name,
        'contact': contact,
        'logoImage': logoImage,
        'email': email,
        'website': website,
        'image': image,
        'adressline1': adressline1,
        'adressline2': adressline2,
        'pincode': pincode,
        'city': city,
        'state': state,
        'country': country,
        'latitude': latitude,
        'longitude': longitude,
        'hours': hours,
      };
    }
  
}