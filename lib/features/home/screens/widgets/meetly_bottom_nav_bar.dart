import 'dart:ui';

import 'package:flutter/material.dart';

/// Classy floating bottom navigation bar for Meetly:
/// Discover, Hangouts, Chats, Profile.
class MeetlyBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int unreadChatsCount;

  const MeetlyBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.unreadChatsCount = 0,
  });

  static const Color _activeColor = Color(0xFFD9381E);
  static const Color _inactiveColor = Color(0xFF6B6675);
  static const Color _borderColor = Color(0xFFECE5DC);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1B1724).withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.80),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: _borderColor.withValues(alpha: 0.9),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    _NavItem(
                      label: 'Discover',
                      isSelected: currentIndex == 0,
                      onTap: () => onTap(0),
                      iconBuilder: (color) => _DiscoverDeckIcon(color: color),
                    ),
                    _NavItem(
                      label: 'Hangouts',
                      isSelected: currentIndex == 1,
                      onTap: () => onTap(1),
                      iconBuilder: (color) => Icon(
                        currentIndex == 1
                            ? Icons.calendar_month_rounded
                            : Icons.calendar_today_outlined,
                        size: 22,
                        color: color,
                      ),
                    ),
                    _NavItem(
                      label: 'Chats',
                      isSelected: currentIndex == 2,
                      badgeCount: unreadChatsCount,
                      onTap: () => onTap(2),
                      iconBuilder: (color) => Icon(
                        currentIndex == 2
                            ? Icons.chat_bubble_rounded
                            : Icons.chat_bubble_outline_rounded,
                        size: 21,
                        color: color,
                      ),
                    ),
                    _NavItem(
                      label: 'Profile',
                      isSelected: currentIndex == 3,
                      onTap: () => onTap(3),
                      iconBuilder: (color) => Icon(
                        currentIndex == 3
                            ? Icons.person_rounded
                            : Icons.person_outline_rounded,
                        size: 23,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final int badgeCount;
  final VoidCallback onTap;
  final Widget Function(Color color) iconBuilder;

  const _NavItem({
    required this.label,
    required this.isSelected,
    this.badgeCount = 0,
    required this.onTap,
    required this.iconBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? MeetlyBottomNavBar._activeColor
        : MeetlyBottomNavBar._inactiveColor;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: isSelected
                ? MeetlyBottomNavBar._activeColor.withValues(alpha: 0.10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: isSelected ? 1.08 : 1.0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    child: SizedBox(
                      width: 26,
                      height: 24,
                      child: Center(child: iconBuilder(color)),
                    ),
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      right: -5,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4.5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: MeetlyBottomNavBar._activeColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          badgeCount > 9 ? '9+' : '$badgeCount',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom card-deck icon matching the Discover tab icon in the design.
class _DiscoverDeckIcon extends StatelessWidget {
  final Color color;

  const _DiscoverDeckIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(20, 22),
      painter: _DiscoverDeckPainter(color: color),
    );
  }
}

class _DiscoverDeckPainter extends CustomPainter {
  final Color color;

  const _DiscoverDeckPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final topLineY = size.height * 0.12;
    canvas.drawLine(
      Offset(size.width * 0.28, topLineY),
      Offset(size.width * 0.72, topLineY),
      paint,
    );

    final cardRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.14,
        size.height * 0.25,
        size.width * 0.72,
        size.height * 0.67,
      ),
      const Radius.circular(4.5),
    );
    canvas.drawRRect(cardRect, paint);
  }

  @override
  bool shouldRepaint(covariant _DiscoverDeckPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
