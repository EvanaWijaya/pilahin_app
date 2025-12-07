import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../models/transaction_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/warga/balance_info_widget.dart';
import '../../widgets/warga/action_buttons_row.dart';
import '../../widgets/warga/transaction_list_card.dart';
import '../../widgets/warga/transaction_detail_sheet.dart';
import '../../widgets/warga/withdraw_dialog.dart';
import '../../widgets/common/empty_state.dart';

class WargaSaldoScreen extends StatefulWidget {
  const WargaSaldoScreen({super.key});

  @override
  State<WargaSaldoScreen> createState() => _WargaSaldoScreenState();
}

class _WargaSaldoScreenState extends State<WargaSaldoScreen> {
  String _selectedFilter = 'all';

  double _calculateTotalIncome(List<TransactionModel> transactions) {
    return transactions
        .where((t) => t.paymentStatus == 'completed')
        .fold(0, (sum, t) => sum + t.actualTotal);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('User tidak ditemukan')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Saldo'), elevation: 0),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBalanceCard(user),
              const SizedBox(height: 24),
              ActionButtonsRow(
                onWithdraw: () => WithdrawDialog.show(context, user.balance),
                onSellWaste: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 24),
              _buildFilterSection(context),
              const SizedBox(height: 16),
              _buildTransactionsList(user.id),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(user) {
    return Card(
      color: AppColors.primary,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Total Saldo',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              Formatters.formatCurrency(user.balance.toInt()),
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            _buildBalanceStats(user.id),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceStats(String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(FirestoreCollections.transactions)
          .where('wargaId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        double totalIncome = 0;
        if (snapshot.hasData) {
          final transactions = snapshot.data!.docs
              .map((doc) => TransactionModel.fromFirestore(doc))
              .toList();
          totalIncome = _calculateTotalIncome(transactions);
        }

        return Row(
          children: [
            Expanded(
              child: BalanceInfoWidget(
                label: 'Total Pemasukan',
                amount: totalIncome.toInt(),
                icon: Icons.trending_up,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: BalanceInfoWidget(
                label: 'Saldo Tersedia',
                amount: context
                    .watch<AuthProvider>()
                    .currentUser!
                    .balance
                    .toInt(),
                icon: Icons.account_balance,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterSection(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Riwayat Transaksi',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'all',
              label: Text('Semua', style: TextStyle(fontSize: 12)),
            ),
            ButtonSegment(
              value: 'completed',
              label: Text('Selesai', style: TextStyle(fontSize: 12)),
            ),
            ButtonSegment(
              value: 'pending',
              label: Text('Pending', style: TextStyle(fontSize: 12)),
            ),
          ],
          selected: {_selectedFilter},
          onSelectionChanged: (Set<String> newSelection) {
            setState(() {
              _selectedFilter = newSelection.first;
            });
          },
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith<Color>((
              Set<WidgetState> states,
            ) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.primary;
              }
              return Colors.grey.shade200;
            }),
            foregroundColor: WidgetStateProperty.resolveWith<Color>((
              Set<WidgetState> states,
            ) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              return Colors.grey.shade700;
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsList(String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(FirestoreCollections.transactions)
          .where('wargaId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(20)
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
          return const EmptyState(
            icon: Icons.error_outline,
            message: 'Gagal memuat transaksi',
            subtitle: 'Silakan coba lagi nanti',
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyState(
            icon: Icons.receipt_long_outlined,
            message: 'Belum Ada Transaksi',
            subtitle: 'Mulai jual sampah untuk melihat riwayat transaksi',
          );
        }

        final transactions = snapshot.data!.docs
            .map((doc) => TransactionModel.fromFirestore(doc))
            .where((transaction) {
              if (_selectedFilter == 'completed') {
                return transaction.paymentStatus == 'completed';
              } else if (_selectedFilter == 'pending') {
                return transaction.paymentStatus == 'pending';
              }
              return true;
            })
            .toList();

        if (transactions.isEmpty) {
          return const EmptyState(
            icon: Icons.filter_list_off,
            message: 'Tidak ada transaksi',
            subtitle: 'Tidak ada transaksi untuk filter ini',
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final transaction = transactions[index];
            return TransactionListCard(
              transaction: transaction,
              onTap: () => TransactionDetailSheet.show(context, transaction),
            );
          },
        );
      },
    );
  }
}
