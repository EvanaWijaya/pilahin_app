import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';
import '../models/waste_type_model.dart';
import '../utils/constants.dart';

class TransactionProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<TransactionModel> _transactions = [];
  List<TransactionModel> _myTransactions = [];
  bool _isLoading = false;
  String? _error;

  List<TransactionModel> get transactions => _transactions;
  List<TransactionModel> get myTransactions => _myTransactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch transactions for warga
  Future<void> fetchMyTransactions(String wargaId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection(FirestoreCollections.transactions)
          .where('wargaId', isEqualTo: wargaId)
          .orderBy('createdAt', descending: true)
          .get();

      _myTransactions = snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat transaksi: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch transactions for pengepul
  Future<void> fetchPengepulTransactions(String pengepulId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection(FirestoreCollections.transactions)
          .where('pengepulId', isEqualTo: pengepulId)
          .orderBy('createdAt', descending: true)
          .get();

      _transactions = snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat transaksi: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch all transactions (Admin)
  Future<void> fetchAllTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection(FirestoreCollections.transactions)
          .orderBy('createdAt', descending: true)
          .limit(100)
          .get();

      _transactions = snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat transaksi: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Create transaction from offer (Pengepul)
  Future<String?> createTransaction({
    required String offerId,
    required String wargaId,
    required String wargaName,
    required String pengepulId,
    required String pengepulName,
    required List<WasteItem> items,
    required double estimatedTotal,
    String paymentMethod = 'saldo',
    String notes = '',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Calculate actual total from items with actualWeight
      double actualTotal = items.fold(
        0,
        (sum, item) =>
            sum +
            ((item.actualWeight ?? item.estimatedWeight) * item.pricePerKg),
      );

      final now = DateTime.now();
      final transaction = TransactionModel(
        id: '',
        offerId: offerId,
        wargaId: wargaId,
        wargaName: wargaName,
        pengepulId: pengepulId,
        pengepulName: pengepulName,
        items: items,
        estimatedTotal: estimatedTotal,
        actualTotal: actualTotal,
        paymentStatus: PaymentStatus.pending,
        paymentMethod: paymentMethod,
        pickupDate: now,
        notes: notes,
        createdAt: now,
        updatedAt: now,
      );

      final docRef = await _firestore
          .collection(FirestoreCollections.transactions)
          .add(transaction.toFirestore());

      _isLoading = false;
      notifyListeners();
      return docRef.id;
    } catch (e) {
      _error = 'Gagal membuat transaksi: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Update transaction with actual weights
  Future<bool> updateActualWeights(
    String transactionId,
    List<WasteItem> updatedItems,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Recalculate actual total
      double actualTotal = updatedItems.fold(
        0,
        (sum, item) =>
            sum +
            ((item.actualWeight ?? item.estimatedWeight) * item.pricePerKg),
      );

      await _firestore
          .collection(FirestoreCollections.transactions)
          .doc(transactionId)
          .update({
            'items': updatedItems.map((item) => item.toMap()).toList(),
            'actualTotal': actualTotal,
            'updatedAt': Timestamp.now(),
          });

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal memperbarui berat: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Complete transaction and update payment status
  Future<bool> completeTransaction(
    String transactionId,
    String wargaId,
    double amount,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final batch = _firestore.batch();

      // Update transaction status
      final transactionRef = _firestore
          .collection(FirestoreCollections.transactions)
          .doc(transactionId);
      batch.update(transactionRef, {
        'paymentStatus': PaymentStatus.completed,
        'completedDate': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });

      // Update warga balance
      final userRef = _firestore
          .collection(FirestoreCollections.users)
          .doc(wargaId);

      final userDoc = await userRef.get();
      final currentBalance = (userDoc.data()?['balance'] ?? 0).toDouble();
      final newBalance = currentBalance + amount;

      batch.update(userRef, {
        'balance': newBalance,
        'updatedAt': Timestamp.now(),
      });

      // Create balance history
      final historyRef = _firestore
          .collection(FirestoreCollections.balanceHistory)
          .doc();
      batch.set(historyRef, {
        'userId': wargaId,
        'transactionId': transactionId,
        'type': BalanceTransactionType.credit,
        'amount': amount,
        'balanceBefore': currentBalance,
        'balanceAfter': newBalance,
        'description': 'Penjualan sampah',
        'createdAt': Timestamp.now(),
      });

      await batch.commit();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal menyelesaikan transaksi: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get transaction by ID
  Future<TransactionModel?> getTransactionById(String transactionId) async {
    try {
      final doc = await _firestore
          .collection(FirestoreCollections.transactions)
          .doc(transactionId)
          .get();

      if (doc.exists) {
        return TransactionModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      _error = 'Gagal memuat detail transaksi: ${e.toString()}';
      return null;
    }
  }

  // Get transactions by date range
  Future<List<TransactionModel>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final snapshot = await _firestore
          .collection(FirestoreCollections.transactions)
          .where(
            'createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
          )
          .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat transaksi: ${e.toString()}';
      return [];
    }
  }

  // Get transaction statistics
  Map<String, dynamic> getTransactionStats() {
    final completed = _myTransactions.where(
      (t) => t.paymentStatus == PaymentStatus.completed,
    );

    double totalAmount = completed.fold(0, (sum, t) => sum + t.actualTotal);
    double totalWeight = completed.fold(
      0,
      (sum, t) => sum + t.totalActualWeight,
    );

    return {
      'total': _myTransactions.length,
      'completed': completed.length,
      'pending': _myTransactions
          .where((t) => t.paymentStatus == PaymentStatus.pending)
          .length,
      'totalAmount': totalAmount,
      'totalWeight': totalWeight,
    };
  }

  // Get monthly statistics (Admin)
  Future<Map<String, dynamic>> getMonthlyStats(int year, int month) async {
    try {
      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

      final transactions = await getTransactionsByDateRange(startDate, endDate);

      final completed = transactions.where(
        (t) => t.paymentStatus == PaymentStatus.completed,
      );

      double totalRevenue = completed.fold(0, (sum, t) => sum + t.actualTotal);
      double totalWeight = completed.fold(
        0,
        (sum, t) => sum + t.totalActualWeight,
      );

      return {
        'month': month,
        'year': year,
        'totalTransactions': transactions.length,
        'completedTransactions': completed.length,
        'totalRevenue': totalRevenue,
        'totalWeight': totalWeight,
      };
    } catch (e) {
      _error = 'Gagal memuat statistik: ${e.toString()}';
      return {};
    }
  }

  // Get waste type distribution (Admin)
  Map<String, double> getWasteTypeDistribution() {
    final distribution = <String, double>{};

    for (final transaction in _transactions) {
      for (final item in transaction.items) {
        final weight = item.actualWeight ?? item.estimatedWeight;
        distribution[item.wasteTypeName] =
            (distribution[item.wasteTypeName] ?? 0) + weight;
      }
    }

    return distribution;
  }

  // Filter transactions by payment status
  List<TransactionModel> filterByStatus(String status) {
    return _myTransactions.where((t) => t.paymentStatus == status).toList();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Listen to real-time updates for my transactions (Warga)
  Stream<List<TransactionModel>> getMyTransactionsStream(String wargaId) {
    return _firestore
        .collection(FirestoreCollections.transactions)
        .where('wargaId', isEqualTo: wargaId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TransactionModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Listen to real-time updates for pengepul transactions
  Stream<List<TransactionModel>> getPengepulTransactionsStream(
    String pengepulId,
  ) {
    return _firestore
        .collection(FirestoreCollections.transactions)
        .where('pengepulId', isEqualTo: pengepulId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TransactionModel.fromFirestore(doc))
              .toList(),
        );
  }
}
