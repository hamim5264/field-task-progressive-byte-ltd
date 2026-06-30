import '../../domain/entities/location.dart';

abstract class LocationState {
  const LocationState();
}

class LocationInitialState extends LocationState {}

class LocationLoadingState extends LocationState {}

class LocationsLoadedState extends LocationState {
  final List<Location> locations;

  const LocationsLoadedState(this.locations);
}

class LocationActionSuccessState extends LocationState {
  final String message;

  const LocationActionSuccessState(this.message);
}

class LocationErrorState extends LocationState {
  final String message;

  const LocationErrorState(this.message);
}
