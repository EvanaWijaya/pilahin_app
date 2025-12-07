import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/waste_type_model.dart';
import '../utils/constants.dart';

class WasteProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<WasteTypeModel> _wasteTypes = [];
  List<WasteTypeModel> _activeWasteTypes = [];
  bool _isLoading = false;
  String? _error;

  List<WasteTypeModel> get waste_types => _wasteTypes;
  List<WasteTypeModel> get activeWasteTypes => _activeWasteTypes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch all waste types
  Future<void> fetchWasteTypes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection(FirestoreCollections.wasteTypes)
          .orderBy('name')
          .get();

      _wasteTypes = [];
      _activeWasteTypes = [];

      for (var doc in snapshot.docs) {
        try {
          final wasteType = WasteTypeModel.fromFirestore(doc);
          _wasteTypes.add(wasteType);
          if (wasteType.isActive) {
            _activeWasteTypes.add(wasteType);
          }
        } catch (e) {
          print('Error parsing waste type ${doc.id}: $e');
          // Skip invalid document
        }
      }
    } catch (e) {
      _error = 'Gagal memuat data sampah: ${e.toString()}';
      _wasteTypes = [];
      _activeWasteTypes = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch waste types by category
  Future<void> fetchByCategory(String category) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection(FirestoreCollections.wasteTypes)
          .where('category', isEqualTo: category)
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .get();

      _activeWasteTypes = snapshot.docs
          .map((doc) => WasteTypeModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat data: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Get waste type by ID
  WasteTypeModel? getById(String id) {
    try {
      return _wasteTypes.firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }

  // Add new waste type (Admin only)
  Future<bool> addWasteType({
    required String name,
    required String category,
    required double pricePerKg,
    required String description,
    String? imageUrl,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final now = DateTime.now();

      // Create map directly instead of using model
      final wasteTypeData = {
        'name': name,
        'category': category,
        'pricePerKg': pricePerKg,
        'description': description,
        'imageUrl': imageUrl,
        'isActive': true,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      };

      await _firestore
          .collection(FirestoreCollections.wasteTypes)
          .add(wasteTypeData);

      // Refresh list
      await fetchWasteTypes();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal menambahkan jenis sampah: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update waste type (Admin only)
  Future<bool> updateWasteType({
    required String id,
    String? name,
    String? category,
    double? pricePerKg,
    String? description,
    String? imageUrl,
    bool? isActive,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (category != null) updates['category'] = category;
      if (pricePerKg != null) updates['pricePerKg'] = pricePerKg;
      if (description != null) updates['description'] = description;
      if (imageUrl != null) updates['imageUrl'] = imageUrl;
      if (isActive != null) updates['isActive'] = isActive;
      updates['updatedAt'] = Timestamp.now();

      await _firestore
          .collection(FirestoreCollections.wasteTypes)
          .doc(id)
          .update(updates);

      // Refresh list
      await fetchWasteTypes();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal memperbarui jenis sampah: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete waste type (Admin only)
  Future<bool> deleteWasteType(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestore
          .collection(FirestoreCollections.wasteTypes)
          .doc(id)
          .delete();

      // Refresh list
      await fetchWasteTypes();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal menghapus jenis sampah: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Toggle active status (soft delete)
  Future<bool> toggleActive(String id, bool isActive) async {
    return await updateWasteType(id: id, isActive: isActive);
  }

  // Get waste types by category (getter)
  List<WasteTypeModel> getByCategory(String category) {
    return _activeWasteTypes.where((w) => w.category == category).toList();
  }

  // Calculate total price
  double calculatePrice(String wasteTypeId, double weight) {
    final wasteType = getById(wasteTypeId);
    if (wasteType == null) return 0;
    return wasteType.pricePerKg * weight;
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Get statistics
  Map<String, int> getCategoryStats() {
    final stats = <String, int>{};
    for (final category in WasteCategory.getAll()) {
      stats[category] = _activeWasteTypes
          .where((w) => w.category == category)
          .length;
    }
    return stats;
  }

  // Get average price by category
  Map<String, double> getAveragePriceByCategory() {
    final avgPrices = <String, double>{};

    for (final category in WasteCategory.getAll()) {
      final items = _activeWasteTypes.where((w) => w.category == category);
      if (items.isNotEmpty) {
        final total = items.fold(0.0, (sum, item) => sum + item.pricePerKg);
        avgPrices[category] = total / items.length;
      } else {
        avgPrices[category] = 0;
      }
    }

    return avgPrices;
  }
}
