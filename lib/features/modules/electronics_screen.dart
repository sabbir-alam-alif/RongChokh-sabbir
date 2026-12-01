import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/color_engine/color_math.dart';
import '../../core/services/app_state.dart';

class ElectronicsScreen extends StatefulWidget {
  const ElectronicsScreen({super.key});

  @override
  State<ElectronicsScreen> createState() => _ElectronicsScreenState();
}

class _ElectronicsScreenState extends State<ElectronicsScreen> {
  static const _fontFamily = 'Times New Roman';
  static const _fontFallback = ['Times', 'Georgia', 'serif'];

  static const _digitBands = [
    'Black', 'Brown', 'Red', 'Orange', 'Yellow',
    'Green', 'Blue', 'Violet', 'Grey', 'White'
  ];
  static const _tolBands = ['Gold (±5%)', 'Silver (±10%)', 'Brown (±1%)', 'Red (±2%)'];

  int _activeTab = 0; // 0: Cable & Wire Detector, 1: Resistor Calculator

  // Resistor state
  int _b1 = 1;
  int _b2 = 0;
  int _mult = 2;
  String _tol = 'Gold (±5%)';

  // Cable/Wire Scanner state
  Uint8List? _imageBytes;
  img.Image? _decoded;
  Offset? _tapNormalized;
  Color? _sampledColor;
  NamedColor? _detectedBand;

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

  String _formatOhms() {
    final ohms = ((_b1 * 10) + _b2) * math.pow(10, _mult).toDouble();
    if (ohms >= 1e6) return '${(ohms / 1e6).toStringAsFixed(2)} MΩ $_tol';
    if (ohms >= 1e3) return '${(ohms / 1e3).toStringAsFixed(2)} kΩ $_tol';
    return '${ohms.toStringAsFixed(0)} Ω $_tol';
  }

  Color _bandColor(int idx) => ColorMath.iecResistorColors[idx].color;

  /// Electrical & Electronics standard wire role by IEC color
  String _wireRole(String colorEn) {
    switch (colorEn.toLowerCase()) {
      case 'red':
        return 'DC Positive (+VCC) / AC Live (Phase) — সতর্কতা: পাওয়ার লাইন';
      case 'brown':
        return 'AC Live / Phase (IEC Standard) — মূল বিদ্যুৎ লাইন';
      case 'black':
        return 'DC Ground (GND / -) / AC Neutral — নেগেটিভ বা নিউট্রাল';
      case 'blue':
        return 'AC Neutral (IEC Standard) / DC Signal — নিউট্রাল তার';
      case 'green':
      case 'yellow':
        return 'Protective Earth / Grounding — আর্থিং বা নিরাপত্তা তার';
      case 'white':
      case 'grey':
        return 'Neutral Return / Data Signal Line — সিগন্যাল বা নিউট্রাল';
      case 'orange':
      case 'violet':
        return 'Auxiliary / Control / Data Signal — কন্ট্রোল বা ডাটা লাইন';
      default:
        return 'General Purpose / Signal Wire — সাধারণ বা সিগন্যাল তার';
    }
  }

  Future<void> _pickCableImage(ImageSource source) async {
    final f = await ImagePicker().pickImage(source: source, maxWidth: 900);
    if (f == null) return;
    final bytes = await f.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return;

    setState(() {
      _imageBytes = bytes;
      _decoded = decoded;
      _tapNormalized = const Offset(0.5, 0.5);
    });
    _analyzeWireAt(0.5, 0.5, speak: true);
  }

  void _analyzeWireAt(double nx, double ny, {required bool speak}) {
    final decoded = _decoded;
    if (decoded == null) return;

    final maxX = decoded.width - 1;
    final maxY = decoded.height - 1;
    final cx = (nx * maxX).round().clamp(0, maxX);
    final cy = (ny * maxY).round().clamp(0, maxY);

    int sumR = 0, sumG = 0, sumB = 0, count = 0;
    final x0 = (cx - 4).clamp(0, maxX);
    final x1 = (cx + 4).clamp(0, maxX);
    final y0 = (cy - 4).clamp(0, maxY);
    final y1 = (cy + 4).clamp(0, maxY);

    for (int y = y0; y <= y1; y++) {
      for (int x = x0; x <= x1; x++) {
        final px = decoded.getPixel(x, y);
        sumR += px.r.toInt();
        sumG += px.g.toInt();
        sumB += px.b.toInt();
        count++;
      }
    }
    if (count == 0) return;

    final avg = Color.fromARGB(
      255,
      (sumR / count).round().clamp(0, 255),
      (sumG / count).round().clamp(0, 255),
      (sumB / count).round().clamp(0, 255),
    );
    final band = ColorMath.matchIecBandColor(avg);

    setState(() {
      _sampledColor = avg;
      _detectedBand = band;
    });

    if (speak && mounted) {
      context.read<AppState>().speak('তারের রঙ ${band.nameBn}, ${band.nameEn}');
    }
  }

  @override
  Widget build(BuildContext context) {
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
              child: const Icon(Icons.memory_rounded, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Electronic Components & Cable Scanner',
                overflow: TextOverflow.ellipsis,
                style: _tnr(size: 20, weight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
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
              constraints: const BoxConstraints(maxWidth: 860),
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
                            // Smart Mode Switcher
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
                                    child: _tabBtn(
                                      label: 'Cable / Wire Detector',
                                      icon: Icons.cable_rounded,
                                      selected: _activeTab == 0,
                                      colors: const [Color(0xFFDC2626), Color(0xFFF97316)],
                                      onTap: () => setState(() => _activeTab = 0),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: _tabBtn(
                                      label: 'Resistor Calculator',
                                      icon: Icons.electrical_services_rounded,
                                      selected: _activeTab == 1,
                                      colors: const [Color(0xFF1D4ED8), Color(0xFF6D28D9)],
                                      onTap: () => setState(() => _activeTab = 1),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            if (_activeTab == 0) _buildCableDetector() else _buildResistorCalculator(),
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

  Widget _buildCableDetector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _gradientBtn(
                label: 'Scan Cable (Camera)',
                icon: Icons.camera_alt_rounded,
                colors: const [Color(0xFFDC2626), Color(0xFFF97316)],
                onTap: () => _pickCableImage(ImageSource.camera),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _gradientBtn(
                label: 'Upload Photo (Gallery)',
                icon: Icons.photo_library_rounded,
                colors: const [Color(0xFF1D4ED8), Color(0xFF0F766E)],
                onTap: () => _pickCableImage(ImageSource.gallery),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_imageBytes != null && _decoded != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Row(
              children: [
                const Icon(Icons.touch_app_rounded, size: 18, color: Color(0xFFDC2626)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'যেকোনো তার বা ক্যাবলের ওপর ট্যাপ/ড্র্যাগ করুন — রঙ ও ইলেকট্রিক্যাল কাজ দেখাবে:',
                    style: _tnr(size: 13.5, weight: FontWeight.w600, color: const Color(0xFF991B1B)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 330),
              child: AspectRatio(
                aspectRatio: _decoded!.width / _decoded!.height,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    void handle(Offset pos, {required bool speak}) {
                      final nx = (pos.dx / constraints.maxWidth).clamp(0.0, 1.0);
                      final ny = (pos.dy / constraints.maxHeight).clamp(0.0, 1.0);
                      setState(() => _tapNormalized = Offset(nx, ny));
                      _analyzeWireAt(nx, ny, speak: speak);
                    }

                    return GestureDetector(
                      onTapDown: (d) => handle(d.localPosition, speak: true),
                      onPanUpdate: (d) => handle(d.localPosition, speak: false),
                      onPanEnd: (_) {
                        if (_detectedBand != null) {
                          context.read<AppState>().speak(
                                'তারের রঙ ${_detectedBand!.nameBn}, ${_detectedBand!.nameEn}',
                              );
                        }
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.memory(_imageBytes!, fit: BoxFit.fill),
                          ),
                          if (_tapNormalized != null)
                            Positioned(
                              left: _tapNormalized!.dx * constraints.maxWidth - 20,
                              top: _tapNormalized!.dy * constraints.maxHeight - 20,
                              child: IgnorePointer(
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 3),
                                    boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
                                  ),
                                  child: const Center(child: Icon(Icons.add_rounded, color: Colors.white, size: 20)),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ] else
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFEF2F2), Color(0xFFFFFBEB)]),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFDC2626), Color(0xFFF59E0B)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.cable_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'যেকোনো ইলেকট্রিক্যাল তার, জাম্পার ক্যাবল বা রেজিস্টরের ছবি দিন এবং তারটির ওপর ট্যাপ করে রঙ ও কাজ (Live / Neutral / Ground) শনাক্ত করুন।',
                    style: _tnr(size: 14, color: const Color(0xFF334155), height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        if (_detectedBand != null && _sampledColor != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFF8FAFC), Color(0xFFEFF6FF)]),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFBFDBFE), width: 1.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: _sampledColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(color: _sampledColor!.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_detectedBand!.nameEn} Wire (${_detectedBand!.nameBn} তার)',
                        style: _tnr(size: 19, weight: FontWeight.bold, color: const Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _wireRole(_detectedBand!.nameEn),
                        style: _tnr(size: 14, weight: FontWeight.w600, color: const Color(0xFF1E3A8A)),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'HEX: ${ColorMath.toHex(_sampledColor!)}',
                        style: _tnr(size: 12.5, color: const Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => context.read<AppState>().speak(
                        'তারের রঙ ${_detectedBand!.nameBn}, ${_detectedBand!.nameEn}',
                      ),
                  icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF2563EB)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResistorCalculator() {
    final valueText = _formatOhms();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Visual Resistor Diagram with Metallic Leads
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFFBEB), Color(0xFFF8FAFC)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFDE68A), width: 1.5),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: Container(height: 6, color: const Color(0xFF94A3B8))),
                  Expanded(
                    flex: 5,
                    child: Container(
                      height: 68,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6C79C),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF92400E), width: 2),
                        boxShadow: [
                          BoxShadow(color: Colors.brown.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _bandBar(_bandColor(_b1), '$_b1'),
                          _bandBar(_bandColor(_b2), '$_b2'),
                          _bandBar(_bandColor(_mult), '10^$_mult'),
                          _bandBar(const Color(0xFFC9A227), '±'),
                        ],
                      ),
                    ),
                  ),
                  Expanded(child: Container(height: 6, color: const Color(0xFF94A3B8))),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                valueText,
                style: _tnr(size: 26, weight: FontWeight.bold, color: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 6),
              ElevatedButton.icon(
                onPressed: () => context.read<AppState>().speak('Resistor value $valueText'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.volume_up_rounded, size: 18),
                label: Text('ভয়েসে শুনুন', style: _tnr(size: 14, weight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _dropdownBand('Band 1 (প্রথম অঙ্ক)', _b1, (v) => setState(() => _b1 = v)),
        const SizedBox(height: 12),
        _dropdownBand('Band 2 (দ্বিতীয় অঙ্ক)', _b2, (v) => setState(() => _b2 = v)),
        const SizedBox(height: 12),
        _dropdownBand('Multiplier (গুণিতক)', _mult, (v) => setState(() => _mult = v)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _tol,
          style: _tnr(size: 15.5, color: const Color(0xFF0F172A)),
          decoration: InputDecoration(
            labelText: 'Tolerance Band',
            labelStyle: _tnr(size: 14, weight: FontWeight.bold, color: const Color(0xFF1E3A8A)),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: _tolBands.map((t) => DropdownMenuItem(value: t, child: Text(t, style: _tnr(size: 15)))).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _tol = v);
          },
        ),
      ],
    );
  }

  Widget _tabBtn({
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
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: selected ? LinearGradient(colors: colors) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: selected ? Colors.white : const Color(0xFF475569)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: _tnr(
                  size: 14.5,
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

  Widget _gradientBtn({
    required String label,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(colors: colors),
        boxShadow: [BoxShadow(color: colors.first.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 5))],
      ),
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        icon: Icon(icon, color: Colors.white),
        label: Text(label, style: _tnr(size: 15.5, weight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  Widget _bandBar(Color c, String label) {
    return Container(
      width: 26,
      height: 64,
      color: c,
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(color: Colors.black, blurRadius: 3)],
        ),
      ),
    );
  }

  Widget _dropdownBand(String label, int val, ValueChanged<int> onChanged) {
    return DropdownButtonFormField<int>(
      value: val,
      style: _tnr(size: 15.5, color: const Color(0xFF0F172A)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: _tnr(size: 14, weight: FontWeight.bold, color: const Color(0xFF1E3A8A)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: List.generate(_digitBands.length, (i) {
        final item = ColorMath.iecResistorColors[i];
        return DropdownMenuItem(
          value: i,
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: item.color,
                  border: Border.all(color: Colors.black45),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Text('$i — ${item.nameEn} (${item.nameBn})', style: _tnr(size: 15)),
            ],
          ),
        );
      }),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}