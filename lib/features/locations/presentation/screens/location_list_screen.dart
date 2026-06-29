import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/location_bloc.dart';
import '../bloc/location_event.dart';
import '../bloc/location_state.dart';
import '../widgets/location_card.dart';

class LocationListScreen extends StatefulWidget {
  const LocationListScreen({super.key});

  @override
  State<LocationListScreen> createState() => _LocationListScreenState();
}

class _LocationListScreenState extends State<LocationListScreen> {
  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  void _loadLocations() {
    context.read<LocationBloc>().add(LoadLocationsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Locations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLocations,
          ),
        ],
      ),
      body: BlocConsumer<LocationBloc, LocationState>(
        listener: (context, state) {
          if (state is LocationActionSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
              ),
            );
            _loadLocations();
          } else if (state is LocationErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is LocationLoadingState) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.theme),
            );
          }

          if (state is LocationsLoadedState) {
            final list = state.locations;

            if (list.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.pin_drop_outlined,
                      size: 64,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No saved locations found',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add geofence locations to receive entry alerts.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                _loadLocations();
              },
              color: AppColors.theme,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final loc = list[index];
                  return LocationCard(
                    location: loc,
                    onToggleActive: (val) {
                      context.read<LocationBloc>().add(
                            UpdateLocationSubmittedEvent(
                              id: loc.id,
                              name: loc.locationName,
                              latitude: loc.latitude,
                              longitude: loc.longitude,
                              radiusM: loc.radiusM,
                              isActive: val,
                            ),
                          );
                    },
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        '/add-edit-location',
                        arguments: loc,
                      );
                    },
                  );
                },
              ),
            );
          }

          return const Center(child: Text('Press refresh to load locations.'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.theme,
        onPressed: () {
          Navigator.of(context).pushNamed('/add-edit-location');
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
