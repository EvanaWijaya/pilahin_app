import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class WelcomeCard extends StatelessWidget {
  final String name;
  final IconData icon;
  final String? subtitle;

  const WelcomeCard({
    super.key,
    required this.name,
    this.icon = Icons.person,
    this.subtitle = 'Selamat Datang',
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.primary.withValues(alpha: 0.2),
              child: Icon(
                icon,
                size: 32,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subtitle ?? 'Selamat Datang',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}