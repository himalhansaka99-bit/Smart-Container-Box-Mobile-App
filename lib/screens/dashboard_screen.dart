import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../widgets/sensor_card.dart';
import '../services/theme_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {

  // Firebase Realtime Database REST API URL
  static const String _dbUrl =
      'https://smart-container-box-d01f4-default-rtdb.firebaseio.com/SmartContainer.json';

  // Sensor values
  double? _bmpTemp;
  double? _dhtTemp;
  double? _gasValue;
  double? _humidity;
  double? _pressure;
  double? _weight;
  double? _gpsLat;
  double? _gpsLon;
  double? _gpsAlt;

  bool _isConnected = false;
  String _lastUpdated = '--';
  Timer? _timer;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Fetch immediately then every 3 seconds
    _fetchData();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _fetchData());
  }

  Future<void> _fetchData() async {
    try {
      final response = await http
          .get(Uri.parse(_dbUrl))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data is Map) {
          final now = TimeOfDay.now();
          setState(() {
            _isConnected = true;
            _lastUpdated =
                '${now.hour}:${now.minute.toString().padLeft(2, '0')}:${DateTime.now().second.toString().padLeft(2, '0')}';

            _bmpTemp = _toDouble(data['BMP_Temperature']);
            _dhtTemp = _toDouble(data['DHT_Temperature']);
            _gasValue = _toDouble(data['GasValue']);
            _humidity = _toDouble(data['Humidity']);
            _pressure = _toDouble(data['Pressure']);
            _weight = _toDouble(data['Weight']);

            // GPS nested values
            if (data['GPS'] is Map) {
              final gps = data['GPS'] as Map;
              _gpsLat = _toDouble(
                  gps['Latitude'] ?? gps['lat'] ?? gps['latitude']);
              _gpsLon = _toDouble(
                  gps['Longitude'] ?? gps['lon'] ?? gps['longitude']);
              _gpsAlt = _toDouble(
                  gps['Altitude'] ?? gps['alt'] ?? gps['altitude']);
            }
          });
        }
      }
    } catch (_) {
      setState(() => _isConnected = false);
    }
  }

  double? _toDouble(dynamic val) {
    if (val == null) return null;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    if (val is String) return double.tryParse(val);
    return null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final cardSurface = isDark ? null : Colors.white;
    final labelColor = isDark ? Colors.white.withOpacity(0.4) : Colors.black.withOpacity(0.4);
    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 130,
            floating: false,
            pinned: true,
            backgroundColor: bg,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Smart Container',
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF0A0A1A),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (_, __) => Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: _isConnected
                                ? Colors.greenAccent
                                    .withOpacity(_pulseAnim.value)
                                : Colors.redAccent,
                            shape: BoxShape.circle,
                            boxShadow: _isConnected
                                ? [
                                    BoxShadow(
                                      color: Colors.greenAccent
                                          .withOpacity(0.5 * _pulseAnim.value),
                                      blurRadius: 6,
                                    )
                                  ]
                                : [],
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _isConnected
                            ? 'Live  •  Updated $_lastUpdated'
                            : 'Connecting...',
                        style: TextStyle(
                          color: _isConnected
                              ? Colors.greenAccent
                              : Colors.redAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              // Theme toggle button
              ValueListenableBuilder<ThemeMode>(
                valueListenable: ThemeService.notifier,
                builder: (_, mode, __) => GestureDetector(
                  onTap: ThemeService.toggle,
                  child: Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.06)
                          : Colors.black.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: isDark ? Colors.white12 : Colors.black12),
                    ),
                    child: Icon(
                      mode == ThemeMode.dark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: mode == ThemeMode.dark
                          ? Colors.amber
                          : const Color(0xFF6C63FF),
                      size: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 16, top: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1A1A2E)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: isDark ? Colors.white12 : Colors.black12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.sensors_rounded,
                          color: Color(0xFF6C63FF), size: 14),
                      const SizedBox(width: 5),
                      Text(
                        'IoT Monitor',
                        style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black54,
                            fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Content
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Temperature
                _sectionLabel('🌡️  TEMPERATURE'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SensorCard(
                        title: 'BMP TEMP',
                        value: _bmpTemp?.toStringAsFixed(2) ?? '--',
                        unit: '°C',
                        icon: Icons.thermostat_rounded,
                        color: const Color(0xFFFF6B6B),
                        bgColor: cardSurface ?? const Color(0xFF1A1020),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SensorCard(
                        title: 'DHT TEMP',
                        value: _dhtTemp?.toStringAsFixed(2) ?? '--',
                        unit: '°C',
                        icon: Icons.device_thermostat_rounded,
                        color: const Color(0xFFFF9F43),
                        bgColor: cardSurface ?? const Color(0xFF1A1408),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Environment
                _sectionLabel('💧  ENVIRONMENT'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SensorCard(
                        title: 'HUMIDITY',
                        value: _humidity?.toStringAsFixed(1) ?? '--',
                        unit: '%',
                        icon: Icons.water_drop_rounded,
                        color: const Color(0xFF54A0FF),
                        bgColor: cardSurface ?? const Color(0xFF0D1420),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SensorCard(
                        title: 'PRESSURE',
                        value: _pressure?.toStringAsFixed(1) ?? '--',
                        unit: 'hPa',
                        icon: Icons.compress_rounded,
                        color: const Color(0xFF5F27CD),
                        bgColor: cardSurface ?? const Color(0xFF110D1A),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Gas
                _sectionLabel('⚗️  AIR QUALITY'),
                const SizedBox(height: 10),
                SensorCard(
                  title: 'GAS VALUE  (MQ Sensor)',
                  value: _gasValue?.toStringAsFixed(0) ?? '--',
                  unit: 'ppm',
                  icon: Icons.air_rounded,
                  color: const Color(0xFF00D2D3),
                  bgColor: cardSurface ?? const Color(0xFF0A1A1A),
                ),

                const SizedBox(height: 16),

                // Weight
                _sectionLabel('⚖️  WEIGHT'),
                const SizedBox(height: 10),
                SensorCard(
                  title: 'LOAD CELL WEIGHT',
                  value: _weight != null ? _weight!.abs().toStringAsFixed(4) : '--',
                  unit: 'kg',
                  icon: Icons.scale_rounded,
                  color: const Color(0xFFFF9F43),
                  bgColor: cardSurface ?? const Color(0xFF1A1408),
                ),

                const SizedBox(height: 16),

                // GPS
                _sectionLabel('📍  GPS LOCATION'),
                const SizedBox(height: 10),
                GpsCard(
                  latitude: _gpsLat,
                  longitude: _gpsLon,
                  altitude: _gpsAlt,
                ),

                const SizedBox(height: 20),

                // Footer
                Center(
                  child: Text(
                    'Auto-refresh every 3s  •  Firebase REST API',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.25),
                      fontSize: 10,
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Text(
        label,
        style: TextStyle(
          color: isDark
              ? Colors.white.withOpacity(0.4)
              : Colors.black.withOpacity(0.45),
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      );
    });
  }
}
