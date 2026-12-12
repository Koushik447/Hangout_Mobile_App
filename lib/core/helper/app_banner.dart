import 'package:flutter/material.dart';

enum BannerType { info, success, warning, error }

class AppBanner {
  AppBanner._();

  static void info(BuildContext context, String message, {String? title, VoidCallback? onAction}) =>
      _show(context, type: BannerType.info, title: title ?? 'Heads up!', message: message, onAction: onAction);

  static void success(BuildContext context, String message, {String? title, VoidCallback? onAction}) =>
      _show(context, type: BannerType.success, title: title ?? 'All done!', message: message, onAction: onAction);

  static void warning(BuildContext context, String message, {String? title, VoidCallback? onAction}) =>
      _show(context, type: BannerType.warning, title: title ?? 'Review needed', message: message, onAction: onAction, actionText: 'Review');

  static void error(BuildContext context, String message, {String? title, VoidCallback? onAction}) =>
      _show(context, type: BannerType.error, title: title ?? 'Something went wrong', message: message, onAction: onAction, actionText: 'Retry');

  static void hide(BuildContext context) =>
      ScaffoldMessenger.of(context).hideCurrentMaterialBanner();

  static void _show(
      BuildContext context, {
        required BannerType type,
        required String title,
        required String message,
        String actionText = 'OK',
        VoidCallback? onAction,
      }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentMaterialBanner();

    final style = _BannerStyle.of(type);

    messenger.showMaterialBanner(
      MaterialBanner(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: style.background,
        dividerColor: Colors.transparent,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: style.iconBackground,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(style.icon, color: style.iconColor, size: 20),
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: style.titleColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              message,
              style: TextStyle(fontSize: 13, color: style.messageColor),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => messenger.hideCurrentMaterialBanner(),
            style: TextButton.styleFrom(foregroundColor: style.messageColor),
            child: const Text('Dismiss'),
          ),
          if (onAction != null)
            FilledButton(
              onPressed: () {
                messenger.hideCurrentMaterialBanner();
                onAction();
              },
              style: FilledButton.styleFrom(
                backgroundColor: style.actionColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(actionText, style: const TextStyle(fontSize: 13)),
            ),
        ],
      ),
    );
  }
}

class _BannerStyle {
  final Color background;
  final Color iconBackground;
  final Color iconColor;
  final Color titleColor;
  final Color messageColor;
  final Color actionColor;
  final IconData icon;

  const _BannerStyle({
    required this.background,
    required this.iconBackground,
    required this.iconColor,
    required this.titleColor,
    required this.messageColor,
    required this.actionColor,
    required this.icon,
  });

  static _BannerStyle of(BannerType type) => switch (type) {
    BannerType.info => const _BannerStyle(
      background:     Color(0xFFE6F1FB),
      iconBackground: Color(0xFFB5D4F4),
      iconColor:      Color(0xFF185FA5),
      titleColor:     Color(0xFF0C447C),
      messageColor:   Color(0xFF185FA5),
      actionColor:    Color(0xFF185FA5),
      icon:           Icons.info_outline_rounded,
    ),
    BannerType.success => const _BannerStyle(
      background:     Color(0xFFEAF3DE),
      iconBackground: Color(0xFFC0DD97),
      iconColor:      Color(0xFF3B6D11),
      titleColor:     Color(0xFF27500A),
      messageColor:   Color(0xFF3B6D11),
      actionColor:    Color(0xFF3B6D11),
      icon:           Icons.check_circle_outline_rounded,
    ),
    BannerType.warning => const _BannerStyle(
      background:     Color(0xFFFAEEDA),
      iconBackground: Color(0xFFFAC775),
      iconColor:      Color(0xFF854F0B),
      titleColor:     Color(0xFF633806),
      messageColor:   Color(0xFF854F0B),
      actionColor:    Color(0xFF854F0B),
      icon:           Icons.warning_amber_rounded,
    ),
    BannerType.error => const _BannerStyle(
      background:     Color(0xFFFCEBEB),
      iconBackground: Color(0xFFF7C1C1),
      iconColor:      Color(0xFFA32D2D),
      titleColor:     Color(0xFF791F1F),
      messageColor:   Color(0xFFA32D2D),
      actionColor:    Color(0xFFA32D2D),
      icon:           Icons.error_outline_rounded,
    ),
  };
}