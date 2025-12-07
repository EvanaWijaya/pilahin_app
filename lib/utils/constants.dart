import 'package:flutter/material.dart';

// User Roles
class UserRole {
  static const String warga = 'warga';
  static const String pengepul = 'pengepul';
  static const String admin = 'admin';
}

// Offer Status
class OfferStatus {
  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String rejected = 'rejected';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';

  static String getLabel(String status) {
    switch (status) {
      case pending:
        return 'Menunggu Konfirmasi';
      case accepted:
        return 'Sedang Dijemput';
      case rejected:
        return 'Ditolak';
      case completed:
        return 'Selesai';
      case cancelled:
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  static Color getColor(String status) {
    switch (status) {
      case pending:
        return Colors.orange;
      case accepted:
        return Colors.blue;
      case rejected:
        return Colors.red;
      case completed:
        return Colors.green;
      case cancelled:
        return Colors.grey;
      default:
        return Colors.black;
    }
  }
}

// Payment Status
class PaymentStatus {
  static const String pending = 'pending';
  static const String paid = 'paid';
  static const String completed = 'completed';
}

// Waste Categories
class WasteCategory {
  static const String plastik = 'plastik';
  static const String kertas = 'kertas';
  static const String logam = 'logam';
  static const String kaca = 'kaca';
  static const String organik = 'organik';

  static List<String> getAll() {
    return [plastik, kertas, logam, kaca, organik];
  }

  static String getLabel(String category) {
    switch (category) {
      case plastik:
        return 'Plastik';
      case kertas:
        return 'Kertas';
      case logam:
        return 'Logam';
      case kaca:
        return 'Kaca';
      case organik:
        return 'Organik';
      default:
        return category;
    }
  }

  static IconData getIcon(String category) {
    switch (category) {
      case plastik:
        return Icons.local_drink;
      case kertas:
        return Icons.description;
      case logam:
        return Icons.settings;
      case kaca:
        return Icons.wine_bar;
      case organik:
        return Icons.eco;
      default:
        return Icons.recycling;
    }
  }
}

// Balance Transaction Type
class BalanceTransactionType {
  static const String credit = 'credit';
  static const String debit = 'debit';
}

// Firestore Collections
class FirestoreCollections {
  static const String users = 'users';
  static const String wasteTypes = 'waste_types';
  static const String offers = 'offers';
  static const String transactions = 'transactions';
  static const String balanceHistory = 'balance_history';
}

// App Colors
class AppColors {
  static const Color primary = Color(0xFF2E7D32);
  static const Color secondary = Color(0xFF66BB6A);
  static const Color accent = Color(0xFFFFA726);
  static const Color background = Color(0xFFF5F5F5);
  static const Color textDark = Color(0xFF212121);
  static const Color textLight = Color(0xFF757575);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFF57C00);
  static const Color info = Color(0xFF1976D2);
}

// App Strings
class AppStrings {
  static const String appName = 'Pilahin Jual Beli';
  static const String appTagline = 'Platform Bank Sampah Digital';

  // Auth
  static const String login = 'Masuk';
  static const String register = 'Daftar';
  static const String logout = 'Keluar';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Konfirmasi Password';
  static const String forgotPassword = 'Lupa Password?';

  // Common
  static const String save = 'Simpan';
  static const String cancel = 'Batal';
  static const String delete = 'Hapus';
  static const String edit = 'Edit';
  static const String add = 'Tambah';
  static const String search = 'Cari';
  static const String filter = 'Filter';
  static const String loading = 'Memuat...';
  static const String noData = 'Tidak ada data';
  static const String error = 'Terjadi kesalahan';
  static const String success = 'Berhasil';
}
