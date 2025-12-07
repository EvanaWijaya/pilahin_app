import 'package:flutter/material.dart';

class Helpers {
  static Color getStatusColor(String status) {
    switch (status) {
      case 'open':
        return Colors.green;
      case 'accepted':
        return Colors.blue;
      case 'completed':
        return Colors.grey;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static String getStatusText(String status) {
    switch (status) {
      case 'open':
        return 'Terbuka';
      case 'accepted':
        return 'Diterima';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  static IconData getStatusIcon(String status) {
    switch (status) {
      case 'open':
        return Icons.local_offer;
      case 'accepted':
        return Icons.check_circle;
      case 'completed':
        return Icons.done_all;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }
}