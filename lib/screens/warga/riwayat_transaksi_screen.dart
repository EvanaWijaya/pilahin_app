import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/offer_provider.dart';
import '../../models/offer_model.dart';
import '../../utils/constants.dart';
import '../../widgets/common/status_filter_bar.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/warga/transaction_history_card.dart';
import '../../widgets/warga/offer_detail_dialog.dart';

class RiwayatTransaksiScreen extends StatefulWidget {
  const RiwayatTransaksiScreen({super.key});

  @override
  State<RiwayatTransaksiScreen> createState() => _RiwayatTransaksiScreenState();
}

class _RiwayatTransaksiScreenState extends State<RiwayatTransaksiScreen> {
  String _selectedStatus = 'Semua';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    if (user != null) {
      await context.read<OfferProvider>().fetchMyOffers(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: Column(
        children: [
          StatusFilterBar(
            selectedStatus: _selectedStatus,
            onStatusChanged: (status) {
              setState(() {
                _selectedStatus = status;
              });
            },
          ),
          Expanded(child: _buildOffersList()),
        ],
      ),
    );
  }

  Widget _buildOffersList() {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    if (user == null) {
      return const Center(child: Text('User tidak ditemukan'));
    }

    return StreamBuilder<List<OfferModel>>(
      stream: context.read<OfferProvider>().getMyOffersStream(user.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _buildErrorState();
        }

        var offers = snapshot.data ?? [];
        offers = _filterOffers(offers);

        if (offers.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: offers.length,
          itemBuilder: (context, index) {
            final offer = offers[index];
            return TransactionHistoryCard(
              offer: offer,
              onTap: () => _showOfferDetail(offer),
            );
          },
        );
      },
    );
  }

  List<OfferModel> _filterOffers(List<OfferModel> offers) {
    if (_selectedStatus == 'Semua') return offers;

    final statusMap = {
      'Menunggu': OfferStatus.pending,
      'Dijemput': OfferStatus.accepted,
      'Selesai': OfferStatus.completed,
      'Ditolak': OfferStatus.rejected,
    };

    return offers.where((o) => o.status == statusMap[_selectedStatus]).toList();
  }

  Widget _buildEmptyState() {
    return EmptyState(
      icon: Icons.inbox_outlined,
      message: _selectedStatus == 'Semua'
          ? 'Belum ada riwayat transaksi'
          : 'Tidak ada transaksi dengan status $_selectedStatus',
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text('Gagal memuat data'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => setState(() {}),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  void _showOfferDetail(OfferModel offer) {
    OfferDetailDialog.show(
      context,
      offer,
      onCancel: offer.isPending ? () => _handleCancelOffer(offer) : null,
    );
  }

  Future<void> _handleCancelOffer(OfferModel offer) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Batalkan Penawaran',
      message: 'Apakah Anda yakin ingin membatalkan penawaran ini?',
      confirmText: 'Ya, Batalkan',
      isDangerous: true,
    );

    if (confirmed && mounted) {
      final success = await context.read<OfferProvider>().cancelOffer(offer.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? 'Penawaran dibatalkan' : 'Gagal membatalkan',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}
