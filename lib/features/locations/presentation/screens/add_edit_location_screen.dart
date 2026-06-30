import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/location.dart';
import '../bloc/location_bloc.dart';
import '../bloc/location_event.dart';
import '../bloc/location_state.dart';
import '../widgets/location_form_field.dart';
import '../widgets/location_map_view.dart';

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
  late MapController _mapController;
  double _radiusM = 150.0;
  bool _isActive = true;

  Location? _existingLocation;
  bool _isEditMode = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Location) {
        _existingLocation = args;
        _isEditMode = true;
        _nameController = TextEditingController(text: args.locationName);
        _latController = TextEditingController(text: args.latitude.toString());
        _lngController = TextEditingController(text: args.longitude.toString());
        _radiusM = args.radiusM;
        _isActive = args.isActive;
      } else {
        _nameController = TextEditingController();
        _latController = TextEditingController();
        _lngController = TextEditingController();
        _isActive = true;
      }

      _latController.addListener(_onCoordsChanged);
      _lngController.addListener(_onCoordsChanged);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onCoordsChanged() {
    final lat = double.tryParse(_latController.text);
    final lng = double.tryParse(_lngController.text);
    if (lat != null &&
        lng != null &&
        lat >= -90 &&
        lat <= 90 &&
        lng >= -180 &&
        lng <= 180) {
      _mapController.move(LatLng(lat, lng), _mapController.camera.zoom);
      setState(() {});
    }
  }

  Future<void> _fetchLocationName(double lat, double lng) async {
    _nameController.text = 'Fetching address...';
    try {
      final dio = Dio();
      final response = await dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'format': 'json',
          'lat': lat,
          'lon': lng,
          'zoom': 18,
          'addressdetails': 1,
        },
        options: Options(headers: {'User-Agent': 'field_track_app/1.0.0'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        final address = response.data['address'] as Map<String, dynamic>?;
        if (address != null) {
          final String displayName =
              address['amenity'] ??
              address['building'] ??
              address['shop'] ??
              address['road'] ??
              address['suburb'] ??
              address['city'] ??
              address['town'] ??
              (response.data['display_name'] as String? ?? 'Tapped Location');

          setState(() {
            _nameController.text = displayName;
          });
        } else {
          setState(() {
            _nameController.text = 'Tapped Location';
          });
        }
      } else {
        setState(() {
          _nameController.text = 'Tapped Location';
        });
      }
    } catch (e) {
      setState(() {
        _nameController.text = 'Tapped Location';
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Location services are disabled. Please enable them.',
            ),
          ),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (!mounted) return;
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (!mounted) return;
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permissions are denied.')),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permissions are permanently denied.'),
          ),
        );
        return;
      }

      setState(() {
        _nameController.text = 'Fetching location...';
      });

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _latController.text = position.latitude.toString();
        _lngController.text = position.longitude.toString();
      });

      _fetchLocationName(position.latitude, position.longitude);
      _mapController.move(LatLng(position.latitude, position.longitude), 14.5);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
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
            isActive: _isActive,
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
      context.read<LocationBloc>().add(
        DeleteLocationEvent(_existingLocation!.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final double? lat = double.tryParse(_latController.text);
    final double? lng = double.tryParse(_lngController.text);
    final hasValidCoords =
        lat != null &&
        lng != null &&
        lat >= -90 &&
        lat <= 90 &&
        lng >= -180 &&
        lng <= 180;
    final mapCenter = hasValidCoords
        ? LatLng(lat, lng)
        : const LatLng(23.8103, 90.4125);

    return Scaffold(
      body: SafeArea(
        child: BlocListener<LocationBloc, LocationState>(
          listener: (context, state) {
            if (state is LocationActionSuccessState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.success,
                ),
              );
              Navigator.of(context).pop();
            } else if (state is LocationErrorState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.2 : 0.04,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.chevron_left,
                          color: isDark ? Colors.white : AppColors.lightText,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      _isEditMode ? 'Edit location' : 'New location',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkText
                            : AppColors.lightText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                LocationMapView(
                  mapController: _mapController,
                  mapCenter: mapCenter,
                  radiusM: _radiusM,
                  hasValidCoords: hasValidCoords,
                  onTap: (point) {
                    setState(() {
                      _latController.text = point.latitude.toString();
                      _lngController.text = point.longitude.toString();
                    });
                    _fetchLocationName(point.latitude, point.longitude);
                  },
                ),
                const SizedBox(height: 16),

                CustomPaint(
                  painter: DashedBorderPainter(
                    color: AppColors.theme,
                    borderRadius: 12,
                  ),
                  child: InkWell(
                    onTap: _getCurrentLocation,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      alignment: Alignment.center,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.gps_fixed,
                            color: AppColors.theme,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Use my current location',
                            style: TextStyle(
                              color: AppColors.theme,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                LocationFormField(
                  label: 'Location name',
                  hint: 'e.g. Downtown Office',
                  controller: _nameController,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Enter location name' : null,
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: LocationFormField(
                        label: 'Latitude',
                        hint: 'e.g. 25.2048',
                        controller: _latController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Required';
                          if (double.tryParse(val) == null) return 'Invalid';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: LocationFormField(
                        label: 'Longitude',
                        hint: 'e.g. 55.2708',
                        controller: _lngController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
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

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Geofence radius',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                    Text(
                      '${_radiusM.toInt()} m',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.theme,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 8,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 16,
                    ),
                  ),
                  child: Slider(
                    value: _radiusM.clamp(50.0, 500.0),
                    min: 50.0,
                    max: 500.0,
                    divisions: 9,
                    activeColor: AppColors.theme,
                    inactiveColor: isDark
                        ? const Color(0xFF1E293B)
                        : Colors.grey.shade200,
                    onChanged: (val) {
                      setState(() {
                        _radiusM = val;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Active',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppColors.darkText
                                : AppColors.lightText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Workers can check in here',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                    Switch.adaptive(
                      value: _isActive,
                      activeThumbColor: AppColors.theme,
                      activeTrackColor: AppColors.theme.withValues(alpha: 0.38),
                      onChanged: (val) {
                        setState(() {
                          _isActive = val;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 32),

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
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                _isEditMode
                                    ? 'Update location'
                                    : 'Save location',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.black : Colors.white,
                                ),
                              ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                if (_isEditMode)
                  SizedBox(
                    height: 54,
                    child: OutlinedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (dialogCtx) => AlertDialog(
                            title: const Text('Delete Location'),
                            content: const Text(
                              'Are you sure you want to delete this geofenced location?',
                            ),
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
                                child: const Text(
                                  'Delete',
                                  style: TextStyle(color: AppColors.error),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.error,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        foregroundColor: AppColors.error,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.delete, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Delete location',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dash;
  final double borderRadius;

  DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.gap = 4.0,
    this.dash = 6.0,
    this.borderRadius = 12.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashedPath = Path();

    double distance = 0.0;
    for (final PathMetric measurePath in path.computeMetrics()) {
      while (distance < measurePath.length) {
        dashedPath.addPath(
          measurePath.extractPath(distance, distance + dash),
          Offset.zero,
        );
        distance += dash + gap;
      }
    }
    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
