import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../models/offer_model.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/pengepul/filter_chipbar.dart';
import '../../widgets/pengepul/offer_cardaction.dart';
import '../../widgets/pengepul/offer_detail_sheet.dart';
import '../../widgets/pengepul/accept_offer_dialog.dart';

class PengepulOffersScreen extends StatefulWidget {
  const PengepulOffersScreen({super.key});

  @override
  State<PengepulOffersScreen> createState() => _PengepulOffersScreenState();
}

class _PengepulOffersScreenState extends State<PengepulOffersScreen> {
  String _selectedFilter = 'pending';

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Penawaran'), elevation: 0),
      body: Column(
        children: [
          FilterChipBar(
            selectedFilter: _selectedFilter,
            onFilterChanged: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              child: _buildOffersList(user),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOffersList(user) {
    return StreamBuilder<QuerySnapshot>(
      stream: _getOffersStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          print('❌ ERROR: ${snapshot.error}');
          return _buildErrorState();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState();
        }

        final offers = snapshot.data!.docs
            .map((doc) => OfferModel.fromFirestore(doc))
            .toList();

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          itemCount: offers.length,
          itemBuilder: (context, index) {
            final offer = offers[index];
            return OfferCardWithActions(
              offer: offer,
              onTap: () => _showOfferDetail(offer, user),
              onAccept: offer.status == 'pending'
                  ? () => _acceptOffer(offer, user)
                  : null,
            );
          },
        );
      },
    );
  }

  Stream<QuerySnapshot> _getOffersStream() {
    final collection = FirebaseFirestore.instance.collection(
      FirestoreCollections.offers,
    );

    if (_selectedFilter == 'all') {
      return collection.orderBy('createdAt', descending: true).snapshots();
    }

    return collection
        .where('status', isEqualTo: _selectedFilter)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Gagal memuat penawaran',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Silakan coba lagi nanti',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => setState(() {}),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'Belum Ada Penawaran',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedFilter == 'all'
                  ? 'Penawaran dari warga akan muncul di sini'
                  : 'Tidak ada penawaran dengan status ${Helpers.getStatusText(_selectedFilter).toLowerCase()}',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  void _showOfferDetail(OfferModel offer, user) {
    OfferDetailSheet.show(
      context,
      offer,
      onAccept: offer.status == 'pending'
          ? () => _acceptOffer(offer, user)
          : null,
    );
  }

  void _acceptOffer(OfferModel offer, user) {
    AcceptOfferDialog.show(context, offer, user?.id ?? '', user?.name ?? '');
  }
}
