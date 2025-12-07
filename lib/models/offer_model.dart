import 'package:cloud_firestore/cloud_firestore.dart';
import 'waste_type_model.dart';

class OfferModel {
  final String id;
  final String wargaId;
  final String wargaName;
  final String wargaAddress;
  final String wargaPhone;
  final List<WasteItem> items;
  final double estimatedTotal;
  final String? imageUrl;
  final String status;
  final String? pengepulId;
  final String? pengepulName;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  OfferModel({
    required this.id,
    required this.wargaId,
    required this.wargaName,
    required this.wargaAddress,
    required this.wargaPhone,
    required this.items,
    required this.estimatedTotal,
    this.imageUrl,
    required this.status,
    this.pengepulId,
    this.pengepulName,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  // From Firestore
  factory OfferModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    List<WasteItem> items = [];
    if (data['items'] != null) {
      items = (data['items'] as List)
          .map((item) => WasteItem.fromMap(item as Map<String, dynamic>))
          .toList();
    }

    return OfferModel(
      id: doc.id,
      wargaId: data['wargaId'] ?? '',
      wargaName: data['wargaName'] ?? '',
      wargaAddress: data['wargaAddress'] ?? '',
      wargaPhone: data['wargaPhone'] ?? '',
      items: items,
      estimatedTotal: (data['estimatedTotal'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'],
      status: data['status'] ?? 'pending',
      pengepulId: data['pengepulId'],
      pengepulName: data['pengepulName'],
      notes: data['notes'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // To Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'wargaId': wargaId,
      'wargaName': wargaName,
      'wargaAddress': wargaAddress,
      'wargaPhone': wargaPhone,
      'items': items.map((item) => item.toMap()).toList(),
      'estimatedTotal': estimatedTotal,
      'imageUrl': imageUrl,
      'status': status,
      'pengepulId': pengepulId,
      'pengepulName': pengepulName,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with
  OfferModel copyWith({
    String? id,
    String? wargaId,
    String? wargaName,
    String? wargaAddress,
    String? wargaPhone,
    List<WasteItem>? items,
    double? estimatedTotal,
    String? imageUrl,
    String? status,
    String? pengepulId,
    String? pengepulName,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OfferModel(
      id: id ?? this.id,
      wargaId: wargaId ?? this.wargaId,
      wargaName: wargaName ?? this.wargaName,
      wargaAddress: wargaAddress ?? this.wargaAddress,
      wargaPhone: wargaPhone ?? this.wargaPhone,
      items: items ?? this.items,
      estimatedTotal: estimatedTotal ?? this.estimatedTotal,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      pengepulId: pengepulId ?? this.pengepulId,
      pengepulName: pengepulName ?? this.pengepulName,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper untuk total berat
  double get totalWeight {
    return items.fold(0, (sum, item) => sum + item.estimatedWeight);
  }

  // Helper untuk cek apakah pending
  bool get isPending => status == 'pending';
  
  // Helper untuk cek apakah accepted
  bool get isAccepted => status == 'accepted';
  
  // Helper untuk cek apakah completed
  bool get isCompleted => status == 'completed';
}