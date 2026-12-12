import 'package:flutter/material.dart';

import '../../../core/config/appConfig.dart';
import '../models/discover_profile_model.dart';

class DiscoverRepo {
  List<DiscoverProfileModel> getDummyProfiles() {
    if (!Appconfig.useDummyData) return const [];
    return const [
      DiscoverProfileModel(
        id: 'p1',
        name: 'Ananya',
        age: 26,
        city: 'Kolkata',
        distanceKm: 3,
        bio: 'Filter coffee, long walks, bad puns. Always up for a movie.',
        interests: ['Movies', 'Coffee', 'Trekking'],
        isVerified: true,
        imageAsset: 'assets/images/female_ananya.jpg',
        cardGradient: [Color(0xFFF3B39D), Color(0xFFB33858)],
        willMatch: true,
      ),
      DiscoverProfileModel(
        id: 'p2',
        name: 'Rohan',
        age: 28,
        city: 'Kolkata',
        distanceKm: 5,
        bio: 'Weekend photographer, indie music fan, and biryani enthusiast.',
        interests: ['Music', 'Photography', 'Movie'],
        isVerified: true,
        imageAsset: 'assets/images/male_rohan.jpg',
        cardGradient: [Color(0xFF7BC4BD), Color(0xFF2D5F8B)],
        willMatch: true,
      ),
      DiscoverProfileModel(
        id: 'p3',
        name: 'Meera',
        age: 25,
        city: 'Kolkata',
        distanceKm: 4,
        bio: 'Bookstore hopping and Sunday brunch. Looking for genuine vibes.',
        interests: ['Books', 'Coffee', 'Cooking'],
        isVerified: false,
        imageAsset: 'assets/images/female_meera.jpg',
        cardGradient: [Color(0xFFF0B967), Color(0xFFC56A28)],
        willMatch: false,
      ),
      DiscoverProfileModel(
        id: 'p4',
        name: 'Arjun',
        age: 27,
        city: 'Kolkata',
        distanceKm: 7,
        bio: 'Sunrise treks, street chai, and late-night board games.',
        interests: ['Trekking', 'Travel', 'Music'],
        isVerified: true,
        imageAsset: 'assets/images/male_arjun.jpg',
        cardGradient: [Color(0xFF9F96E8), Color(0xFF5D46B2)],
        willMatch: true,
      ),
    ];
  }
}
