import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/add_location_use_case.dart';
import '../../domain/usecases/delete_location_use_case.dart';
import '../../domain/usecases/get_locations_use_case.dart';
import '../../domain/usecases/update_location_use_case.dart';
import 'location_event.dart';
import 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final GetLocationsUseCase getLocationsUseCase;
  final AddLocationUseCase addLocationUseCase;
  final UpdateLocationUseCase updateLocationUseCase;
  final DeleteLocationUseCase deleteLocationUseCase;

  LocationBloc({
    required this.getLocationsUseCase,
    required this.addLocationUseCase,
    required this.updateLocationUseCase,
    required this.deleteLocationUseCase,
  }) : super(LocationInitialState()) {
    on<LoadLocationsEvent>(_onLoadLocations);
    on<AddLocationSubmittedEvent>(_onAddLocationSubmitted);
    on<UpdateLocationSubmittedEvent>(_onUpdateLocationSubmitted);
    on<DeleteLocationEvent>(_onDeleteLocation);
  }

  Future<void> _onLoadLocations(
    LoadLocationsEvent event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationLoadingState());
    final result = await getLocationsUseCase();
    result.fold(
      (failure) => emit(LocationErrorState(failure.message)),
      (locations) => emit(LocationsLoadedState(locations)),
    );
  }

  Future<void> _onAddLocationSubmitted(
    AddLocationSubmittedEvent event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationLoadingState());
    final result = await addLocationUseCase(
      name: event.name,
      latitude: event.latitude,
      longitude: event.longitude,
      radiusM: event.radiusM,
    );
    result.fold(
      (failure) => emit(LocationErrorState(failure.message)),
      (_) => emit(
        const LocationActionSuccessState('Location added successfully!'),
      ),
    );
  }

  Future<void> _onUpdateLocationSubmitted(
    UpdateLocationSubmittedEvent event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationLoadingState());
    final result = await updateLocationUseCase(
      id: event.id,
      name: event.name,
      latitude: event.latitude,
      longitude: event.longitude,
      radiusM: event.radiusM,
      isActive: event.isActive,
    );
    result.fold(
      (failure) => emit(LocationErrorState(failure.message)),
      (_) => emit(
        const LocationActionSuccessState('Location updated successfully!'),
      ),
    );
  }

  Future<void> _onDeleteLocation(
    DeleteLocationEvent event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationLoadingState());
    final result = await deleteLocationUseCase(event.id);
    result.fold(
      (failure) => emit(LocationErrorState(failure.message)),
      (_) => emit(
        const LocationActionSuccessState('Location deleted successfully!'),
      ),
    );
  }
}
