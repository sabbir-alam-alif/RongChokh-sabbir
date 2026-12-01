import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/color_engine/color_math.dart';
import '../../core/color_engine/shader_filter.dart';
import '../../core/models/user_profile.dart';
import '../../core/services/app_state.dart';

class UiCheckScreen extends StatefulWidget {
  const UiCheckScreen({super.key});

  @override
  State<UiCheckScreen> createState() => _UiCheckScreenState();
}

class _UiCheckScreenState extends State<UiCheckScreen> {
  static const String _font = 'Times New Roman';

  int _tab = 0; // 0: Screenshot Audit, 1: Live WCAG Contrast Checker
  FilterPreviewMode _mode = FilterPreviewMode.simulatedCvd;

  // Screenshot Audit State
  Uint8List? _screenshot;
  int _auditScore = 0;
  int _shiftPct = 0;
  bool _hasRedGreenConflict = false;
  List<String> _suggestions = [];

  // Live Contrast Checker State
  Color _fgColor = const Color(0xFFFFFFFF);
  Color _bgColor = const Color(0xFF1E3A8A);

  static const List<Color> _swatches = [
    Color(0xFFFFFFFF),
    Color(0xFF0F172A),
    Color(0xFF1E3A8A),
    Color(0xFF2563EB),
    Color(0xFFDC2626),
    Color(0xFF16A34A),
    Color(0xFFF59E0B),
    Color(0xFF7C3AED),
    Color(0xFF0F766E),
    Color(0xFF64748B),
  ];

  TextStyle _tnr({double? s, FontWeight? w, Color? c, double? h}) {
    return TextStyle(
      fontFamily: _font,
      fontFamilyFallback: const ['Times', 'Georgia', 'serif'],
      fontSize: s,
      fontWeight: w,
      color: c,
      height: h,
    );
  }

  /// Exact WCAG 2.1 Contrast Ratio (1.0 to 21.0)
  double _contrastRatio(Color a, Color b) {
    final double l1 = a.computeLuminance();
    final double l2 = b.computeLuminance();
    final double lighter = math.max(l1, l2);
    final double darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  Future<void> _pickScreenshot(ImageSource source) async {
    final XFile? file = await ImagePicker().pickImage(source: source, maxWidth: 1024);
    if (file == null) return;
    final Uint8List bytes = await file.readAsBytes();
    final img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) return;
    if (!mounted) return;

    final VisionProfile profile = context.read<AppState>().visionProfile;
    final List<List<double>> simMat = ColorMath.machadoSimulationMatrix(
      profile.cvdType == CvdType.normal ? CvdType.deuteranopia : profile.cvdType,
      profile.cvdType == CvdType.normal ? 0.8 : profile.severityScore,
    );

    int redAlertPixels = 0;
    int greenSuccessPixels = 0;
    int lowDistinctionPairs = 0;
    int sampled = 0;

    final int stepX = (decoded.width / 90).ceil().clamp(2, 12);
    final int stepY = (decoded.height / 90).ceil().clamp(2, 12);

    for (int y = 0; y < decoded.height; y += stepY) {
      for (int x = 0; x < decoded.width; x += stepX) {
        final px = decoded.getPixel(x, y);
        final int r = px.r.toInt();
        final int g = px.g.toInt();
        final int b = px.b.toInt();
        final Color orig = Color.fromARGB(255, r, g, b);
        final Color sim = ColorMath.apply3x3(orig, simMat);

        final double dE = ColorMath.ciede2000(
          ColorMath.colorToLab(orig),
          ColorMath.colorToLab(sim),
        );
        sampled++;
        if (dE > 14.0) lowDistinctionPairs++;
        if (r > 180 && g < 90 && b < 90) redAlertPixels++;
        if (g > 150 && r < 100 && b < 100) greenSuccessPixels++;
      }
    }

    final int shift = ((lowDistinctionPairs / (sampled == 0 ? 1 : sampled)) * 100).round();
    final bool conflict = redAlertPixels > 8 && greenSuccessPixels > 8;
    int score = (100 - (shift * 0.75).round() - (conflict ? 18 : 0)).clamp(25, 98);

    final List<String> issues = [
      'CVD সিমুলেশনে স্ক্রিনের প্রায় $shift% অংশের রঙের পার্থক্য পরিবর্তিত হচ্ছে।',
    ];

    if (conflict) {
      issues.add(
        'সতর্কতা: স্ক্রিনে লাল (Error) এবং সবুজ (Success) রঙ একসাথে পাওয়া গেছে — শুধু রঙের বদলে ⚠️ এরর আইকন এবং ✅ চেকমার্ক আইকন যুক্ত করুন।',
      );
    } else {
      issues.add(
        'পজিটিভ: বড় কোনো লাল-সবুজ কনফ্লিক্ট পাওয়া যায়নি; তবে বাটনে স্পষ্ট টেক্সট লেবেল ও আন্ডারলাইন নিশ্চিত করুন।',
      );
    }
    issues.add(
      'সুপারিশ: WCAG AA মানদণ্ড অনুযায়ী টেক্সট ও ব্যাকগ্রাউন্ড কনট্রাস্ট কমপক্ষে 4.5:1 রাখুন।',
    );

    setState(() {
      _screenshot = bytes;
      _auditScore = score;
      _shiftPct = shift;
      _hasRedGreenConflict = conflict;
      _suggestions = issues;
    });

    context.read<AppState>().speak(
          'অ্যাক্সেসিবিলিটি স্কোর $score শতাংশ। স্ক্রিনের $shift শতাংশ রঙে পরিবর্তন দেখা গেছে।',
        );
  }

  Color _scoreColor(int score) {
    if (score >= 80) return const Color(0xFF10B981);
    if (score >= 60) return const Color(0xFFF59E0B);
    return const Color(0xFFDC2626);
  }

  @override
  Widget build(BuildContext context) {
    final VisionProfile profile = context.watch<AppState>().visionProfile;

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
              child: const Icon(Icons.web_asset, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Website & App UI Checker',
                overflow: TextOverflow.ellipsis,
                style: _tnr(s: 20, w: FontWeight.bold, c: Colors.white),
              ),
            ),
          ],
        ),
        actions: [
          if (_screenshot != null && _tab == 0)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _screenshot = null;
                  _suggestions = [];
                });
              },
              icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
              label: Text('Clear', style: _tnr(s: 14, w: FontWeight.bold, c: Colors.white)),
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
              constraints: const BoxConstraints(maxWidth: 880),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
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
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _pill(
                                  'Screenshot UI Audit',
                                  _tab == 0,
                                  const Color(0xFF4F46E5),
                                  () => setState(() => _tab = 0),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _pill(
                                  'WCAG Contrast Checker',
                                  _tab == 1,
                                  const Color(0xFF0F766E),
                                  () => setState(() => _tab = 1),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          if (_tab == 0)
                            _buildScreenshotAuditTab(profile)
                          else
                            _buildContrastCheckerTab(profile),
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

  Widget _buildScreenshotAuditTab(VisionProfile profile) {
    final Color scColor = _scoreColor(_auditScore);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _pickScreenshot(ImageSource.gallery),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.upload_file),
                label: Text('Upload Screenshot', style: _tnr(s: 15, w: FontWeight.bold, c: Colors.white)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _pickScreenshot(ImageSource.camera),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.camera_alt),
                label: Text('Capture Screen', style: _tnr(s: 15, w: FontWeight.bold, c: Colors.white)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_screenshot != null) ...[
          _cvdBar(),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: PersonalizedColorFilter(
                profile: profile,
                mode: _mode,
                child: Image.memory(_screenshot!, height: 300, fit: BoxFit.contain),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Score & Metrics Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scColor.withValues(alpha: 0.4), width: 1.5),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: scColor,
                  child: Text(
                    '$_auditScore',
                    style: _tnr(s: 20, w: FontWeight.bold, c: Colors.white),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'UI Accessibility Score: $_auditScore / 100',
                        style: _tnr(s: 17.5, w: FontWeight.bold, c: const Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Color Shift: $_shiftPct%  •  Red-Green Conflict: ${_hasRedGreenConflict ? "Detected" : "None"}',
                        style: _tnr(s: 13.5, c: const Color(0xFF475569)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => context.read<AppState>().speak(
                        'অ্যাক্সেসিবিলিটি স্কোর $_auditScore শতাংশ।',
                      ),
                  icon: Icon(Icons.volume_up, color: scColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Audit Suggestions Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UI অ্যাক্সেসিবিলিটি অডিট ও সাজেশন:',
                  style: _tnr(s: 16.5, w: FontWeight.bold, c: const Color(0xFF1E3A8A)),
                ),
                const SizedBox(height: 8),
                for (final String s in _suggestions)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.tips_and_updates_outlined, size: 18, color: Color(0xFF2563EB)),
                        const SizedBox(width: 8),
                        Expanded(child: Text(s, style: _tnr(s: 14, c: const Color(0xFF1E293B), h: 1.35))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ] else
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFEEF2FF), Color(0xFFF0FDFA)]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFC7D2FE)),
            ),
            child: Text(
              'যেকোনো ওয়েবসাইট বা মোবাইল অ্যাপের স্ক্রিনশট আপলোড করুন। আপনার CVD প্রোফাইল অনুযায়ী সিমুলেশন চালিয়ে অ্যাক্সেসিবিলিটি স্কোর এবং ডিজাইন উন্নতির পরামর্শ তৈরি হবে।',
              style: _tnr(s: 14.5, c: const Color(0xFF1E293B), h: 1.45),
            ),
          ),
      ],
    );
  }

  Widget _buildContrastCheckerTab(VisionProfile profile) {
    final double ratio = _contrastRatio(_fgColor, _bgColor);
    final bool passAALarge = ratio >= 3.0;
    final bool passAANormal = ratio >= 4.5;
    final bool passAAA = ratio >= 7.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cvdBar(),
        const SizedBox(height: 14),
        // Live UI Preview Box wrapped in PersonalizedColorFilter
        PersonalizedColorFilter(
          profile: profile,
          mode: _mode,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _bgColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
            ),
            child: Column(
              children: [
                Text(
                  'Sample UI Heading (নমুনা শিরোনাম)',
                  textAlign: TextAlign.center,
                  style: _tnr(s: 22, w: FontWeight.bold, c: _fgColor),
                ),
                const SizedBox(height: 8),
                Text(
                  'This is how normal body text looks to users with your selected color profile.',
                  textAlign: TextAlign.center,
                  style: _tnr(s: 14.5, c: _fgColor),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Contrast Score + WCAG Badges
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              Text(
                'WCAG 2.1 Contrast Ratio: ${ratio.toStringAsFixed(2)} : 1',
                style: _tnr(s: 19, w: FontWeight.bold, c: const Color(0xFF0F172A)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _wcagBadge('AA Large (3:1)', passAALarge),
                  _wcagBadge('AA Normal (4.5:1)', passAANormal),
                  _wcagBadge('AAA Enhanced (7:1)', passAAA),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Text Color (লেখার রঙ): ${ColorMath.toHex(_fgColor)}',
          style: _tnr(s: 15, w: FontWeight.bold, c: const Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _swatches.map((Color c) {
            final bool selected = c == _fgColor;
            return GestureDetector(
              onTap: () => setState(() => _fgColor = c),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? const Color(0xFF2563EB) : const Color(0xFFCBD5E1),
                    width: selected ? 3.5 : 1.5,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text(
          'Background Color (ব্যাকগ্রাউন্ড রঙ): ${ColorMath.toHex(_bgColor)}',
          style: _tnr(s: 15, w: FontWeight.bold, c: const Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _swatches.map((Color c) {
            final bool selected = c == _bgColor;
            return GestureDetector(
              onTap: () => setState(() => _bgColor = c),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? const Color(0xFF0F766E) : const Color(0xFFCBD5E1),
                    width: selected ? 3.5 : 1.5,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _wcagBadge(String label, bool passed) {
    final Color color = passed ? const Color(0xFF10B981) : const Color(0xFFDC2626);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        '${passed ? "✓ PASS" : "✕ FAIL"} • $label',
        style: _tnr(s: 13, w: FontWeight.bold, c: color),
      ),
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