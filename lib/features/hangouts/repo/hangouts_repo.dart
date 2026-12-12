import 'package:flutter/material.dart';

import '../../../core/config/appConfig.dart';
import '../models/hangout_model.dart';

class HangoutsRepo {
  List<HangoutModel> getDummyHangouts() {
    if (!Appconfig.useDummyData) return const [];
    return const [
      HangoutModel(
        id: 'h1',
        category: 'Movie',
        audience: 'Everyone',
        title: 'Saturday night show',
        dateTimeText: 'Sat, 5 Dec · 7:30 PM',
        area: 'Salt Lake area',
        hostName: 'Rohan',
        isHostVerified: true,
        joinedCount: 2,
        maxCapacity: 4,
        creditsCost: 10,
        hostAvatarAsset: 'assets/images/male_rohan.jpg',
        hostGradient: [Color(0xFF7BC4BD), Color(0xFF2D5F8B)],
      ),
      HangoutModel(
        id: 'h2',
        category: 'Lunch',
        audience: 'Women only',
        title: 'Sunday brunch, Park Street',
        dateTimeText: 'Sun, 6 Dec · 11:00 AM',
        area: 'Park Street area',
        hostName: 'Priya',
        isHostVerified: false,
        joinedCount: 3,
        maxCapacity: 6,
        creditsCost: 10,
        hostAvatarAsset: 'assets/images/female_priya.jpg',
        hostGradient: [Color(0xFFE79A85), Color(0xFFC34A64)],
      ),
      HangoutModel(
        id: 'h3',
        category: 'Trek',
        audience: 'Verified only',
        title: 'Sunrise walk and chai',
        dateTimeText: 'Sun, 13 Dec · 6:00 AM',
        area: 'Southern Kolkata',
        hostName: 'Arjun',
        isHostVerified: true,
        joinedCount: 4,
        maxCapacity: 8,
        creditsCost: 10,
        hostAvatarAsset: 'assets/images/male_arjun.jpg',
        hostGradient: [Color(0xFF9F96E8), Color(0xFF5D46B2)],
      ),
    ];
  }
}
