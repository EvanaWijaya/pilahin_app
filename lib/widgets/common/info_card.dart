import 'package:flutter/material.dart';

class InfoCard extends StatelessWidget {
  final String message;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;

  const InfoCard({
    super.key,
    required this.message,
    this.backgroundColor,
    this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? Colors.blue.shade50;
    final txtColor = textColor ?? Colors.blue.shade700;
    final iconData = icon ?? Icons.info_outline;

    return Card(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(iconData, color: txtColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: txtColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}