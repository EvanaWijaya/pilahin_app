import 'package:cloud_firestore/cloud_firestore.dart';
import 'waste_type_model.dart';

class TransactionModel {
  final String id;
  final String offerId;
  final String wargaId;
  final String wargaName;
  final String pengepulId;
  final String pengepulName;
  final List<WasteItem> items;
  final double estimatedTotal;
  final double actualTotal;
  final String paymentStatus;
  final String paymentMethod;
  final DateTime? pickupDate;
  final DateTime? completedDate;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  TransactionModel({
    required this.id,
    required this.offerId,
    required this.wargaId,
    required this.wargaName,
    required this.pengepulId,
    required this.pengepulName,
    required this.items,
    required this.estimatedTotal,
    required this.actualTotal,
    required this.paymentStatus,
    this.paymentMethod = 'saldo',
    this.pickupDate,
    this.completedDate,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  // From Firestore
  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    List<WasteItem> items = [];
    if (data['items'] != null) {
      items = (data['items'] as List)
          .map((item) => WasteItem.fromMap(item as Map<String, dynamic>))
          .toList();
    }

    return TransactionModel(
      id: doc.id,
      offerId: data['offerId'] ?? '',
      wargaId: data['wargaId'] ?? '',
      wargaName: data['wargaName'] ?? '',
      pengepulId: data['pengepulId'] ?? '',
      pengepulName: data['pengepulName'] ?? '',
      items: items,
      estimatedTotal: (data['estimatedTotal'] ?? 0).toDouble(),
      actualTotal: (data['actualTotal'] ?? 0).toDouble(),
      paymentStatus: data['paymentStatus'] ?? 'pending',
      paymentMethod: data['paymentMethod'] ?? 'saldo',
      pickupDate: data['pickupDate'] != null
          ? (data['pickupDate'] as Timestamp).toDate()
          : null,
      completedDate: data['completedDate'] != null
          ? (data['completedDate'] as Timestamp).toDate()
          : null,
      notes: data['notes'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // To Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'offerId': offerId,
      'wargaId': wargaId,
      'wargaName': wargaName,
      'pengepulId': pengepulId,
      'pengepulName': pengepulName,
      'items': items.map((item) => item.toMap()).toList(),
      'estimatedTotal': estimatedTotal,
      'actualTotal': actualTotal,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'pickupDate': pickupDate != null ? Timestamp.fromDate(pickupDate!) : null,
      'completedDate': completedDate != null
          ? Timestamp.fromDate(completedDate!)
          : null,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with
  TransactionModel copyWith({
    String? id,
    String? offerId,
    String? wargaId,
    String? wargaName,
    String? pengepulId,
    String? pengepulName,
    List<WasteItem>? items,
    double? estimatedTotal,
    double? actualTotal,
    String? paymentStatus,
    String? paymentMethod,
    DateTime? pickupDate,
    DateTime? completedDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      offerId: offerId ?? this.offerId,
      wargaId: wargaId ?? this.wargaId,
      wargaName: wargaName ?? this.wargaName,
      pengepulId: pengepulId ?? this.pengepulId,
      pengepulName: pengepulName ?? this.pengepulName,
      items: items ?? this.items,
      estimatedTotal: estimatedTotal ?? this.estimatedTotal,
      actualTotal: actualTotal ?? this.actualTotal,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      pickupDate: pickupDate ?? this.pickupDate,
      completedDate: completedDate ?? this.completedDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper untuk total berat aktual
  double get totalActualWeight {
    return items.fold(
      0,
      (sum, item) => sum + (item.actualWeight ?? item.estimatedWeight),
    );
  }

  // Helper status
  bool get isPending => paymentStatus == 'pending';
  bool get isPaid => paymentStatus == 'paid';
  bool get isCompleted => paymentStatus == 'completed';
}
