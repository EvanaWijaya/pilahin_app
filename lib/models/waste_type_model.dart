import 'package:cloud_firestore/cloud_firestore.dart';

class WasteTypeModel {
  final String id;
  final String name;
  final String category;
  final double pricePerKg;
  final String description;
  final String? imageUrl;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  WasteTypeModel({
    required this.id,
    required this.name,
    required this.category,
    required this.pricePerKg,
    required this.description,
    this.imageUrl,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  // From Firestore
  factory WasteTypeModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // Handle null timestamps safely
    DateTime createdAt;
    DateTime updatedAt;

    try {
      createdAt = data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now();
    } catch (e) {
      createdAt = DateTime.now();
    }

    try {
      updatedAt = data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now();
    } catch (e) {
      updatedAt = DateTime.now();
    }

    return WasteTypeModel(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? 'plastik',
      pricePerKg: (data['pricePerKg'] ?? 0).toDouble(),
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'],
      isActive: data['isActive'] ?? true,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // To Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'pricePerKg': pricePerKg,
      'description': description,
      'imageUrl': imageUrl,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with
  WasteTypeModel copyWith({
    String? id,
    String? name,
    String? category,
    double? pricePerKg,
    String? description,
    String? imageUrl,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WasteTypeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Model untuk item sampah dalam offer/transaksi
class WasteItem {
  final String wasteTypeId;
  final String wasteTypeName;
  final double estimatedWeight;
  final double? actualWeight;
  final double pricePerKg;
  final double? subtotal;

  WasteItem({
    required this.wasteTypeId,
    required this.wasteTypeName,
    required this.estimatedWeight,
    this.actualWeight,
    required this.pricePerKg,
    this.subtotal,
  });

  factory WasteItem.fromMap(Map<String, dynamic> map) {
    return WasteItem(
      wasteTypeId: map['wasteTypeId'] ?? '',
      wasteTypeName: map['wasteTypeName'] ?? '',
      estimatedWeight: (map['estimatedWeight'] ?? 0).toDouble(),
      actualWeight: map['actualWeight'] != null
          ? (map['actualWeight'] as num).toDouble()
          : null,
      pricePerKg: (map['pricePerKg'] ?? 0).toDouble(),
      subtotal: map['subtotal'] != null
          ? (map['subtotal'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'wasteTypeId': wasteTypeId,
      'wasteTypeName': wasteTypeName,
      'estimatedWeight': estimatedWeight,
      'actualWeight': actualWeight,
      'pricePerKg': pricePerKg,
      'subtotal': subtotal,
    };
  }

  double get calculatedSubtotal {
    final weight = actualWeight ?? estimatedWeight;
    return weight * pricePerKg;
  }

  WasteItem copyWith({
    String? wasteTypeId,
    String? wasteTypeName,
    double? estimatedWeight,
    double? actualWeight,
    double? pricePerKg,
    double? subtotal,
  }) {
    return WasteItem(
      wasteTypeId: wasteTypeId ?? this.wasteTypeId,
      wasteTypeName: wasteTypeName ?? this.wasteTypeName,
      estimatedWeight: estimatedWeight ?? this.estimatedWeight,
      actualWeight: actualWeight ?? this.actualWeight,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      subtotal: subtotal ?? this.subtotal,
    );
  }
}
