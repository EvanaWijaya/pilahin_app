import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';

// Import screens
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/warga/warga_home_screen.dart';
import '../screens/warga/warga_profile_screen.dart';
import '../screens/warga/warga_saldo_screen.dart';
import '../screens/warga/jual_sampah_screen.dart';
import '../screens/warga/riwayat_transaksi_screen.dart';
import '../screens/pengepul/pengepul_home_screen.dart';
import '../screens/pengepul/pengepul_offers_screen.dart';
import '../screens/pengepul/pengepul_riwayat_screen.dart';
import '../screens/pengepul/pengepul_profile_screen.dart';
import '../screens/admin/admin_home_screen.dart';
import '../screens/admin/dashboard_screen.dart';
import '../screens/admin/kelola_harga_screen.dart';
import '../screens/admin/kelola_user_screen.dart';

// Splash/Loading Screen
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.recycling, size: 64, color: AppColors.primary),
            const SizedBox(height: 16),
            Text('Pilahin', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 8),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

// GoRouter configuration
final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) {
    final authProvider = context.read<AuthProvider>();
    final isAuthenticated = authProvider.isAuthenticated;
    final userRole = authProvider.userRole;

    // Paths that don't require authentication
    final isAuthPath =
        state.matchedLocation == '/login' ||
        state.matchedLocation == '/register';
    final isSplash = state.matchedLocation == '/splash';

    // If on splash, check auth and redirect accordingly
    if (isSplash) {
      if (isAuthenticated) {
        // Redirect based on role
        switch (userRole) {
          case UserRole.warga:
            return '/warga';
          case UserRole.pengepul:
            return '/pengepul';
          case UserRole.admin:
            return '/admin';
          default:
            return '/login';
        }
      } else {
        return '/login';
      }
    }

    // If not authenticated and trying to access protected route
    if (!isAuthenticated && !isAuthPath) {
      return '/login';
    }

    // If authenticated and trying to access auth pages
    if (isAuthenticated && isAuthPath) {
      switch (userRole) {
        case UserRole.warga:
          return '/warga';
        case UserRole.pengepul:
          return '/pengepul';
        case UserRole.admin:
          return '/admin';
        default:
          return '/login';
      }
    }

    return null; // No redirect needed
  },
  routes: [
    // Splash Screen
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),

    // Auth Routes
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),

    // Warga Routes
    GoRoute(
      path: '/warga',
      builder: (context, state) => const WargaHomeScreen(),
    ),
    GoRoute(
      path: '/warga/jual-sampah',
      builder: (context, state) => const JualSampahScreen(),
    ),
    GoRoute(
      path: '/warga/riwayat',
      builder: (context, state) => const RiwayatTransaksiScreen(),
    ),
    GoRoute(
      path: '/warga/profil',
      builder: (context, state) => const WargaProfileScreen(),
    ),
    GoRoute(
      path: '/warga/saldo',
      builder: (context, state) => const WargaSaldoScreen(),
    ),

    // Pengepul Routes
    GoRoute(
      path: '/pengepul',
      builder: (context, state) => const PengepulHomeScreen(),
    ),
    GoRoute(
      path: '/pengepul/offers',
      builder: (context, state) => const PengepulOffersScreen(),
    ),
    GoRoute(
      path: '/pengepul/riwayat',
      builder: (context, state) => const PengepulRiwayatScreen(),
    ),
    GoRoute(
      path: '/pengepul/profil',
      builder: (context, state) => const PengepulProfileScreen(),
    ),

    // Admin Routes
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminHomeScreen(),
    ),
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/admin/harga',
      builder: (context, state) => const KelolaHargaScreen(),
    ),
    GoRoute(
      path: '/admin/users',
      builder: (context, state) => const KelolaUserScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Halaman tidak ditemukan',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(state.error.toString()),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/login'),
            child: const Text('Kembali ke Login'),
          ),
        ],
      ),
    ),
  ),
);
