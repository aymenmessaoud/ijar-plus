/// Request payload sent to the FastAPI rental price prediction and smart
/// description endpoints hosted on Render.
class PropertyInput {
  final String type;
  final String district;
  final double area;
  final int rooms;
  final String condition;
  final String furnished;

  const PropertyInput({
    required this.type,
    required this.district,
    required this.area,
    required this.rooms,
    required this.condition,
    required this.furnished,
  });

  /// Maps extended UI property types (فيلا / مستودع) onto the 4 core categories
  /// supported by the trained ML model (شقة / منزل / محل تجاري / مكتب).
  String get apiMappedType {
    switch (type) {
      case 'فيلا':
        return 'منزل';
      case 'مستودع':
        return 'محل تجاري';
      default:
        return type;
    }
  }

  Map<String, dynamic> toJson() => {
        'type': apiMappedType,
        'district': district,
        'area': area,
        'rooms': rooms,
        'condition': condition,
        'furnished': furnished,
      };
}

/// Prediction range returned by POST /predict.
class PredictionResult {
  final double price;
  final double low;
  final double high;

  const PredictionResult({
    required this.price,
    required this.low,
    required this.high,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      price: (json['price'] as num).toDouble(),
      low: (json['low'] as num).toDouble(),
      high: (json['high'] as num).toDouble(),
    );
  }
}
