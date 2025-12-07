import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/offer_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../common/status_badge.dart';

class TransactionHistoryCard extends StatelessWidget {
  final OfferModel offer;
  final VoidCallback onTap;

  const TransactionHistoryCard({
    super.key,
    required this.offer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 12),
              _buildItemsList(context),
              const Divider(),
              _buildTotal(context),
              if (offer.pengepulName != null) ...[
                const SizedBox(height: 8),
                _buildPengepulInfo(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          DateFormat('dd MMM yyyy, HH:mm').format(offer.createdAt),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textLight,
              ),
        ),
        StatusBadge(status: offer.status),
      ],
    );
  }

  Widget _buildItemsList(BuildContext context) {
    return Column(
      children: offer.items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              const Icon(
                Icons.delete_outline,
                size: 16,
                color: AppColors.textLight,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${item.wasteTypeName} - ${item.estimatedWeight} kg',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Text(
                Formatters.formatCurrency(
                  (item.estimatedWeight * item.pricePerKg).toInt(),
                ),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTotal(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Total Estimasi',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          Formatters.formatCurrency(offer.estimatedTotal.toInt()),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildPengepulInfo(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.local_shipping,
          size: 16,
          color: AppColors.textLight,
        ),
        const SizedBox(width: 8),
        Text(
          'Pengepul: ${offer.pengepulName}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}