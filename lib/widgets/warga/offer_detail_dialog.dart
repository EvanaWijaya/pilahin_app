import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/offer_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';

class OfferDetailDialog extends StatelessWidget {
  final OfferModel offer;
  final VoidCallback? onCancel;

  const OfferDetailDialog({
    super.key,
    required this.offer,
    this.onCancel,
  });

  static void show(
    BuildContext context,
    OfferModel offer, {
    VoidCallback? onCancel,
  }) {
    showDialog(
      context: context,
      builder: (context) => OfferDetailDialog(
        offer: offer,
        onCancel: onCancel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Detail Penawaran'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Status', OfferStatus.getLabel(offer.status)),
            const SizedBox(height: 12),
            _buildDetailRow(
              'Tanggal',
              DateFormat('dd MMMM yyyy, HH:mm').format(offer.createdAt),
            ),
            const SizedBox(height: 12),
            const Text(
              'Jenis Sampah:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...offer.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${item.wasteTypeName}: ${item.estimatedWeight} kg × ${Formatters.formatCurrency(item.pricePerKg.toInt())}',
                ),
              );
            }),
            const SizedBox(height: 12),
            _buildDetailRow(
              'Total Estimasi',
              Formatters.formatCurrency(offer.estimatedTotal.toInt()),
            ),
            if (offer.pengepulName != null) ...[
              const SizedBox(height: 12),
              _buildDetailRow('Pengepul', offer.pengepulName!),
            ],
            if (offer.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildDetailRow('Catatan', offer.notes),
            ],
          ],
        ),
      ),
      actions: [
        if (offer.isPending && onCancel != null)
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onCancel!();
            },
            child: const Text(
              'Batalkan',
              style: TextStyle(color: Colors.red),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}