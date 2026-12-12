import 'package:flutter/material.dart';

class NewMatchItem {
  final String id;
  final String name;
  final bool hasNewHighlight;
  final String avatarAsset;
  final List<Color> gradient;

  const NewMatchItem({
    required this.id,
    required this.name,
    required this.hasNewHighlight,
    required this.avatarAsset,
    required this.gradient,
  });
}

class ChatMessageItem {
  final String id;
  final String text;
  final bool isMe;
  final String? footerNote;

  const ChatMessageItem({
    required this.id,
    required this.text,
    required this.isMe,
    this.footerNote,
  });
}

class ChatThreadModel {
  final String id;
  final String title;
  final String lastMessage;
  final String timeLabel;
  final int unreadCount;
  final bool isGroup;
  final bool isOnline;
  final bool isReadByOther;
  final String? avatarAsset;
  final List<Color> avatarGradient;
  final List<ChatMessageItem> messages;

  const ChatThreadModel({
    required this.id,
    required this.title,
    required this.lastMessage,
    required this.timeLabel,
    required this.unreadCount,
    required this.isGroup,
    required this.isOnline,
    required this.isReadByOther,
    this.avatarAsset,
    required this.avatarGradient,
    required this.messages,
  });

  ChatThreadModel copyWith({
    String? lastMessage,
    String? timeLabel,
    int? unreadCount,
    List<ChatMessageItem>? messages,
  }) {
    return ChatThreadModel(
      id: id,
      title: title,
      lastMessage: lastMessage ?? this.lastMessage,
      timeLabel: timeLabel ?? this.timeLabel,
      unreadCount: unreadCount ?? this.unreadCount,
      isGroup: isGroup,
      isOnline: isOnline,
      isReadByOther: isReadByOther,
      avatarAsset: avatarAsset,
      avatarGradient: avatarGradient,
      messages: messages ?? this.messages,
    );
  }
}
