import 'package:flutter/material.dart';

class FilterChipBar extends StatelessWidget {
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;

  const FilterChipBar({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip(
              'Terbuka',
              'pending',
              Icons.local_offer,
              Colors.green,
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              'Diterima',
              'accepted',
              Icons.check_circle,
              Colors.blue,
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              'Selesai',
              'completed',
              Icons.done_all,
              Colors.grey,
            ),
            const SizedBox(width: 8),
            _buildFilterChip('Semua', 'all', Icons.list, Colors.purple),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final isSelected = selectedFilter == value;

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected ? Colors.white : color),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) => onFilterChanged(value),
      backgroundColor: Colors.grey.shade100,
      selectedColor: color,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.grey.shade700,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}
