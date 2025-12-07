import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../models/offer_model.dart';
import '../../utils/constants.dart';
import '../../widgets/common/menu_card.dart';
import '../../widgets/common/welcome_card.dart';
import '../../widgets/pengepul/stats_card.dart';
import '../../widgets/pengepul/offer_card.dart';
import '../../widgets/pengepul/offer_detail_sheet.dart';

class PengepulHomeScreen extends StatelessWidget {
  const PengepulHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Pengepul'),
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
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WelcomeCard(name: user?.name ?? 'Pengepul', icon: Icons.business),
              const SizedBox(height: 16),
              _buildStatsCards(user),
              const SizedBox(height: 24),
              _buildMenuSection(context),
              const SizedBox(height: 24),
              _buildRecentOffersSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCards(user) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(FirestoreCollections.offers)
          .where('status', isEqualTo: 'pending')
          .snapshots(),
      builder: (context, offerSnapshot) {
        final openOffersCount = offerSnapshot.hasData
            ? offerSnapshot.data!.docs.length
            : 0;

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection(FirestoreCollections.transactions)
              .where('pengepulId', isEqualTo: user?.id ?? '')
              .where('paymentStatus', isEqualTo: 'pending')
              .snapshots(),
          builder: (context, transactionSnapshot) {
            final pendingTransactions = transactionSnapshot.hasData
                ? transactionSnapshot.data!.docs.length
                : 0;

            return Row(
              children: [
                Expanded(
                  child: StatsCard(
                    label: 'Penawaran Baru',
                    value: openOffersCount.toString(),
                    icon: Icons.local_offer,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatsCard(
                    label: 'Pending',
                    value: pendingTransactions.toString(),
                    icon: Icons.pending_actions,
                    color: Colors.orange,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              title: 'Lihat Penawaran',
              icon: Icons.local_offer,
              color: Colors.green,
              route: '/pengepul/offers',
            ),
            MenuCard(
              title: 'Riwayat Transaksi',
              icon: Icons.history,
              color: Colors.blue,
              route: '/pengepul/riwayat',
            ),
            MenuCard(
              title: 'Harga Sampah',
              icon: Icons.attach_money,
              color: Colors.purple,
              route: '/pengepul/harga-sampah',
            ),
            MenuCard(
              title: 'Profil',
              icon: Icons.person,
              color: Colors.orange,
              route: '/pengepul/profil',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentOffersSection(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Penawaran Terbaru',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                context.push('/pengepul/offers');
              },
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildOffersList(),
      ],
    );
  }

  Widget _buildOffersList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(FirestoreCollections.offers)
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildErrorState(context);
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState(context);
        }

        final offers = snapshot.data!.docs
            .map((doc) => OfferModel.fromFirestore(doc))
            .toList();

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: offers.length,
          itemBuilder: (context, index) {
            final offer = offers[index];
            return OfferCard(
              offer: offer,
              onTap: () => OfferDetailSheet.show(context, offer),
            );
          },
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Gagal memuat penawaran',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Belum Ada Penawaran',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Penawaran baru akan muncul di sini',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
