import 'package:cloud_firestore/cloud_firestore.dart';

class PromotionModel {
  final String id;
  final String title;
  final String bannerUrl;
  final String discountCode;
  final int discountPercent;
  final DateTime startDate;
  final DateTime endDate;
  final bool active;

  PromotionModel({
    required this.id,
    this.title = '',
    this.bannerUrl = '',
    this.discountCode = '',
    this.discountPercent = 0,
    DateTime? startDate,
    DateTime? endDate,
    this.active = true,
  })  : startDate = startDate ?? DateTime.now(),
        endDate = endDate ?? DateTime.now().add(const Duration(days: 30));

  factory PromotionModel.fromJson(Map<String, dynamic> json, String id) {
    return PromotionModel(
      id: id,
      title: json['title'] ?? '',
      bannerUrl: json['bannerUrl'] ?? '',
      discountCode: json['discountCode'] ?? '',
      discountPercent: json['discountPercent'] ?? 0,
      startDate: json['startDate'] != null
          ? (json['startDate'] as Timestamp).toDate()
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? (json['endDate'] as Timestamp).toDate()
          : DateTime.now().add(const Duration(days: 30)),
      active: json['active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'bannerUrl': bannerUrl,
      'discountCode': discountCode,
      'discountPercent': discountPercent,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'active': active,
    };
  }

  PromotionModel copyWith({
    String? id,
    String? title,
    String? bannerUrl,
    String? discountCode,
    int? discountPercent,
    DateTime? startDate,
    DateTime? endDate,
    bool? active,
  }) {
    return PromotionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      discountCode: discountCode ?? this.discountCode,
      discountPercent: discountPercent ?? this.discountPercent,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      active: active ?? this.active,
    );
  }

  /// Whether the promotion is currently running
  bool get isRunning {
    final now = DateTime.now();
    return active && now.isAfter(startDate) && now.isBefore(endDate);
  }

  /// Remaining duration
  Duration get remaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return Duration.zero;
    return endDate.difference(now);
  }
}
