import 'package:flutter/material.dart';

class DiscoverProfileModel {
  final String id;
  final String name;
  final int age;
  final String city;
  final int distanceKm;
  final String bio;
  final List<String> interests;
  final bool isVerified;
  final String imageAsset;
  final List<Color> cardGradient;
  final int photoCount;
  final bool willMatch;

  const DiscoverProfileModel({
    required this.id,
    required this.name,
    required this.age,
    required this.city,
    required this.distanceKm,
    required this.bio,
    required this.interests,
    required this.isVerified,
    required this.imageAsset,
    required this.cardGradient,
    this.photoCount = 4,
    this.willMatch = false,
  });
}
