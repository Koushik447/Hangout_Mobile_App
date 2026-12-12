import 'package:flutter/material.dart';

class HangoutModel {
  final String id;
  final String category;
  final String audience;
  final String title;
  final String dateTimeText;
  final String area;
  final String hostName;
  final bool isHostVerified;
  final int joinedCount;
  final int maxCapacity;
  final int creditsCost;
  final String hostAvatarAsset;
  final List<Color> hostGradient;
  final bool hasRequested;

  const HangoutModel({
    required this.id,
    required this.category,
    required this.audience,
    required this.title,
    required this.dateTimeText,
    required this.area,
    required this.hostName,
    required this.isHostVerified,
    required this.joinedCount,
    required this.maxCapacity,
    required this.creditsCost,
    required this.hostAvatarAsset,
    required this.hostGradient,
    this.hasRequested = false,
  });

  HangoutModel copyWith({
    int? joinedCount,
    bool? hasRequested,
  }) {
    return HangoutModel(
      id: id,
      category: category,
      audience: audience,
      title: title,
      dateTimeText: dateTimeText,
      area: area,
      hostName: hostName,
      isHostVerified: isHostVerified,
      joinedCount: joinedCount ?? this.joinedCount,
      maxCapacity: maxCapacity,
      creditsCost: creditsCost,
      hostAvatarAsset: hostAvatarAsset,
      hostGradient: hostGradient,
      hasRequested: hasRequested ?? this.hasRequested,
    );
  }
}
