import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/offer_model.dart';
import '../../utils/constants.dart';

class AcceptOfferDialog {
  static void show(
    BuildContext context,
    OfferModel offer,
    String pengepulId,
    String pengepulName,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terima Penawaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda yakin ingin menerima penawaran dari ${offer.wargaName}?',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow(
                    'Total Sampah',
                    '${offer.totalWeight.toStringAsFixed(1)} kg',
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Estimasi',
                    'Rp ${_formatNumber(offer.estimatedTotal.toInt())}',
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow('Alamat', offer.wargaAddress),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () =>
                _acceptOffer(context, offer, pengepulId, pengepulName),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Ya, Terima'),
          ),
        ],
      ),
    );
  }

  static Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ),
        const Text(': '),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  static String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  static Future<void> _acceptOffer(
    BuildContext context,
    OfferModel offer,
    String pengepulId,
    String pengepulName,
  ) async {
    Navigator.of(context).pop(); // Close dialog

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Update offer status to accepted
      await FirebaseFirestore.instance
          .collection(FirestoreCollections.offers)
          .doc(offer.id)
          .update({
            'status': 'accepted',
            'pengepulId': pengepulId,
            'pengepulName': pengepulName,
            'updatedAt': Timestamp.now(),
          });

      // Create transaction
      final now = DateTime.now();
      await FirebaseFirestore.instance
          .collection(FirestoreCollections.transactions)
          .add({
            'offerId': offer.id,
            'wargaId': offer.wargaId,
            'wargaName': offer.wargaName,
            'pengepulId': pengepulId,
            'pengepulName': pengepulName,
            'items': offer.items.map((item) => item.toMap()).toList(),
            'estimatedTotal': offer.estimatedTotal,
            'actualTotal': offer.estimatedTotal, // Initially same as estimated
            'paymentStatus': 'pending',
            'paymentMethod': 'saldo',
            'pickupDate': null,
            'completedDate': null,
            'notes': offer.notes,
            'createdAt': Timestamp.fromDate(now),
            'updatedAt': Timestamp.fromDate(now),
          });

      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Penawaran berhasil diterima'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menerima penawaran: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
