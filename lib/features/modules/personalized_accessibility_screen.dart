import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/color_engine/shader_filter.dart';
import '../../core/models/user_profile.dart';
import '../../core/services/app_state.dart';

class PersonalizedAccessibilityScreen extends StatefulWidget {
  const PersonalizedAccessibilityScreen({super.key});

  @override
  State<PersonalizedAccessibilityScreen> createState() =>
      _PersonalizedAccessibilityScreenState();
}

class _PersonalizedAccessibilityScreenState
    extends State<PersonalizedAccessibilityScreen> {
  static const String _fontFamily = 'Times New Roman';
  static const List<String> _fontFallback = ['Times', 'Georgia', 'serif'];

  CameraController? _camera;
  bool _cameraFailed = false;
  FilterPreviewMode _mode = FilterPreviewMode.corrected;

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

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        setState(() => _cameraFailed = true);
        return;
      }
      final ctrl = CameraController(
        cams.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() => _camera = ctrl);
    } catch (_) {
      if (mounted) setState(() => _cameraFailed = true);
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  String _modeLabel(FilterPreviewMode m) {
    switch (m) {
      case FilterPreviewMode.original:
        return 'Original View';
      case FilterPreviewMode.corrected:
        return 'Corrected Filter';
      case FilterPreviewMode.simulatedCvd:
        return 'CVD Simulation';
    }
  }

  Color _modeAccent(FilterPreviewMode m) {
    switch (m) {
      case FilterPreviewMode.original:
        return const Color(0xFF475569);
      case FilterPreviewMode.corrected:
        return const Color(0xFF2563EB);
      case FilterPreviewMode.simulatedCvd:
        return const Color(0xFF7C3AED);
    }
  }

  Color _severityColor(int pct) {
    if (pct < 20) return const Color(0xFF10B981);
    if (pct < 50) return const Color(0xFFF59E0B);
    if (pct < 75) return const Color(0xFFEA580C);
    return const Color(0xFFDC2626);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profile = appState.visionProfile;
    final prefs = profile.customPreferences;
    final severityPct = (profile.severityScore * 100).round();
    final sevColor = _severityColor(severityPct);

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
                Icons.tune_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Personalized Color Accessibility',
                overflow: TextOverflow.ellipsis,
                style: _tnr(
                  size: 20.5,
                  weight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: ElevatedButton.icon(
              onPressed: () {
                appState.updateCustomPreferences(
                  prefs.copyWith(
                    intensitySlider: 0.75,
                    contrastBoost: 1.15,
                    hueShift: 0.0,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: Text(
                'Reset',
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
              constraints: const BoxConstraints(maxWidth: 880),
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
                            // 1. Stylish Pill Mode Switcher
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _modeTab(
                                      label: 'Original',
                                      icon: Icons.image_outlined,
                                      selected:
                                          _mode == FilterPreviewMode.original,
                                      gradient: const [
                                        Color(0xFF334155),
                                        Color(0xFF475569),
                                      ],
                                      onTap: () => setState(
                                        () =>
                                            _mode = FilterPreviewMode.original,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: _modeTab(
                                      label: 'Corrected',
                                      icon: Icons.auto_fix_high_rounded,
                                      selected:
                                          _mode == FilterPreviewMode.corrected,
                                      gradient: const [
                                        Color(0xFF1D4ED8),
                                        Color(0xFF0F766E),
                                      ],
                                      onTap: () => setState(
                                        () =>
                                            _mode = FilterPreviewMode.corrected,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: _modeTab(
                                      label: 'Simulated',
                                      icon: Icons.remove_red_eye_outlined,
                                      selected: _mode ==
                                          FilterPreviewMode.simulatedCvd,
                                      gradient: const [
                                        Color(0xFF6D28D9),
                                        Color(0xFFDB2777),
                                      ],
                                      onTap: () => setState(
                                        () => _mode =
                                            FilterPreviewMode.simulatedCvd,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 18),

                            // 2. Preview Stage Header + Live Filter Card
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                  width: 1.4,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _modeAccent(_mode)
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: _modeAccent(_mode)
                                                .withValues(alpha: 0.4),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.circle,
                                              size: 9,
                                              color: _modeAccent(_mode),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              _modeLabel(_mode),
                                              style: _tnr(
                                                size: 13,
                                                weight: FontWeight.bold,
                                                color: _modeAccent(_mode),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        (_camera != null &&
                                                _camera!.value.isInitialized)
                                            ? 'Live Camera Feed'
                                            : 'Interactive Demo Palette',
                                        style: _tnr(
                                          size: 13,
                                          weight: FontWeight.w600,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: SizedBox(
                                      height: 265,
                                      child: PersonalizedColorFilter(
                                        profile: profile,
                                        mode: _mode,
                                        child: (_camera != null &&
                                                _camera!.value.isInitialized)
                                            ? CameraPreview(_camera!)
                                            : _buildCalibrationTestCard(),
                                      ),
                                    ),
                                  ),
                                  if (_cameraFailed) ...[
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: const Color(0xFFBFDBFE),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.info_outline_rounded,
                                            size: 18,
                                            color: Color(0xFF2563EB),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'লাইভ ক্যামেরা পাওয়া যায়নি (ডেমো প্যালেট প্রদর্শিত হচ্ছে — অ্যান্ড্রয়েড ফোনে লাইভ ক্যামেরা চলবে)।',
                                              style: _tnr(
                                                size: 13,
                                                color: const Color(0xFF1E3A8A),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            const SizedBox(height: 18),

                            // 3. Personalized Adjustment Controls Panel
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFF8FAFC),
                                    Color(0xFFF5F3FF),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFDDD6FE),
                                  width: 1.4,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFF4F46E5),
                                              Color(0xFF7C3AED),
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(11),
                                        ),
                                        child: const Icon(
                                          Icons.tune_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'পার্সোনালাইজড কালার অ্যাডজাস্টমেন্ট',
                                          style: _tnr(
                                            size: 18,
                                            weight: FontWeight.bold,
                                            color: const Color(0xFF0F172A),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              sevColor.withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: sevColor.withValues(
                                                alpha: 0.45),
                                          ),
                                        ),
                                        child: Text(
                                          '${profile.cvdType.label} — $severityPct%',
                                          style: _tnr(
                                            size: 13,
                                            weight: FontWeight.bold,
                                            color: sevColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),

                                  _styledSliderCard(
                                    icon: Icons.auto_awesome_rounded,
                                    accent: const Color(0xFF2563EB),
                                    title: 'Correction Intensity',
                                    valueText:
                                        '${(prefs.intensitySlider * 100).round()}%',
                                    value: prefs.intensitySlider,
                                    min: 0.0,
                                    max: 1.0,
                                    onChanged: (v) =>
                                        appState.updateCustomPreferences(
                                      prefs.copyWith(intensitySlider: v),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  _styledSliderCard(
                                    icon: Icons.contrast_rounded,
                                    accent: const Color(0xFF7C3AED),
                                    title: 'Contrast Boost',
                                    valueText:
                                        '${prefs.contrastBoost.toStringAsFixed(2)}x',
                                    value: prefs.contrastBoost,
                                    min: 0.8,
                                    max: 1.6,
                                    onChanged: (v) =>
                                        appState.updateCustomPreferences(
                                      prefs.copyWith(contrastBoost: v),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  _styledSliderCard(
                                    icon: Icons.color_lens_rounded,
                                    accent: const Color(0xFF0F766E),
                                    title: 'Hue Shift',
                                    valueText: '${prefs.hueShift.round()}°',
                                    value: prefs.hueShift,
                                    min: -45.0,
                                    max: 45.0,
                                    onChanged: (v) =>
                                        appState.updateCustomPreferences(
                                      prefs.copyWith(hueShift: v),
                                    ),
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
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: selected ? LinearGradient(colors: gradient) : null,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: gradient.first.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : const Color(0xFF475569),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: _tnr(
                  size: 15,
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

  Widget _styledSliderCard({
    required IconData icon,
    required Color accent,
    required String title,
    required String valueText,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: _tnr(
                    size: 15.5,
                    weight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  valueText,
                  style: _tnr(
                    size: 14,
                    weight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accent,
              inactiveTrackColor: accent.withValues(alpha: 0.18),
              thumbColor: accent,
              overlayColor: accent.withValues(alpha: 0.15),
              trackHeight: 5,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalibrationTestCard() {
    return Container(
      color: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(child: _tile(Colors.red.shade700, 'Red / লাল')),
                Expanded(child: _tile(Colors.green.shade700, 'Green / সবুজ')),
                Expanded(child: _tile(Colors.amber.shade600, 'Yellow / হলুদ')),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _tile(Colors.blue.shade700, 'Blue / নীল')),
                Expanded(child: _tile(Colors.purple.shade700, 'Purple / বেগুনি')),
                Expanded(child: _tile(Colors.orange.shade700, 'Orange / কমলা')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(Color c, String t) {
    return Container(
      margin: const EdgeInsets.all(5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: c.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        t,
        textAlign: TextAlign.center,
        style: _tnr(
          size: 16,
          weight: FontWeight.bold,
          color: Colors.white,
        ).copyWith(
          shadows: const [Shadow(color: Colors.black45, blurRadius: 4)],
        ),
      ),
    );
  }
}