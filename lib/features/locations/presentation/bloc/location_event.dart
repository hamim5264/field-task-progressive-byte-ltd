abstract class LocationEvent {
  const LocationEvent();
}

class LoadLocationsEvent extends LocationEvent {}

class AddLocationSubmittedEvent extends LocationEvent {
  final String name;
  final double latitude;
  final double longitude;
  final double radiusM;

  const AddLocationSubmittedEvent({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusM,
  });
}

class UpdateLocationSubmittedEvent extends LocationEvent {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radiusM;
  final bool isActive;

  const UpdateLocationSubmittedEvent({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusM,
    required this.isActive,
  });
}

class DeleteLocationEvent extends LocationEvent {
  final String id;

  const DeleteLocationEvent(this.id);
}
