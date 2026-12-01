import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/color_engine/color_math.dart';
import '../../core/color_engine/shader_filter.dart';
import '../../core/models/user_profile.dart';
import '../../core/services/app_state.dart';

class _ChartSeries {
  final Color color;
  final ColorMatchResult result;
  final double percent;
  final int pattern;

  const _ChartSeries({
    required this.color,
    required this.result,
    required this.percent,
    required this.pattern,
  });
}

class _DemoBar {
  final String label;
  final double value;
  final Color color;
  final int pattern;

  const _DemoBar({
    required this.label,
    required this.value,
    required this.color,
    required this.pattern,
  });
}

class GraphChartScreen extends StatefulWidget {
  const GraphChartScreen({super.key});

  @override
  State<GraphChartScreen> createState() => _GraphChartScreenState();
}

class _GraphChartScreenState extends State<GraphChartScreen> {
  static const String _font = 'Times New Roman';
  static const List<String> _patterns = [
    'Diagonal Stripes (////)',
    'Polka Dots (••••)',
    'Crosshatch (XXXX)',
    'Horizontal Bars (====)',
  ];

  static const List<_DemoBar> _demoBars = [
    _DemoBar(label: 'Sales (A)', value: 0.85, color: Color(0xFFD32F2F), pattern: 0),
    _DemoBar(label: 'Profit (B)', value: 0.62, color: Color(0xFF2E7D32), pattern: 1),
    _DemoBar(label: 'Cost (C)', value: 0.48, color: Color(0xFFF57C00), pattern: 2),
    _DemoBar(label: 'Growth (D)', value: 0.74, color: Color(0xFF1976D2), pattern: 3),
  ];

  int _tab = 0;
  FilterPreviewMode _mode = FilterPreviewMode.corrected;
  bool _hatchOn = true;

  Uint8List? _bytes;
  img.Image? _decoded;
  Offset? _tap;
  ColorMatchResult? _tapped;
  List<_ChartSeries> _series = [];

  TextStyle _tnr({double? s, FontWeight? w, Color? c}) {
    return TextStyle(
      fontFamily: _font,
      fontFamilyFallback: const ['Times', 'Georgia', 'serif'],
      fontSize: s,
      fontWeight: w,
      color: c,
    );
  }

  Future<void> _pick(ImageSource src) async {
    final XFile? f = await ImagePicker().pickImage(source: src, maxWidth: 900);
    if (f == null) return;
    final Uint8List bytes = await f.readAsBytes();
    final img.Image? dec = img.decodeImage(bytes);
    if (dec == null) return;

    final List<_ChartSeries> found = _extractSeries(dec);
    setState(() {
      _bytes = bytes;
      _decoded = dec;
      _tap = null;
      _tapped = null;
      _series = found;
    });

    if (mounted && found.isNotEmpty) {
      context.read<AppState>().speak(
            'চার্টে ${found.length}টি ডেটা সিরিজ পাওয়া গেছে।',
          );
    }
  }

  List<_ChartSeries> _extractSeries(img.Image image) {
    final Map<String, List<int>> buckets = {};
    int total = 0;
    final int sx = (image.width / 100).ceil().clamp(1, 8);
    final int sy = (image.height / 100).ceil().clamp(1, 8);

    for (int y = 0; y < image.height; y += sy) {
      for (int x = 0; x < image.width; x += sx) {
        final px = image.getPixel(x, y);
        final int r = px.r.toInt();
        final int g = px.g.toInt();
        final int b = px.b.toInt();
        final HSVColor hsv = HSVColor.fromColor(Color.fromARGB(255, r, g, b));
        if (hsv.saturation < 0.24 || hsv.value < 0.22) continue;

        total++;
        final int hueBin = (hsv.hue / 24).floor() % 15;
        final int valBin = hsv.value > 0.6 ? 1 : 0;
        final String key = '$hueBin-$valBin';

        final List<int> entry = buckets.putIfAbsent(key, () => [0, 0, 0, 0]);
        entry[0] = entry[0] + 1;
        entry[1] = entry[1] + r;
        entry[2] = entry[2] + g;
        entry[3] = entry[3] + b;
      }
    }
    if (total == 0) return [];

    final List<List<int>> sorted = buckets.values.toList();
    sorted.sort((List<int> a, List<int> b) => b[0].compareTo(a[0]));

    final List<_ChartSeries> out = [];
    final Set<String> seen = {};

    for (final List<int> b in sorted) {
      final double pct = (b[0] / total) * 100.0;
      if (pct < 3.5) continue;
      final Color col = Color.fromARGB(
        255,
        b[1] ~/ b[0],
        b[2] ~/ b[0],
        b[3] ~/ b[0],
      );
      final ColorMatchResult m = ColorMath.identifyColor(col);
      if (seen.contains(m.match.nameEn)) continue;
      seen.add(m.match.nameEn);
      out.add(
        _ChartSeries(
          color: col,
          result: m,
          percent: pct,
          pattern: out.length % _patterns.length,
        ),
      );
      if (out.length >= 6) break;
    }
    return out;
  }

  void _inspect(double nx, double ny, bool speak) {
    final img.Image? dec = _decoded;
    if (dec == null) return;
    final int cx = (nx * (dec.width - 1)).round().clamp(0, dec.width - 1);
    final int cy = (ny * (dec.height - 1)).round().clamp(0, dec.height - 1);
    final px = dec.getPixel(cx, cy);
    final Color c = Color.fromARGB(255, px.r.toInt(), px.g.toInt(), px.b.toInt());
    final ColorMatchResult m = ColorMath.identifyColor(c);
    setState(() => _tapped = m);
    if (speak && mounted) {
      context.read<AppState>().speak('${m.match.nameBn}, ${m.match.nameEn}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final VisionProfile profile = context.watch<AppState>().visionProfile;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: Text(
          'Graph & Chart Analyzer',
          style: _tnr(s: 20, w: FontWeight.bold, c: Colors.white),
        ),
        actions: [
          if (_bytes != null && _tab == 0)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _bytes = null;
                  _decoded = null;
                  _tap = null;
                  _tapped = null;
                  _series = [];
                });
              },
              icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
              label: Text(
                'Clear',
                style: _tnr(s: 14, w: FontWeight.bold, c: Colors.white),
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
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E3A8A),
              Color(0xFF0F766E),
              Color(0xFF4C1D95),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Container(
                      height: 6,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF2563EB),
                            Color(0xFF10B981),
                            Color(0xFFF59E0B),
                            Color(0xFF7C3AED),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _pill(
                                  'Scan Chart Image',
                                  _tab == 0,
                                  const Color(0xFF0F766E),
                                  () => setState(() => _tab = 0),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _pill(
                                  'Hatch Pattern Preview',
                                  _tab == 1,
                                  const Color(0xFF4F46E5),
                                  () => setState(() => _tab = 1),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_tab == 0)
                            _scannerBody(profile)
                          else
                            _previewBody(profile),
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
    );
  }

  Widget _scannerBody(VisionProfile profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _pick(ImageSource.camera),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.camera_alt),
                label: Text('Camera', style: _tnr(s: 15, w: FontWeight.bold, c: Colors.white)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _pick(ImageSource.gallery),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.photo_library),
                label: Text('Gallery', style: _tnr(s: 15, w: FontWeight.bold, c: Colors.white)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_bytes != null && _decoded != null) ...[
          _cvdBar(),
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: AspectRatio(
                aspectRatio: _decoded!.width / _decoded!.height,
                child: LayoutBuilder(
                  builder: (BuildContext ctx, BoxConstraints c) {
                    return GestureDetector(
                      onTapDown: (TapDownDetails d) {
                        final double nx = (d.localPosition.dx / c.maxWidth).clamp(0.0, 1.0);
                        final double ny = (d.localPosition.dy / c.maxHeight).clamp(0.0, 1.0);
                        setState(() => _tap = Offset(nx, ny));
                        _inspect(nx, ny, true);
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: PersonalizedColorFilter(
                              profile: profile,
                              mode: _mode,
                              child: Image.memory(_bytes!, fit: BoxFit.fill),
                            ),
                          ),
                          if (_tap != null)
                            Positioned(
                              left: _tap!.dx * c.maxWidth - 18,
                              top: _tap!.dy * c.maxHeight - 18,
                              child: IgnorePointer(
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 3),
                                  ),
                                  child: const Icon(Icons.add, color: Colors.white, size: 18),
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
          if (_tapped != null) ...[
            const SizedBox(height: 12),
            ListTile(
              tileColor: const Color(0xFFEFF6FF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              leading: CircleAvatar(backgroundColor: _tapped!.sampledColor),
              title: Text(
                'Tapped: ${_tapped!.match.nameEn} (${_tapped!.match.nameBn})',
                style: _tnr(s: 16, w: FontWeight.bold),
              ),
              subtitle: Text(
                'HEX: ${ColorMath.toHex(_tapped!.sampledColor)}',
                style: _tnr(s: 13),
              ),
            ),
          ],
          if (_series.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Detected Chart Series (${_series.length}):',
              style: _tnr(s: 16.5, w: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < _series.length; i++)
              Card(
                child: ListTile(
                  leading: SizedBox(
                    width: 40,
                    height: 40,
                    child: CustomPaint(
                      painter: _HatchBarPainter(
                        _series[i].color,
                        _series[i].pattern,
                        true,
                      ),
                    ),
                  ),
                  title: Text(
                    'Series ${i + 1}: ${_series[i].result.match.nameEn} (${_series[i].result.match.nameBn})',
                    style: _tnr(s: 15, w: FontWeight.bold),
                  ),
                  subtitle: Text(_patterns[_series[i].pattern], style: _tnr(s: 13)),
                  trailing: Text(
                    '${_series[i].percent.toStringAsFixed(1)}%',
                    style: _tnr(s: 14, w: FontWeight.bold, c: const Color(0xFF1D4ED8)),
                  ),
                ),
              ),
          ],
        ] else
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDFA),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF99F6E4)),
            ),
            child: Text(
              'যেকোনো Bar Chart, Pie Chart বা Line Graph-এর ছবি আপলোড করুন। অ্যাপটি অটোমেটিক প্রতিটি সিরিজের রঙ, শতকরা হার ও হ্যাচ প্যাটার্ন শনাক্ত করবে।',
              style: _tnr(s: 14.5, c: const Color(0xFF115E59)),
            ),
          ),
      ],
    );
  }

  Widget _previewBody(VisionProfile profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cvdBar(),
        const SizedBox(height: 10),
        SwitchListTile(
          title: Text(
            'জ্যামিতিক হ্যাচ প্যাটার্ন চালু করুন',
            style: _tnr(s: 15.5, w: FontWeight.bold),
          ),
          value: _hatchOn,
          onChanged: (bool v) => setState(() => _hatchOn = v),
        ),
        const SizedBox(height: 12),
        PersonalizedColorFilter(
          profile: profile,
          mode: _mode,
          child: SizedBox(
            height: 220,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _demoBars.map((_DemoBar d) {
                final int pct = (d.value * 100).round();
                return InkWell(
                  onTap: () => context.read<AppState>().speak('${d.label}, $pct percent'),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('$pct%', style: _tnr(s: 14.5, w: FontWeight.bold)),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                        child: SizedBox(
                          width: 58,
                          height: 155 * d.value,
                          child: CustomPaint(
                            painter: _HatchBarPainter(d.color, d.pattern, _hatchOn),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(d.label, style: _tnr(s: 13, w: FontWeight.bold)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _cvdBar() {
    return Row(
      children: [
        Expanded(
          child: _pill(
            'Original',
            _mode == FilterPreviewMode.original,
            const Color(0xFF475569),
            () => setState(() => _mode = FilterPreviewMode.original),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _pill(
            'Corrected',
            _mode == FilterPreviewMode.corrected,
            const Color(0xFF1D4ED8),
            () => setState(() => _mode = FilterPreviewMode.corrected),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _pill(
            'Simulated',
            _mode == FilterPreviewMode.simulatedCvd,
            const Color(0xFF7C3AED),
            () => setState(() => _mode = FilterPreviewMode.simulatedCvd),
          ),
        ),
      ],
    );
  }

  Widget _pill(String label, bool active, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? color : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: _tnr(
            s: 14,
            w: FontWeight.bold,
            c: active ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}

class _HatchBarPainter extends CustomPainter {
  final Color color;
  final int type;
  final bool show;

  _HatchBarPainter(this.color, this.type, this.show);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    if (!show) return;

    final Paint p = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 2.0;

    if (type == 0) {
      for (double i = -size.height; i < size.width + size.height; i += 10) {
        canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), p);
      }
    } else if (type == 1) {
      for (double y = 6; y < size.height; y += 12) {
        for (double x = 6; x < size.width; x += 12) {
          canvas.drawCircle(Offset(x, y), 2.5, p);
        }
      }
    } else if (type == 2) {
      for (double i = -size.height; i < size.width + size.height; i += 12) {
        canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), p);
        canvas.drawLine(Offset(i + size.height, 0), Offset(i, size.height), p);
      }
    } else {
      for (double y = 6; y < size.height; y += 10) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HatchBarPainter old) {
    return old.show != show || old.color != color || old.type != type;
  }
}