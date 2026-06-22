import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String productId;
  final String productName;
  final String imageUrl;
  final double price;
  final int quantity;

  OrderItem({
    required this.productId,
    required this.productName,
    this.imageUrl = '',
    required this.price,
    required this.quantity,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
    };
  }

  double get total => price * quantity;
}

class OrderModel {
  final String id;
  final String userId;
  final String customerName;
  final String phone;
  final String address;
  final List<OrderItem> items;
  final double totalAmount;
  final String upiRefNumber;
  final String status;
  final String cancelReason;
  final DateTime createdAt;
  final Map<String, DateTime>? statusTimestamps;

  OrderModel({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.phone,
    required this.address,
    this.items = const [],
    required this.totalAmount,
    this.upiRefNumber = '',
    this.status = 'Pending',
    this.cancelReason = '',
    this.statusTimestamps,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory OrderModel.fromJson(Map<String, dynamic> json, String id) {
    // Parse statusTimestamps map
    Map<String, DateTime>? timestamps;
    if (json['statusTimestamps'] != null) {
      timestamps = {};
      (json['statusTimestamps'] as Map<String, dynamic>).forEach((key, value) {
        if (value is Timestamp) {
          timestamps![key] = value.toDate();
        }
      });
    }

    return OrderModel(
      id: id,
      userId: json['userId'] ?? '',
      customerName: json['customerName'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      upiRefNumber: json['upiRefNumber'] ?? '',
      status: json['status'] ?? 'Pending',
      cancelReason: json['cancelReason'] ?? '',
      statusTimestamps: timestamps,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'userId': userId,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'upiRefNumber': upiRefNumber,
      'status': status,
      'cancelReason': cancelReason,
      'createdAt': Timestamp.fromDate(createdAt),
    };

    if (statusTimestamps != null) {
      data['statusTimestamps'] = statusTimestamps!
          .map((key, value) => MapEntry(key, Timestamp.fromDate(value)));
    }

    return data;
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? phone,
    String? address,
    List<OrderItem>? items,
    double? totalAmount,
    String? upiRefNumber,
    String? status,
    String? cancelReason,
    Map<String, DateTime>? statusTimestamps,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      upiRefNumber: upiRefNumber ?? this.upiRefNumber,
      status: status ?? this.status,
      cancelReason: cancelReason ?? this.cancelReason,
      statusTimestamps: statusTimestamps ?? this.statusTimestamps,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Status progression index (0-4)
  int get statusIndex {
    switch (status) {
      case 'Pending':
        return 0;
      case 'Packed':
        return 1;
      case 'Shipped':
        return 2;
      case 'Delivered':
        return 3;
      case 'Cancelled':
        return -1;
      default:
        return 0;
    }
  }

  /// All valid statuses
  static const List<String> allStatuses = [
    'Pending',
    'Packed',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];
}
