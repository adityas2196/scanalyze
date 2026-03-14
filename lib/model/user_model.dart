import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String? imageUrl;
  String? name;
  String? email;
  String? password;
  String? phoneNumber;

  UserModel({
    this.imageUrl,
    this.name,
    this.email,
    this.password,
    this.phoneNumber,
  });

  UserModel copyWith({
    String? imageUrl,
    String? name,
    String? email,
    String? dateOfBirth,
    String? password,
    String? phoneNumber,
  }) {
    return UserModel(
      imageUrl: imageUrl ?? this.imageUrl,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return UserModel(
      imageUrl: data['imageUrl'],
      name: data['name'],
      email: data['email'],
      password: data['password'],
      phoneNumber: data['phoneNumber'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'imageUrl': imageUrl,
      'name': name,
      'email': email,
      'password': password,
      'phoneNumber': phoneNumber,
    };
  }
}