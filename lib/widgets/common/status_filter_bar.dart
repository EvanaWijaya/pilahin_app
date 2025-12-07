import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class StatusFilterBar extends StatelessWidget {
  final String selectedStatus;
  final ValueChanged<String> onStatusChanged;
  final List<String> statuses;

  const StatusFilterBar({
    super.key,
    required this.selectedStatus,
    required this.onStatusChanged,
    this.statuses = const ['Semua', 'Menunggu', 'Dijemput', 'Selesai', 'Ditolak'],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: statuses.map((status) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _buildStatusChip(status),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label) {
    final isSelected = selectedStatus == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => onStatusChanged(label),
      selectedColor: AppColors.primary.withValues(alpha: 0.2),
      checkmarkColor: AppColors.primary,
    );
  }
}