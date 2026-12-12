import 'package:flutter/material.dart';

import '../../../core/config/appConfig.dart';
import '../models/chat_models.dart';

class ChatsRepo {
  List<NewMatchItem> getDummyNewMatches() {
    if (!Appconfig.useDummyData) return const [];
    return const [
      NewMatchItem(
        id: 'm1',
        name: 'Ananya',
        hasNewHighlight: true,
        avatarAsset: 'assets/images/female_ananya.jpg',
        gradient: [Color(0xFFE79A85), Color(0xFFC34A64)],
      ),
      NewMatchItem(
        id: 'm2',
        name: 'Rohan',
        hasNewHighlight: false,
        avatarAsset: 'assets/images/male_rohan.jpg',
        gradient: [Color(0xFF7BC4BD), Color(0xFF2D5F8B)],
      ),
      NewMatchItem(
        id: 'm3',
        name: 'Meera',
        hasNewHighlight: false,
        avatarAsset: 'assets/images/female_meera.jpg',
        gradient: [Color(0xFFF0B967), Color(0xFFC56A28)],
      ),
      NewMatchItem(
        id: 'm4',
        name: 'Arjun',
        hasNewHighlight: false,
        avatarAsset: 'assets/images/male_arjun.jpg',
        gradient: [Color(0xFF9F96E8), Color(0xFF5D46B2)],
      ),
    ];
  }

  List<ChatThreadModel> getDummyThreads() {
    if (!Appconfig.useDummyData) return const [];
    return const [
      ChatThreadModel(
        id: 't1',
        title: 'Rohan',
        lastMessage: "Are you free Saturday? There's a 7:30 show",
        timeLabel: '9:12 PM',
        unreadCount: 2,
        isGroup: false,
        isOnline: true,
        isReadByOther: false,
        avatarAsset: 'assets/images/male_rohan.jpg',
        avatarGradient: [Color(0xFF7BC4BD), Color(0xFF2D5F8B)],
        messages: [
          ChatMessageItem(
            id: 'msg1',
            text: 'Hey Ananya! Your bio made me laugh',
            isMe: false,
          ),
          ChatMessageItem(
            id: 'msg2',
            text: 'Ha, thank you! Which pun?',
            isMe: true,
          ),
          ChatMessageItem(
            id: 'msg3',
            text:
                "The filter coffee one. Are you free Saturday? There's a 7:30 show",
            isMe: false,
          ),
          ChatMessageItem(
            id: 'msg4',
            text: 'Or I can post it as a hangout so friends can join too',
            isMe: false,
            footerNote: 'Read 9:14 PM',
          ),
        ],
      ),
      ChatThreadModel(
        id: 't2',
        title: 'Sunday brunch · group',
        lastMessage: 'Priya: Table is booked for 5, see you there!',
        timeLabel: 'Yesterday',
        unreadCount: 0,
        isGroup: true,
        isOnline: false,
        isReadByOther: false,
        avatarGradient: [Color(0xFF0D6E5E), Color(0xFF0A5448)],
        messages: [
          ChatMessageItem(
            id: 'g1',
            text: 'Priya: Table is booked for 5, see you there!',
            isMe: false,
          ),
        ],
      ),
      ChatThreadModel(
        id: 't3',
        title: 'Meera',
        lastMessage: 'Haha okay, filter coffee it is',
        timeLabel: 'Tue',
        unreadCount: 0,
        isGroup: false,
        isOnline: false,
        isReadByOther: true,
        avatarAsset: 'assets/images/female_meera.jpg',
        avatarGradient: [Color(0xFFF0B967), Color(0xFFC56A28)],
        messages: [
          ChatMessageItem(
            id: 'm3_1',
            text: 'Haha okay, filter coffee it is',
            isMe: true,
          ),
        ],
      ),
      ChatThreadModel(
        id: 't4',
        title: 'Arjun',
        lastMessage: 'You matched. Say hello.',
        timeLabel: 'Mon',
        unreadCount: 0,
        isGroup: false,
        isOnline: true,
        isReadByOther: false,
        avatarAsset: 'assets/images/male_arjun.jpg',
        avatarGradient: [Color(0xFF9F96E8), Color(0xFF5D46B2)],
        messages: [],
      ),
    ];
  }
}
