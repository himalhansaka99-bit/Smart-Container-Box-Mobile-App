import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:permission_handler/permission_handler.dart';

class GpsScreen extends StatefulWidget {
  const GpsScreen({super.key});

  @override
  State<GpsScreen> createState() => _GpsScreenState();
}

class _GpsScreenState extends State<GpsScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  Position? _currentPosition;
  LatLng? _currentLatLng;
  LatLng? _destinationLatLng;
  String _destinationName = '';

  bool _locationPermissionGranted = false;
  bool _isLoadingLocation = true;
  bool _isSearching = false;

  StreamSubscription<Position>? _positionStream;
  double _speedKmh = 0.0;
  double _distanceKm = 0.0;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    final status = await Permission.location.request();
    if (!status.isGranted) {
      setState(() {
        _locationPermissionGranted = false;
        _isLoadingLocation = false;
      });
      return;
    }
    setState(() => _locationPermissionGranted = true);

    // Get initial position
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _updatePosition(pos);
    } catch (_) {}

    // Start live stream
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen(_updatePosition);
  }

  void _updatePosition(Position pos) {
    if (!mounted) return;
    setState(() {
      _currentPosition = pos;
      _currentLatLng = LatLng(pos.latitude, pos.longitude);
      _isLoadingLocation = false;
      // Speed: m/s -> km/h
      _speedKmh = (pos.speed < 0 ? 0 : pos.speed) * 3.6;
      if (_destinationLatLng != null) {
        _distanceKm = _haversineKm(_currentLatLng!, _destinationLatLng!);
      }
    });

    // Auto-center only when destination not set
    if (_destinationLatLng == null && _currentLatLng != null) {
      try {
        _mapController.move(_currentLatLng!, _mapController.camera.zoom);
      } catch (_) {}
    }
  }

  double _haversineKm(LatLng a, LatLng b) {
    const R = 6371.0;
    final dLat = _deg2rad(b.latitude - a.latitude);
    final dLon = _deg2rad(b.longitude - a.longitude);
    final x = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(a.latitude)) *
            cos(_deg2rad(b.latitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(x), sqrt(1 - x));
    return R * c;
  }

  double _deg2rad(double deg) => deg * pi / 180;

  Future<void> _searchPlace(String query) async {
    if (query.trim().isEmpty) return;
    setState(() => _isSearching = true);
    FocusScope.of(context).unfocus();

    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=1',
      );
      final res = await http.get(uri, headers: {
        'User-Agent': 'SmartContainerApp/1.0',
      }).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List;
        if (data.isNotEmpty) {
          final lat = double.parse(data[0]['lat']);
          final lon = double.parse(data[0]['lon']);
          final name = data[0]['display_name'] as String;
          setState(() {
            _destinationLatLng = LatLng(lat, lon);
            _destinationName = name.split(',').take(2).join(', ');
            if (_currentLatLng != null) {
              _distanceKm = _haversineKm(_currentLatLng!, _destinationLatLng!);
            }
          });
          // Fly to show both markers
          _mapController.move(_destinationLatLng!, 13);
        } else {
          _showSnack('Location not found');
        }
      }
    } catch (_) {
      _showSnack('Search failed. Check internet connection.');
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFF1A1A2E),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _centerOnMe() {
    if (_currentLatLng != null) {
      _mapController.move(_currentLatLng!, 16);
    }
  }

  void _clearDestination() {
    setState(() {
      _destinationLatLng = null;
      _destinationName = '';
      _distanceKm = 0;
      _searchController.clear();
    });
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00D4FF).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.map_rounded,
                        color: Color(0xFF00D4FF), size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Live GPS Map',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  // Center on me
                  GestureDetector(
                    onTap: _centerOnMe,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: const Icon(Icons.my_location_rounded,
                          color: Colors.white70, size: 18),
                    ),
                  ),
                ],
              ),
            ),

            // Stats row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  _StatChip(
                    icon: Icons.speed_rounded,
                    label: 'Speed',
                    value: '${_speedKmh.toStringAsFixed(1)} km/h',
                    color: const Color(0xFF6C63FF),
                  ),
                  const SizedBox(width: 10),
                  _StatChip(
                    icon: Icons.straighten_rounded,
                    label: 'Distance',
                    value: _destinationLatLng != null
                        ? (_distanceKm >= 1
                            ? '${_distanceKm.toStringAsFixed(2)} km'
                            : '${(_distanceKm * 1000).toStringAsFixed(0)} m')
                        : '--',
                    color: const Color(0xFF00D4FF),
                  ),
                  const SizedBox(width: 10),
                  _StatChip(
                    icon: Icons.location_on_rounded,
                    label: 'Lat/Lon',
                    value: _currentLatLng != null
                        ? '${_currentLatLng!.latitude.toStringAsFixed(4)}, ${_currentLatLng!.longitude.toStringAsFixed(4)}'
                        : '--',
                    color: const Color(0xFF00D4FF),
                  ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A2E),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search destination...',
                          hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.3),
                              fontSize: 14),
                          prefixIcon: Icon(Icons.search_rounded,
                              color: Colors.white.withOpacity(0.4), size: 20),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? GestureDetector(
                                  onTap: _clearDestination,
                                  child: Icon(Icons.close_rounded,
                                      color: Colors.white.withOpacity(0.4),
                                      size: 18),
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                        onSubmitted: _searchPlace,
                        textInputAction: TextInputAction.search,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _searchPlace(_searchController.text),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: _isSearching
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.search_rounded,
                              color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // Destination chip
            if (_destinationName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xFF6C63FF).withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.place_rounded,
                          color: Color(0xFF6C63FF), size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _destinationName,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: _clearDestination,
                        child: const Icon(Icons.close_rounded,
                            color: Colors.white38, size: 16),
                      ),
                    ],
                  ),
                ),
              ),

            // Map
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20)),
                child: _buildMap(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    if (!_locationPermissionGranted) {
      return _PermissionDenied(onRetry: _initLocation);
    }
    if (_isLoadingLocation) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF00D4FF), strokeWidth: 2),
            SizedBox(height: 16),
            Text('Getting location...',
                style: TextStyle(color: Colors.white54)),
          ],
        ),
      );
    }

    final center = _currentLatLng ?? const LatLng(6.9271, 79.8612);

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 15,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.smartcontainer.smart_container_app',
        ),
        // Polyline to destination
        if (_currentLatLng != null && _destinationLatLng != null)
          PolylineLayer(
            polylines: [
              Polyline(
                points: [_currentLatLng!, _destinationLatLng!],
                color: const Color(0xFF6C63FF),
                strokeWidth: 3,
                pattern: StrokePattern.dashed(
                  segments: [12, 6],
                ),
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            // Current location marker
            if (_currentLatLng != null)
              Marker(
                point: _currentLatLng!,
                width: 48,
                height: 48,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6C63FF).withOpacity(0.5),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.navigation_rounded,
                      color: Colors.white, size: 22),
                ),
              ),
            // Destination marker
            if (_destinationLatLng != null)
              Marker(
                point: _destinationLatLng!,
                width: 48,
                height: 48,
                child: const Icon(Icons.location_pin,
                    color: Color(0xFFFF4757), size: 48),
              ),
          ],
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 14),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.45),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionDenied extends StatelessWidget {
  final VoidCallback onRetry;
  const _PermissionDenied({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_off_rounded,
              color: Colors.white30, size: 56),
          const SizedBox(height: 16),
          const Text('Location Permission Required',
              style:
                  TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Please allow location access',
              style: TextStyle(color: Colors.white38, fontSize: 13)),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('Grant Permission',
                  style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
