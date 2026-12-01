import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/color_engine/shader_filter.dart';
import '../../core/models/user_profile.dart';
import '../../core/services/app_state.dart';

class _BdLocation {
  final String nameEn;
  final String nameBn;
  final String division;
  final double lat;
  final double lng;

  const _BdLocation(this.nameEn, this.nameBn, this.division, this.lat, this.lng);

  String get displayName => '$nameEn ($nameBn) • $division';
}

class MapHelperScreen extends StatefulWidget {
  const MapHelperScreen({super.key});

  @override
  State<MapHelperScreen> createState() => _MapHelperScreenState();
}

class _MapHelperScreenState extends State<MapHelperScreen> {
  static const _fontFamily = 'Times New Roman';
  static const _fontFallback = ['Times', 'Georgia', 'serif'];

  // All 8 Divisions & Major Districts of Bangladesh (Real GPS Coordinates)
  static const List<_BdLocation> _locations = [
    _BdLocation('Dhaka', 'ঢাকা', 'Dhaka', 23.8103, 90.4125),
    _BdLocation('Gazipur', 'গাজীপুর', 'Dhaka', 23.9999, 90.4203),
    _BdLocation('Narayanganj', 'নারায়ণগঞ্জ', 'Dhaka', 23.6238, 90.5000),
    _BdLocation('Tangail', 'টাঙ্গাইল', 'Dhaka', 24.2513, 89.9167),
    _BdLocation('Faridpur', 'ফরিদপুর', 'Dhaka', 23.6070, 89.8429),
    _BdLocation('Chattogram', 'চট্টগ্রাম', 'Chattogram', 22.3569, 91.7832),
    _BdLocation("Cox's Bazar", 'কক্সবাজার', 'Chattogram', 21.4272, 92.0058),
    _BdLocation('Cumilla', 'কুমিল্লা', 'Chattogram', 23.4607, 91.1809),
    _BdLocation('Noakhali', 'নোয়াখালী', 'Chattogram', 22.8696, 91.0994),
    _BdLocation('Rangamati', 'রাঙ্গামাটি', 'Chattogram', 22.7324, 92.2985),
    _BdLocation('Sylhet', 'সিলেট', 'Sylhet', 24.8949, 91.8687),
    _BdLocation('Moulvibazar', 'মৌলভীবাজার', 'Sylhet', 24.4829, 91.7774),
    _BdLocation('Rajshahi', 'রাজশাহী', 'Rajshahi', 24.3745, 88.6042),
    _BdLocation('Bogura', 'বগুড়া', 'Rajshahi', 24.8465, 89.3773),
    _BdLocation('Pabna', 'পাবনা', 'Rajshahi', 24.0064, 89.2372),
    _BdLocation('Khulna', 'খুলনা', 'Khulna', 22.8456, 89.5403),
    _BdLocation('Jashore', 'যশোর', 'Khulna', 23.1634, 89.2182),
    _BdLocation('Kushtia', 'কুষ্টিয়া', 'Khulna', 23.9013, 89.1205),
    _BdLocation('Barishal', 'বরিশাল', 'Barishal', 22.7010, 90.3535),
    _BdLocation('Patuakhali', 'পটুয়াখালী', 'Barishal', 22.3596, 90.3298),
    _BdLocation('Rangpur', 'রংপুর', 'Rangpur', 25.7439, 89.2752),
    _BdLocation('Dinajpur', 'দিনাজপুর', 'Rangpur', 25.6217, 88.6354),
    _BdLocation('Mymensingh', 'ময়মনসিংহ', 'Mymensingh', 24.7471, 90.4203),
    _BdLocation('Jamalpur', 'জামালপুর', 'Mymensingh', 24.9375, 89.9378),
  ];

  _BdLocation _start = _locations[0]; // Dhaka
  _BdLocation _destination = _locations[5]; // Chattogram
  FilterPreviewMode _mode = FilterPreviewMode.corrected;

  TextStyle _tnr({double? size, FontWeight? weight, Color? color, double? height}) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  /// Haversine road distance estimate (km)
  double _roadDistanceKm(_BdLocation a, _BdLocation b) {
    if (a.nameEn == b.nameEn) return 0.0;
    const r = 6371.0;
    final dLat = (b.lat - a.lat) * math.pi / 180.0;
    final dLng = (b.lng - a.lng) * math.pi / 180.0;
    final lat1 = a.lat * math.pi / 180.0;
    final lat2 = b.lat * math.pi / 180.0;
    final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) * math.cos(lat2) * math.sin(dLng / 2) * math.sin(dLng / 2);
    final straightKm = 2 * r * math.atan2(math.sqrt(h), math.sqrt(1 - h));
    return straightKm * 1.24;
  }

  String _formatDuration(double hours) {
    final totalMins = (hours * 60).round();
    final h = totalMins ~/ 60;
    final m = totalMins % 60;
    if (h == 0) return '$m মিনিট';
    return '$h ঘণ্টা $m মিনিট';
  }

  void _swapLocations() {
    setState(() {
      final temp = _start;
      _start = _destination;
      _destination = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profile = appState.visionProfile;
    final prefs = profile.customPreferences;

    final distKm = _roadDistanceKm(_start, _destination);
    final carTime = _formatDuration(distKm / 55.0);
    final trainTime = _formatDuration(distKm / 48.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 2,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.map_rounded, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Bangladesh Smart Map & Transit',
                overflow: TextOverflow.ellipsis,
                style: _tnr(size: 20.5, weight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: ElevatedButton.icon(
              onPressed: () {
                appState.speak(
                  '${_start.nameBn} থেকে ${_destination.nameBn}, দূরত্ব ${distKm.round()} কিলোমিটার, আনুমানিক সময় $carTime।',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.volume_up_rounded, size: 18),
              label: Text('Voice', style: _tnr(size: 14, weight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF0F766E), Color(0xFF4C1D95)],
            stops: [0.0, 0.35, 0.72, 1.0],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 30, offset: const Offset(0, 14)),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Signature 6-color spectrum bar
                      Container(
                        height: 6,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFF2563EB),
                              Color(0xFF06B6D4),
                              Color(0xFF10B981),
                              Color(0xFFF59E0B),
                              Color(0xFFEC4899),
                              Color(0xFF7C3AED),
                            ],
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Start & Destination Selector Card
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      children: [
                                        DropdownButtonFormField<_BdLocation>(
                                          value: _start,
                                          isExpanded: true,
                                          style: _tnr(size: 15.5, weight: FontWeight.w600, color: const Color(0xFF0F172A)),
                                          decoration: InputDecoration(
                                            labelText: 'শুরুর স্থান (Start Location)',
                                            labelStyle: _tnr(size: 14, weight: FontWeight.bold, color: const Color(0xFF1D4ED8)),
                                            prefixIcon: const Icon(Icons.my_location_rounded, color: Color(0xFF1D4ED8)),
                                            filled: true,
                                            fillColor: Colors.white,
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          items: _locations
                                              .map((loc) => DropdownMenuItem(
                                                    value: loc,
                                                    child: Text(loc.displayName, overflow: TextOverflow.ellipsis, style: _tnr(size: 15)),
                                                  ))
                                              .toList(),
                                          onChanged: (v) {
                                            if (v != null) setState(() => _start = v);
                                          },
                                        ),
                                        const SizedBox(height: 12),
                                        DropdownButtonFormField<_BdLocation>(
                                          value: _destination,
                                          isExpanded: true,
                                          style: _tnr(size: 15.5, weight: FontWeight.w600, color: const Color(0xFF0F172A)),
                                          decoration: InputDecoration(
                                            labelText: 'গন্তব্য (Destination)',
                                            labelStyle: _tnr(size: 14, weight: FontWeight.bold, color: const Color(0xFFDC2626)),
                                            prefixIcon: const Icon(Icons.flag_rounded, color: Color(0xFFDC2626)),
                                            filled: true,
                                            fillColor: Colors.white,
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          items: _locations
                                              .map((loc) => DropdownMenuItem(
                                                    value: loc,
                                                    child: Text(loc.displayName, overflow: TextOverflow.ellipsis, style: _tnr(size: 15)),
                                                  ))
                                              .toList(),
                                          onChanged: (v) {
                                            if (v != null) setState(() => _destination = v);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(colors: [Color(0xFF1D4ED8), Color(0xFF7C3AED)]),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: IconButton(
                                      tooltip: 'Swap Start & Destination',
                                      onPressed: _swapLocations,
                                      icon: const Icon(Icons.swap_vert_rounded, color: Colors.white, size: 26),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // 2. Live Color-Blind Map Filter Switcher
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _modeTab(
                                      label: 'Original Map',
                                      icon: Icons.image_outlined,
                                      selected: _mode == FilterPreviewMode.original,
                                      colors: const [Color(0xFF334155), Color(0xFF475569)],
                                      onTap: () => setState(() => _mode = FilterPreviewMode.original),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: _modeTab(
                                      label: 'CVD Corrected',
                                      icon: Icons.auto_fix_high_rounded,
                                      selected: _mode == FilterPreviewMode.corrected,
                                      colors: const [Color(0xFF1D4ED8), Color(0xFF0F766E)],
                                      onTap: () => setState(() => _mode = FilterPreviewMode.corrected),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: _modeTab(
                                      label: 'CVD Simulated',
                                      icon: Icons.remove_red_eye_outlined,
                                      selected: _mode == FilterPreviewMode.simulatedCvd,
                                      colors: const [Color(0xFF6D28D9), Color(0xFFDB2777)],
                                      onTap: () => setState(() => _mode = FilterPreviewMode.simulatedCvd),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 14),

                            // 3. Interactive Zoomable Bangladesh Map wrapped in PersonalizedColorFilter
                            Container(
                              height: 390,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFCBD5E1), width: 1.6),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 14, offset: const Offset(0, 6)),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(19),
                                child: Stack(
                                  children: [
                                    PersonalizedColorFilter(
                                      profile: profile,
                                      mode: _mode,
                                      child: InteractiveViewer(
                                        minScale: 1.0,
                                        maxScale: 3.5,
                                        child: CustomPaint(
                                          size: const Size(double.infinity, 390),
                                          painter: _BangladeshMapPainter(
                                            locations: _locations,
                                            start: _start,
                                            destination: _destination,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 12,
                                      left: 12,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.92),
                                          borderRadius: BorderRadius.circular(10),
                                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                                        ),
                                        child: Text(
                                          'Bangladesh Map • ${profile.cvdType.label} Filter',
                                          style: _tnr(size: 13, weight: FontWeight.bold, color: const Color(0xFF0F172A)),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 10,
                                      right: 12,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0F172A).withValues(alpha: 0.78),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Pinch / Scroll to Zoom',
                                          style: _tnr(size: 12, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // 4. Live Personalized Color Intensity Slider right on Map Screen
                            Container(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F3FF),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFDDD6FE)),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.tune_rounded, size: 19, color: Color(0xFF6D28D9)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Live Map Color Correction Intensity (${(prefs.intensitySlider * 100).round()}%)',
                                          style: _tnr(size: 14.5, weight: FontWeight.bold, color: const Color(0xFF1E293B)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: const Color(0xFF6D28D9),
                                      thumbColor: const Color(0xFF6D28D9),
                                    ),
                                    child: Slider(
                                      value: prefs.intensitySlider.clamp(0.0, 1.0),
                                      min: 0.0,
                                      max: 1.0,
                                      onChanged: (v) => appState.updateCustomPreferences(
                                        prefs.copyWith(intensitySlider: v),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // 5. Route Summary Metrics Card
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [Color(0xFFEFF6FF), Color(0xFFECFDF5)]),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFFBFDBFE)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'রুট ও দূরত্বের তথ্য (${_start.nameBn} → ${_destination.nameBn})',
                                    style: _tnr(size: 17.5, weight: FontWeight.bold, color: const Color(0xFF0F172A)),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 10,
                                    children: [
                                      _metricPill(
                                        Icons.route_rounded,
                                        'Distance: ${distKm.toStringAsFixed(1)} km',
                                        const Color(0xFF2563EB),
                                      ),
                                      _metricPill(
                                        Icons.directions_car_rounded,
                                        'Car/Bus: $carTime',
                                        const Color(0xFF059669),
                                      ),
                                      _metricPill(
                                        Icons.train_rounded,
                                        'Train: $trainTime',
                                        const Color(0xFF7C3AED),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'GPS Coordinates: Start (${_start.lat.toStringAsFixed(3)}, ${_start.lng.toStringAsFixed(3)})  →  Dest (${_destination.lat.toStringAsFixed(3)}, ${_destination.lng.toStringAsFixed(3)})',
                                    style: _tnr(size: 13, color: const Color(0xFF475569)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeTab({
    required String label,
    required IconData icon,
    required bool selected,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: selected ? LinearGradient(colors: colors) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: selected ? Colors.white : const Color(0xFF475569)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: _tnr(
                  size: 14,
                  weight: FontWeight.bold,
                  color: selected ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricPill(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 7),
          Text(text, style: _tnr(size: 14, weight: FontWeight.bold, color: const Color(0xFF0F172A))),
        ],
      ),
    );
  }
}

/// Google-Maps-Style Whole Bangladesh Vector Map Painter (supports live CVD Color Filter)
class _BangladeshMapPainter extends CustomPainter {
  final List<_BdLocation> locations;
  final _BdLocation start;
  final _BdLocation destination;

  _BangladeshMapPainter({
    required this.locations,
    required this.start,
    required this.destination,
  });

  static const double minLat = 20.65;
  static const double maxLat = 26.68;
  static const double minLng = 88.00;
  static const double maxLng = 92.75;

  Offset _project(double lat, double lng, Size size) {
    final padX = size.width * 0.14;
    final padY = size.height * 0.08;
    final usableW = size.width - padX * 2;
    final usableH = size.height - padY * 2;

    final nx = (lng - minLng) / (maxLng - minLng);
    final ny = 1.0 - (lat - minLat) / (maxLat - minLat);
    return Offset(padX + nx * usableW, padY + ny * usableH);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFAADAFF),
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    for (int i = 1; i < 6; i++) {
      canvas.drawLine(Offset(0, size.height * i / 6), Offset(size.width, size.height * i / 6), gridPaint);
      canvas.drawLine(Offset(size.width * i / 6, 0), Offset(size.width * i / 6, size.height), gridPaint);
    }

    const borderCoords = [
      [26.63, 88.40], [26.20, 89.80], [25.20, 89.90], [25.15, 92.45],
      [24.20, 92.20], [23.70, 91.20], [22.90, 91.50], [22.80, 92.40],
      [21.10, 92.30], [20.75, 92.25], [21.60, 91.85], [22.35, 91.75],
      [22.75, 90.80], [21.90, 90.20], [21.70, 89.10], [22.60, 88.90],
      [24.10, 88.60], [24.65, 88.05], [25.60, 88.70], [26.15, 88.20],
    ];

    final landPath = Path();
    for (int i = 0; i < borderCoords.length; i++) {
      final p = _project(borderCoords[i][0], borderCoords[i][1], size);
      if (i == 0) {
        landPath.moveTo(p.dx, p.dy);
      } else {
        landPath.lineTo(p.dx, p.dy);
      }
    }
    landPath.close();

    canvas.drawPath(landPath, Paint()..color = const Color(0xFFECF3E8));
    canvas.drawPath(
      landPath,
      Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final riverPaint = Paint()
      ..color = const Color(0xFF7CC4FA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final jamuna = Path()
      ..moveTo(_project(25.9, 89.7, size).dx, _project(25.9, 89.7, size).dy)
      ..lineTo(_project(24.8, 89.75, size).dx, _project(24.8, 89.75, size).dy)
      ..lineTo(_project(23.8, 89.8, size).dx, _project(23.8, 89.8, size).dy)
      ..lineTo(_project(22.7, 90.6, size).dx, _project(22.7, 90.6, size).dy);
    canvas.drawPath(jamuna, riverPaint);

    final padma = Path()
      ..moveTo(_project(24.35, 88.5, size).dx, _project(24.35, 88.5, size).dy)
      ..lineTo(_project(23.8, 89.8, size).dx, _project(23.8, 89.8, size).dy)
      ..lineTo(_project(23.2, 90.65, size).dx, _project(23.2, 90.65, size).dy);
    canvas.drawPath(padma, riverPaint);

    final highwayPaint = Paint()
      ..color = const Color(0xFFFDE68A)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    final dhakaPos = _project(23.8103, 90.4125, size);
    for (final loc in locations) {
      if (loc.nameEn == 'Dhaka') continue;
      final p = _project(loc.lat, loc.lng, size);
      canvas.drawLine(dhakaPos, p, highwayPaint);
    }

    final startPos = _project(start.lat, start.lng, size);
    final destPos = _project(destination.lat, destination.lng, size);

    final casingPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(startPos, destPos, casingPaint);

    final routePaint = Paint()
      ..color = const Color(0xFF1D4ED8)
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    final totalDist = (destPos - startPos).distance;
    const dashLen = 10.0;
    const gapLen = 6.0;
    if (totalDist > 0) {
      final dir = (destPos - startPos) / totalDist;
      double d = 0;
      while (d < totalDist) {
        final p1 = startPos + dir * d;
        final p2 = startPos + dir * math.min(d + dashLen, totalDist);
        canvas.drawLine(p1, p2, routePaint);
        d += dashLen + gapLen;
      }
    }

    for (final loc in locations) {
      final pos = _project(loc.lat, loc.lng, size);
      final isStart = loc.nameEn == start.nameEn;
      final isDest = loc.nameEn == destination.nameEn;

      final dotRadius = (isStart || isDest) ? 8.5 : 4.2;
      final dotColor = isStart
          ? const Color(0xFF1D4ED8)
          : isDest
              ? const Color(0xFFDC2626)
              : const Color(0xFF0F766E);

      canvas.drawCircle(pos, dotRadius + 2, Paint()..color = Colors.white);
      canvas.drawCircle(pos, dotRadius, Paint()..color = dotColor);

      final isMajor = isStart ||
          isDest ||
          ['Dhaka', 'Chattogram', 'Sylhet', 'Rajshahi', 'Khulna', 'Barishal', 'Rangpur', 'Mymensingh', "Cox's Bazar"]
              .contains(loc.nameEn);

      if (isMajor) {
        final tp = TextPainter(
          text: TextSpan(
            text: loc.nameEn,
            style: TextStyle(
              fontFamily: 'Times New Roman',
              fontSize: (isStart || isDest) ? 13 : 10.5,
              fontWeight: (isStart || isDest) ? FontWeight.bold : FontWeight.w600,
              color: (isStart || isDest) ? const Color(0xFF0F172A) : const Color(0xFF334155),
              backgroundColor: Colors.white.withValues(alpha: 0.78),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        tp.paint(canvas, Offset(pos.dx + dotRadius + 4, pos.dy - tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BangladeshMapPainter oldDelegate) =>
      oldDelegate.start != start || oldDelegate.destination != destination;
}