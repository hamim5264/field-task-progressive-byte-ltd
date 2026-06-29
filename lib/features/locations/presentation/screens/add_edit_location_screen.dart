import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/location.dart';
import '../bloc/location_bloc.dart';
import '../bloc/location_event.dart';
import '../bloc/location_state.dart';
import '../widgets/geofence_visualizer.dart';

class AddEditLocationScreen extends StatefulWidget {
  const AddEditLocationScreen({super.key});

  @override
  State<AddEditLocationScreen> createState() => _AddEditLocationScreenState();
}

class _AddEditLocationScreenState extends State<AddEditLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _latController;
  late TextEditingController _lngController;
  double _radiusM = 150.0;
  
  Location? _existingLocation;
  bool _isEditMode = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Location) {
      _existingLocation = args;
      _isEditMode = true;
      _nameController = TextEditingController(text: args.locationName);
      _latController = TextEditingController(text: args.latitude.toString());
      _lngController = TextEditingController(text: args.longitude.toString());
      _radiusM = args.radiusM;
    } else {
      _nameController = TextEditingController();
      _latController = TextEditingController();
      _lngController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();
      final lat = double.parse(_latController.text.trim());
      final lng = double.parse(_lngController.text.trim());

      if (_isEditMode && _existingLocation != null) {
        context.read<LocationBloc>().add(
              UpdateLocationSubmittedEvent(
                id: _existingLocation!.id,
                name: name,
                latitude: lat,
                longitude: lng,
                radiusM: _radiusM,
                isActive: _existingLocation!.isActive,
              ),
            );
      } else {
        context.read<LocationBloc>().add(
              AddLocationSubmittedEvent(
                name: name,
                latitude: lat,
                longitude: lng,
                radiusM: _radiusM,
              ),
            );
      }
    }
  }

  void _delete() {
    if (_existingLocation != null) {
      context.read<LocationBloc>().add(DeleteLocationEvent(_existingLocation!.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Location' : 'Add Location'),
        actions: _isEditMode
            ? [
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.error),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (dialogCtx) => AlertDialog(
                        title: const Text('Delete Location'),
                        content: const Text('Are you sure you want to delete this geofenced location?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogCtx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogCtx);
                              _delete();
                            },
                            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
                          ),
                        ],
                      ),
                    );
                  },
                )
              ]
            : null,
      ),
      body: BlocListener<LocationBloc, LocationState>(
        listener: (context, state) {
          if (state is LocationActionSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.success),
            );
            Navigator.of(context).pop();
          } else if (state is LocationErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
            );
          }
        },
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Mock Geofence Visualizer
              GeofenceVisualizer(radiusM: _radiusM),
              const SizedBox(height: 24),
              
              // Name Field
              TextFormField(
                controller: _nameController,
                style: TextStyle(color: isDark ? AppColors.darkText : AppColors.lightText),
                decoration: _inputDecoration('Location Name', 'e.g. Downtown Office', Icons.label_outline, isDark),
                validator: (val) => val == null || val.isEmpty ? 'Enter location name' : null,
              ),
              const SizedBox(height: 18),
              
              // Coordinates Row
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(color: isDark ? AppColors.darkText : AppColors.lightText),
                      decoration: _inputDecoration('Latitude', 'e.g. 25.2048', Icons.map_outlined, isDark),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (double.tryParse(val) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _lngController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(color: isDark ? AppColors.darkText : AppColors.lightText),
                      decoration: _inputDecoration('Longitude', 'e.g. 55.2708', Icons.map_outlined, isDark),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (double.tryParse(val) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Radius Slider
              Text(
                'Radius Slider (50m - 500m)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              Slider(
                value: _radiusM,
                min: 50.0,
                max: 500.0,
                divisions: 9,
                activeColor: AppColors.theme,
                label: '${_radiusM.toInt()}m',
                onChanged: (val) {
                  setState(() {
                    _radiusM = val;
                  });
                },
              ),
              const SizedBox(height: 40),
              
              // Action Button
              BlocBuilder<LocationBloc, LocationState>(
                builder: (context, state) {
                  final loading = state is LocationLoadingState;
                  return SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: loading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.theme,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _isEditMode ? 'Update Location' : 'Save Location',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, String hint, IconData icon, bool isDark) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.theme),
      filled: true,
      fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: isDark ? Colors.transparent : Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.theme, width: 1.5),
      ),
    );
  }
}
