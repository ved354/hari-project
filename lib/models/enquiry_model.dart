import 'package:cloud_firestore/cloud_firestore.dart';

class EnquiryModel {
  final String id;
  final String name;
  final String phone;
  final String message;
  final String productId;
  final bool read;
  final DateTime createdAt;

  EnquiryModel({
    required this.id,
    this.name = '',
    this.phone = '',
    this.message = '',
    this.productId = '',
    this.read = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory EnquiryModel.fromJson(Map<String, dynamic> json, String id) {
    return EnquiryModel(
      id: id,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      message: json['message'] ?? '',
      productId: json['productId'] ?? '',
      read: json['read'] ?? false,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'message': message,
      'productId': productId,
      'read': read,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  EnquiryModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? message,
    String? productId,
    bool? read,
    DateTime? createdAt,
  }) {
    return EnquiryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      message: message ?? this.message,
      productId: productId ?? this.productId,
      read: read ?? this.read,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
