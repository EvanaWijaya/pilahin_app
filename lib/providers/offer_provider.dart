import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/offer_model.dart';
import '../models/waste_type_model.dart';
import '../utils/constants.dart';

class OfferProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<OfferModel> _offers = [];
  List<OfferModel> _myOffers = [];
  List<OfferModel> _pendingOffers = [];
  bool _isLoading = false;
  String? _error;

  List<OfferModel> get offers => _offers;
  List<OfferModel> get myOffers => _myOffers;
  List<OfferModel> get pendingOffers => _pendingOffers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch offers for warga (by user ID)
  Future<void> fetchMyOffers(String wargaId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔍 Fetching offers for wargaId: $wargaId');

      // Simple query without orderBy (to avoid index requirement)
      final snapshot = await _firestore
          .collection(FirestoreCollections.offers)
          .where('wargaId', isEqualTo: wargaId)
          .get();

      print('✅ Query returned ${snapshot.docs.length} documents');

      _myOffers = snapshot.docs
          .map((doc) {
            try {
              return OfferModel.fromFirestore(doc);
            } catch (e) {
              print('❌ Error parsing offer ${doc.id}: $e');
              return null;
            }
          })
          .where((offer) => offer != null)
          .cast<OfferModel>()
          .toList();

      // Sort in memory
      _myOffers.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      print('✅ Successfully parsed ${_myOffers.length} offers');
    } catch (e) {
      print('❌ Error fetching offers: $e');
      _error = 'Gagal memuat penawaran: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch pending offers for pengepul
  Future<void> fetchPendingOffers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection(FirestoreCollections.offers)
          .where('status', isEqualTo: OfferStatus.pending)
          .orderBy('createdAt', descending: true)
          .get();

      _pendingOffers = snapshot.docs
          .map((doc) => OfferModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat penawaran: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch offers accepted by specific pengepul
  Future<void> fetchAcceptedOffers(String pengepulId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection(FirestoreCollections.offers)
          .where('pengepulId', isEqualTo: pengepulId)
          .where('status', isEqualTo: OfferStatus.accepted)
          .orderBy('createdAt', descending: true)
          .get();

      _offers = snapshot.docs
          .map((doc) => OfferModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat penawaran: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch all offers (Admin)
  Future<void> fetchAllOffers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection(FirestoreCollections.offers)
          .orderBy('createdAt', descending: true)
          .limit(100)
          .get();

      _offers = snapshot.docs
          .map((doc) => OfferModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat penawaran: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Create new offer (Warga)
  Future<String?> createOffer({
    required String wargaId,
    required String wargaName,
    required String wargaAddress,
    required String wargaPhone,
    required List<WasteItem> items,
    String? imageUrl,
    String notes = '',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Calculate estimated total
      double estimatedTotal = items.fold(
        0,
        (sum, item) => sum + (item.estimatedWeight * item.pricePerKg),
      );

      final now = DateTime.now();
      final offer = OfferModel(
        id: '',
        wargaId: wargaId,
        wargaName: wargaName,
        wargaAddress: wargaAddress,
        wargaPhone: wargaPhone,
        items: items,
        estimatedTotal: estimatedTotal,
        imageUrl: imageUrl,
        status: OfferStatus.pending,
        notes: notes,
        createdAt: now,
        updatedAt: now,
      );

      final docRef = await _firestore
          .collection(FirestoreCollections.offers)
          .add(offer.toFirestore());

      _isLoading = false;
      notifyListeners();
      return docRef.id;
    } catch (e) {
      _error = 'Gagal membuat penawaran: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Accept offer (Pengepul)
  Future<bool> acceptOffer(
    String offerId,
    String pengepulId,
    String pengepulName,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestore
          .collection(FirestoreCollections.offers)
          .doc(offerId)
          .update({
            'status': OfferStatus.accepted,
            'pengepulId': pengepulId,
            'pengepulName': pengepulName,
            'updatedAt': Timestamp.now(),
          });

      // Refresh lists
      await fetchPendingOffers();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal menerima penawaran: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Reject offer (Pengepul)
  Future<bool> rejectOffer(String offerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestore
          .collection(FirestoreCollections.offers)
          .doc(offerId)
          .update({
            'status': OfferStatus.rejected,
            'updatedAt': Timestamp.now(),
          });

      // Refresh lists
      await fetchPendingOffers();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal menolak penawaran: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Complete offer (after transaction created)
  Future<bool> completeOffer(String offerId) async {
    try {
      await _firestore
          .collection(FirestoreCollections.offers)
          .doc(offerId)
          .update({
            'status': OfferStatus.completed,
            'updatedAt': Timestamp.now(),
          });
      return true;
    } catch (e) {
      _error = 'Gagal menyelesaikan penawaran: ${e.toString()}';
      return false;
    }
  }

  // Cancel offer (Warga)
  Future<bool> cancelOffer(String offerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestore
          .collection(FirestoreCollections.offers)
          .doc(offerId)
          .update({
            'status': OfferStatus.cancelled,
            'updatedAt': Timestamp.now(),
          });

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal membatalkan penawaran: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get offer by ID
  Future<OfferModel?> getOfferById(String offerId) async {
    try {
      final doc = await _firestore
          .collection(FirestoreCollections.offers)
          .doc(offerId)
          .get();

      if (doc.exists) {
        return OfferModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      _error = 'Gagal memuat detail penawaran: ${e.toString()}';
      return null;
    }
  }

  // Get offers statistics
  Map<String, int> getOfferStats() {
    return {
      'total': _myOffers.length,
      'pending': _myOffers.where((o) => o.status == OfferStatus.pending).length,
      'accepted': _myOffers
          .where((o) => o.status == OfferStatus.accepted)
          .length,
      'completed': _myOffers
          .where((o) => o.status == OfferStatus.completed)
          .length,
      'rejected': _myOffers
          .where((o) => o.status == OfferStatus.rejected)
          .length,
    };
  }

  // Get total estimated value
  double getTotalEstimatedValue() {
    return _myOffers.fold(0, (sum, offer) => sum + offer.estimatedTotal);
  }

  // Filter offers by status
  List<OfferModel> filterByStatus(String status) {
    return _myOffers.where((o) => o.status == status).toList();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Listen to real-time updates for pending offers (Pengepul)
  Stream<List<OfferModel>> getPendingOffersStream() {
    return _firestore
        .collection(FirestoreCollections.offers)
        .where('status', isEqualTo: OfferStatus.pending)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OfferModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Listen to real-time updates for my offers (Warga)
  Stream<List<OfferModel>> getMyOffersStream(String wargaId) {
    return _firestore
        .collection(FirestoreCollections.offers)
        .where('wargaId', isEqualTo: wargaId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OfferModel.fromFirestore(doc))
              .toList(),
        );
  }
}
