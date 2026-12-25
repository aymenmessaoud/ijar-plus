import 'dart:convert';
import '../constants/bechar_data.dart';

/// Represents a real estate listing within Wilaya Bechar, Algeria.
/// Supports monthly pricing in DZD, Algerian F-notation room counts,
/// property condition, furnished status, Google Maps links, up to 6 images,
/// and paid promotion status.
class Property {
  final String id;
  final String title;
  final String wilaya;
  final String daira;
  final String neighborhood;
  final String locationUrl;
  final double price;
  final double area;
  final int bedrooms;
  final int bathrooms;
  final String type;
  final String condition;
  final String furnished;
  final String description;
  final String phone;
  final List<String> images;
  final DateTime createdAt;
  final String ownerId;
  final bool isFavorite;
  final bool isPromoted;
  final DateTime? promotedUntil;
  final int viewsCount;

  Property({
    required this.id,
    required this.title,
    this.wilaya = BecharData.wilayaName,
    required this.daira,
    required this.neighborhood,
    this.locationUrl = '',
    required this.price,
    this.area = 0,
    required this.bedrooms,
    required this.bathrooms,
    required this.type,
    this.condition = 'جيدة',
    this.furnished = 'لا',
    this.description = '',
    this.phone = '',
    this.images = const [],
    required this.createdAt,
    required this.ownerId,
    this.isFavorite = false,
    this.isPromoted = false,
    this.promotedUntil,
    this.viewsCount = 0,
  });

  /// Returns true if the property is currently an active paid promotion.
  bool get isPromotionActive {
    if (!isPromoted) return false;
    if (promotedUntil == null) return true;
    return promotedUntil!.isAfter(DateTime.now());
  }

  /// Standard Algerian F-notation (e.g., F2, F3, F4) for residential properties.
  String get roomNotation {
    if (!BecharData.isResidentialType(type)) return '${bedrooms}G';
    return BecharData.formatRooms(bedrooms);
  }

  /// Combined display address in Wilaya Bechar.
  String get fullAddress => '$wilaya - دائرة $daira، $neighborhood';

  /// Deserializes a Property from a SQLite row or JSON map.
  factory Property.fromMap(Map<String, dynamic> map) {
    List<String> parsedImages = [];
    final rawImages = map['images'];
    if (rawImages is List) {
      parsedImages = rawImages.map((e) => e.toString()).toList();
    } else if (rawImages is String && rawImages.isNotEmpty) {
      if (rawImages.startsWith('[') && rawImages.endsWith(']')) {
        try {
          final decoded = jsonDecode(rawImages);
          if (decoded is List) {
            parsedImages = decoded.map((e) => e.toString()).toList();
          }
        } catch (_) {
          parsedImages = rawImages.split(',').map((s) => s.trim()).toList();
        }
      } else {
        parsedImages = rawImages.split(',').map((s) => s.trim()).toList();
      }
    }

    DateTime parsedDate = DateTime.now();
    final rawDate = map['createdAt'] ?? map['created_at'];
    if (rawDate is String && rawDate.isNotEmpty) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    }

    DateTime? parsedPromoDate;
    final rawPromoDate = map['promotedUntil'] ?? map['promoted_until'];
    if (rawPromoDate is String && rawPromoDate.isNotEmpty) {
      parsedPromoDate = DateTime.tryParse(rawPromoDate);
    }

    return Property(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      wilaya: map['wilaya']?.toString() ?? BecharData.wilayaName,
      daira: (map['daira'] ?? map['location'])?.toString() ?? 'بشار',
      neighborhood: (map['neighborhood'] ?? map['address'])?.toString() ?? '',
      locationUrl: (map['locationUrl'] ?? map['location_url'])?.toString() ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      area: (map['area'] as num?)?.toDouble() ?? 0.0,
      bedrooms: (map['bedrooms'] as num?)?.toInt() ?? 1,
      bathrooms: (map['bathrooms'] as num?)?.toInt() ?? 1,
      type: map['type']?.toString() ?? 'شقة',
      condition: map['condition']?.toString() ?? 'جيدة',
      furnished: map['furnished']?.toString() ?? 'لا',
      description: map['description']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      images: parsedImages.where((e) => e.isNotEmpty).take(6).toList(),
      createdAt: parsedDate,
      ownerId: (map['ownerId'] ?? map['owner_id'])?.toString() ?? '',
      isFavorite: map['isFavorite'] == true || map['isFavorite'] == 1 || map['is_favorite'] == 1,
      isPromoted: map['isPromoted'] == true || map['isPromoted'] == 1 || map['is_promoted'] == 1,
      promotedUntil: parsedPromoDate,
      viewsCount: (map['viewsCount'] ?? map['views_count'] as num?)?.toInt() ?? 0,
    );
  }

  /// Serializes the Property into a SQLite-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'wilaya': wilaya,
      'daira': daira,
      'neighborhood': neighborhood,
      'locationUrl': locationUrl,
      'price': price,
      'area': area,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'type': type,
      'condition': condition,
      'furnished': furnished,
      'description': description,
      'phone': phone,
      'images': jsonEncode(images.take(6).toList()),
      'createdAt': createdAt.toIso8601String(),
      'ownerId': ownerId,
      'isFavorite': isFavorite ? 1 : 0,
      'isPromoted': isPromoted ? 1 : 0,
      'promotedUntil': promotedUntil?.toIso8601String(),
      'viewsCount': viewsCount,
    };
  }

  Property copyWith({
    String? id,
    String? title,
    String? wilaya,
    String? daira,
    String? neighborhood,
    String? locationUrl,
    double? price,
    double? area,
    int? bedrooms,
    int? bathrooms,
    String? type,
    String? condition,
    String? furnished,
    String? description,
    String? phone,
    List<String>? images,
    DateTime? createdAt,
    String? ownerId,
    bool? isFavorite,
    bool? isPromoted,
    DateTime? promotedUntil,
    int? viewsCount,
  }) {
    return Property(
      id: id ?? this.id,
      title: title ?? this.title,
      wilaya: wilaya ?? this.wilaya,
      daira: daira ?? this.daira,
      neighborhood: neighborhood ?? this.neighborhood,
      locationUrl: locationUrl ?? this.locationUrl,
      price: price ?? this.price,
      area: area ?? this.area,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      type: type ?? this.type,
      condition: condition ?? this.condition,
      furnished: furnished ?? this.furnished,
      description: description ?? this.description,
      phone: phone ?? this.phone,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
      ownerId: ownerId ?? this.ownerId,
      isFavorite: isFavorite ?? this.isFavorite,
      isPromoted: isPromoted ?? this.isPromoted,
      promotedUntil: promotedUntil ?? this.promotedUntil,
      viewsCount: viewsCount ?? this.viewsCount,
    );
  }
}
