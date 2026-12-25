/// Represents a rental booking request submitted by a tenant for a property.
class Booking {
  final int id;
  final String propertyId;
  final String propertyTitle;
  final int tenantId;
  final String tenantName;
  final String ownerId;
  final DateTime startDate;
  final int months;
  final double totalPrice;
  final String notes;
  final String status; // pending, approved, rejected, cancelled
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.tenantId,
    required this.tenantName,
    required this.ownerId,
    required this.startDate,
    this.months = 1,
    this.totalPrice = 0,
    this.notes = '',
    this.status = 'pending',
    required this.createdAt,
  });

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: (map['id'] as num?)?.toInt() ?? 0,
      propertyId: map['property_id']?.toString() ?? '',
      propertyTitle: map['property_title']?.toString() ?? '',
      tenantId: (map['tenant_id'] as num?)?.toInt() ?? 0,
      tenantName: map['tenant_name']?.toString() ?? '',
      ownerId: map['owner_id']?.toString() ?? '',
      startDate: DateTime.tryParse(map['start_date']?.toString() ?? '') ?? DateTime.now(),
      months: (map['months'] as num?)?.toInt() ?? 1,
      totalPrice: (map['total_price'] as num?)?.toDouble() ?? 0,
      notes: map['notes']?.toString() ?? '',
      status: map['status']?.toString() ?? 'pending',
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'property_id': propertyId,
      'property_title': propertyTitle,
      'tenant_id': tenantId,
      'tenant_name': tenantName,
      'owner_id': ownerId,
      'start_date': startDate.toIso8601String(),
      'months': months,
      'total_price': totalPrice,
      'notes': notes,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get statusLabel {
    switch (status) {
      case 'approved':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      case 'cancelled':
        return 'ملغى';
      default:
        return 'قيد المراجعة';
    }
  }
}
