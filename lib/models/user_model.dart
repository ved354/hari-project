import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final List<String> wishlist;
  final List<Map<String, dynamic>> addresses;
  final DateTime createdAt;

  UserModel({
    required this.id,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.wishlist = const [],
    this.addresses = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory UserModel.fromJson(Map<String, dynamic> json, String id) {
    return UserModel(
      id: id,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      wishlist: List<String>.from(json['wishlist'] ?? []),
      addresses: (json['addresses'] as List<dynamic>?)
              ?.map((addr) => Map<String, dynamic>.from(addr as Map))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'wishlist': wishlist,
      'addresses': addresses,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    List<String>? wishlist,
    List<Map<String, dynamic>>? addresses,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      wishlist: wishlist ?? this.wishlist,
      addresses: addresses ?? this.addresses,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
