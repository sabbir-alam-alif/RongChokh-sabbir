import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/color_engine/color_math.dart';
import '../../core/services/app_state.dart';

class ColorDetectionScreen extends StatefulWidget {
  const ColorDetectionScreen({super.key});

  @override
  State<ColorDetectionScreen> createState() => _ColorDetectionScreenState();
}

class _ColorDetectionScreenState extends State<ColorDetectionScreen> {
  static const String _fontFamily = 'Times New Roman';
  static const List<String> _fontFallback = ['Times', 'Georgia', 'serif'];

  Uint8List? _imageBytes;
  img.Image? _decoded;
  ColorMatchResult? _result;
  String? _gatekeeperWarning;
  Offset? _tapNormalized;

  TextStyle _tnr({
    double? size,
    FontWeight? weight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: source, maxWidth: 1024);
    if (xfile == null) return;
    final bytes = await xfile.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return;

    setState(() {
      _imageBytes = bytes;
      _decoded = decoded;
      _tapNormalized = const Offset(0.5, 0.5);
    });
    _analyzeAt(0.5, 0.5, speakResult: true);
  }

  void _analyzeAt(double nx, double ny, {bool speakResult = true}) {
    final decoded = _decoded;
    if (decoded == null) return;

    final maxX = decoded.width - 1;
    final maxY = decoded.height - 1;
    final cx = (nx * maxX).round().clamp(0, maxX);
    final cy = (ny * maxY).round().clamp(0, maxY);

    // Sample 9x9 pixel patch around the exact tapped coordinate
    int sumR = 0, sumG = 0, sumB = 0;
    int count = 0;
    int blownPixels = 0;

    final minX = (cx - 4).clamp(0, maxX);
    final endX = (cx + 4).clamp(0, maxX);
    final minY = (cy - 4).clamp(0, maxY);
    final endY = (cy + 4).clamp(0, maxY);

    for (int y = minY; y <= endY; y++) {
      for (int x = minX; x <= endX; x++) {
        final px = decoded.getPixel(x, y);
        final r = px.r.toInt();
        final g = px.g.toInt();
        final b = px.b.toInt();
        sumR += r;
        sumG += g;
        sumB += b;
        count++;
        if (r > 248 && g > 248 && b > 248) blownPixels++;
      }
    }

    if (count == 0) return;
    final avgColor = Color.fromARGB(
      255,
      (sumR / count).round().clamp(0, 255),
      (sumG / count).round().clamp(0, 255),
      (sumB / count).round().clamp(0, 255),
    );

    // Direct accurate CIEDE2000 matching on the true sampled color
    final match = ColorMath.identifyColor(avgColor);

    String? warn;
    if (blownPixels > count * 0.75) {
      warn =
          'অতিরিক্ত আলোর প্রতিফলন (Glare) পাওয়া গেছে! ক্যামেরার অ্যাঙ্গেল একটু ঘোরান।';
    } else if (match.confidence < 0.65) {
      warn = 'কনফিডেন্স ৬৫%-এর নিচে! ভালো আলোতে আরও কাছ থেকে ছবি তুলুন।';
    }

    setState(() {
      _result = match;
      _gatekeeperWarning = warn;
    });

    if (speakResult) {
      context.read<AppState>().speak(
            '${match.match.nameBn}, ${match.match.nameEn}',
          );
    }
  }

  void _clearImage() {
    setState(() {
      _imageBytes = null;
      _decoded = null;
      _tapNormalized = null;
      _result = null;
      _gatekeeperWarning = null;
    });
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
              child: const Icon(
                Icons.colorize_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Color Detection',
              style: _tnr(
                size: 21,
                weight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        actions: [
          if (_imageBytes != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: ElevatedButton.icon(
                onPressed: _clearImage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  'Clear',
                  style: _tnr(size: 14, weight: FontWeight.bold),
                ),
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
            stops: [0.0, 0.35, 0.72, 1.0],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 30,
                      offset: const Offset(0, 14),
                    ),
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
                            // 1. Camera & Gallery Gradient Action Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF1D4ED8),
                                          Color(0xFF4F46E5),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF2563EB)
                                              .withValues(alpha: 0.3),
                                          blurRadius: 12,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _pickImage(ImageSource.camera),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 15,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.camera_alt_rounded,
                                        color: Colors.white,
                                      ),
                                      label: Text(
                                        'Camera',
                                        style: _tnr(
                                          size: 16,
                                          weight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF0F766E),
                                          Color(0xFF06B6D4),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF0F766E)
                                              .withValues(alpha: 0.28),
                                          blurRadius: 12,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _pickImage(ImageSource.gallery),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 15,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.photo_library_rounded,
                                        color: Colors.white,
                                      ),
                                      label: Text(
                                        'Gallery',
                                        style: _tnr(
                                          size: 16,
                                          weight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // 2. Exact-Ratio Interactive Image Viewer OR Sample Swatch Picker
                            if (_imageBytes != null && _decoded != null)
                              _buildInteractiveImageStage()
                            else
                              _buildDemoSwatchPicker(),

                            // 3. Glare / Low Confidence Warning
                            if (_gatekeeperWarning != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.all(13),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFBEB),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFF59E0B),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      color: Color(0xFFD97706),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _gatekeeperWarning!,
                                        style: _tnr(
                                          size: 14,
                                          weight: FontWeight.w600,
                                          color: const Color(0xFF92400E),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            // 4. Stylish Detected Color Result Card
                            if (_result != null) ...[
                              const SizedBox(height: 18),
                              _buildResultCard(_result!),
                            ],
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

  Widget _buildInteractiveImageStage() {
    final aspect = _decoded!.width / _decoded!.height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Row(
            children: [
              const Icon(Icons.touch_app_rounded,
                  size: 18, color: Color(0xFF2563EB)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ছবির যেকোনো জায়গায় ট্যাপ বা ড্র্যাগ করে নির্ভুল রঙ শনাক্ত করুন:',
                  style: _tnr(
                    size: 13.5,
                    weight: FontWeight.w600,
                    color: const Color(0xFF1E3A8A),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: AspectRatio(
              aspectRatio: aspect,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  void handleTouch(Offset localPos, {required bool speak}) {
                    final nx =
                        (localPos.dx / constraints.maxWidth).clamp(0.0, 1.0);
                    final ny =
                        (localPos.dy / constraints.maxHeight).clamp(0.0, 1.0);
                    setState(() => _tapNormalized = Offset(nx, ny));
                    _analyzeAt(nx, ny, speakResult: speak);
                  }

                  return GestureDetector(
                    onTapDown: (d) =>
                        handleTouch(d.localPosition, speak: true),
                    onPanUpdate: (d) =>
                        handleTouch(d.localPosition, speak: false),
                    onPanEnd: (_) {
                      if (_result != null) {
                        context.read<AppState>().speak(
                              '${_result!.match.nameBn}, ${_result!.match.nameEn}',
                            );
                      }
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(
                            _imageBytes!,
                            fit: BoxFit.fill,
                          ),
                        ),
                        if (_tapNormalized != null)
                          Positioned(
                            left:
                                _tapNormalized!.dx * constraints.maxWidth - 20,
                            top:
                                _tapNormalized!.dy * constraints.maxHeight - 20,
                            child: IgnorePointer(
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 3),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black54,
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.add_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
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
      ],
    );
  }

  Widget _buildResultCard(ColorMatchResult res) {
    final c = res.sampledColor;
    final confPct = (res.confidence * 100).round();
    final confColor = confPct >= 80
        ? const Color(0xFF10B981)
        : confPct >= 65
            ? const Color(0xFFF59E0B)
            : const Color(0xFFDC2626);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF8FAFC), Color(0xFFEFF6FF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: c.withValues(alpha: 0.45),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${res.match.nameEn} (${res.match.nameBn})',
                  style: _tnr(
                    size: 21,
                    weight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _infoBadge('HEX: ${ColorMath.toHex(c)}',
                        const Color(0xFF1E3A8A)),
                    _infoBadge(
                      'RGB: ${(c.r * 255).round()}, ${(c.g * 255).round()}, ${(c.b * 255).round()}',
                      const Color(0xFF475569),
                    ),
                    _infoBadge('Confidence: $confPct%', confColor),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: IconButton(
              tooltip: 'Speak Color Name',
              onPressed: () => context.read<AppState>().speak(
                    '${res.match.nameBn}, ${res.match.nameEn}',
                  ),
              icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: _tnr(
          size: 12.5,
          weight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildDemoSwatchPicker() {
    const samples = [
      Color(0xFFD32F2F), // Red
      Color(0xFF2E7D32), // Green
      Color(0xFFFBC02D), // Yellow
      Color(0xFF1976D2), // Blue
      Color(0xFF8E24AA), // Purple
      Color(0xFFFB8C00), // Orange
      Color(0xFF008080), // Teal
      Color(0xFF795548), // Brown
      Color(0xFFE91E63), // Pink
      Color(0xFF00BCD4), // Cyan
      Color(0xFF212121), // Black
      Color(0xFF9E9E9E), // Gray
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.palette_rounded,
                  color: Color(0xFF4F46E5), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ছবি তুলুন অথবা নিচের যেকোনো স্যাম্পল রঙ ট্যাপ করে টেস্ট করুন:',
                  style: _tnr(
                    size: 15,
                    weight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: samples.map((c) {
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  final m = ColorMath.identifyColor(c);
                  setState(() {
                    _result = m;
                    _gatekeeperWarning = null;
                  });
                  context
                      .read<AppState>()
                      .speak('${m.match.nameBn}, ${m.match.nameEn}');
                },
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: c.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}