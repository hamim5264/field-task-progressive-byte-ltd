import '../../domain/entities/location.dart';

class LocationModel extends Location {
  const LocationModel({
    required super.id,
    required super.locationName,
    required super.latitude,
    required super.longitude,
    required super.radiusM,
    super.isActive = true,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      locationName: json['location_name'] ?? json['locationName'] ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? '') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '') ?? 0.0,
      radiusM:
          double.tryParse(
            json['radius_m']?.toString() ?? json['radius']?.toString() ?? '',
          ) ??
          100.0,
      isActive: json['is_active'] ?? json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'location_name': locationName,
      'latitude': latitude,
      'longitude': longitude,
      'radius_m': radiusM,
      'is_active': isActive,
    };
  }
}
