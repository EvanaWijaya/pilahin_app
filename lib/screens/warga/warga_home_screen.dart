import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/welcome_card.dart';
import '../../widgets/common/menu_card.dart';
import '../../widgets/warga/balance_card.dart';

class WargaHomeScreen extends StatelessWidget {
  const WargaHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Warga'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WelcomeCard(name: user?.name ?? 'Warga', icon: Icons.person),
            const SizedBox(height: 16),
            BalanceCard(balance: user?.balance ?? 0),
            const SizedBox(height: 24),
            Text(
              'Menu Utama',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: const [
                MenuCard(
                  title: 'Jual Sampah',
                  icon: Icons.sell,
                  color: Colors.green,
                  route: '/warga/jual-sampah',
                ),
                MenuCard(
                  title: 'Riwayat Transaksi',
                  icon: Icons.history,
                  color: Colors.blue,
                  route: '/warga/riwayat',
                ),
                MenuCard(
                  title: 'Saldo',
                  icon: Icons.account_balance_wallet,
                  color: Colors.orange,
                  route: '/warga/saldo',
                ),
                MenuCard(
                  title: 'Profil',
                  icon: Icons.person,
                  color: Colors.purple,
                  route: '/warga/profil',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
