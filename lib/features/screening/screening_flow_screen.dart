import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/color_engine/color_math.dart';
import '../../core/models/user_profile.dart';
import '../../core/services/app_state.dart';
import 'calibration_warning_step.dart';
import 'farnsworth_d15_test_step.dart';
import 'ishihara_test_step.dart';

class ScreeningFlowScreen extends StatefulWidget {
  const ScreeningFlowScreen({super.key});

  @override
  State<ScreeningFlowScreen> createState() => _ScreeningFlowScreenState();
}

class _ScreeningFlowScreenState extends State<ScreeningFlowScreen> {
  int _step = 0; // 0: Calibration, 1: Ishihara, 2: D-15, 3: Result Summary
  IshiharaResult? _ishihara;
  D15Result? _d15;

  static const String _fontFamily = 'Times New Roman';
  static const List<String> _fontFallback = ['Times', 'Georgia', 'serif'];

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
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A), // Single solid color
        foregroundColor: Colors.white,
        elevation: 2,
        title: const Text(
          'Authorized Color Blind Screening',
          style: TextStyle(
            fontFamily: _fontFamily,
            fontFamilyFallback: _fontFallback,
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.3,
          ),
        ),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: ElevatedButton.icon(
                onPressed: () => context.read<AppState>().logout(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    fontFamilyFallback: _fontFallback,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _buildStepBody(context),
    );
  }

  Widget _buildStepBody(BuildContext context) {
    switch (_step) {
      case 0:
        return CalibrationWarningStep(
          onConfirmed: () => setState(() => _step = 1),
        );
      case 1:
        return IshiharaTestStep(
          onCompleted: (res) {
            setState(() {
              _ishihara = res;
              _step = 2;
            });
          },
        );
      case 2:
        return FarnsworthD15TestStep(
          ishiharaTendency: _ishihara?.suspectedTendency ?? 'Normal',
          onCompleted: (res) {
            setState(() {
              _d15 = res;
              _step = 3;
            });
          },
        );
      default:
        return _buildResultSummary(context);
    }
  }

  Color _severityColor(int pct) {
    if (pct < 20) return const Color(0xFF10B981); // Normal / Emerald
    if (pct < 50) return const Color(0xFFF59E0B); // Mild / Amber
    if (pct < 75) return const Color(0xFFEA580C); // Moderate / Orange
    return const Color(0xFFDC2626); // Severe / Crimson
  }

  String _severityLabel(int pct) {
    if (pct < 20) return 'Normal Vision';
    if (pct < 50) return 'Mild Deficiency';
    if (pct < 75) return 'Moderate Deficiency';
    return 'Severe Deficiency';
  }

  Widget _buildResultSummary(BuildContext context) {
    final d15 = _d15!;
    final ish = _ishihara!;
    final pct = (d15.severityScore * 100).round();
    final sevColor = _severityColor(pct);
    final matrix = ColorMath.generateDaltonizationMatrix(
      d15.detectedType,
      d15.severityScore,
    );
    const channelLabels = ['R', 'G', 'B'];
    const channelColors = [
      Color(0xFFEF4444),
      Color(0xFF22C55E),
      Color(0xFF3B82F6),
    ];

    return Container(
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
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 32,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top Signature Spectrum Accent Bar
                    Container(
                      height: 7,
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
                      padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Report Header Banner
                          Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF1D4ED8),
                                      Color(0xFF7C3AED),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4F46E5)
                                          .withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.verified_user_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ক্লিনিক্যাল স্ক্রিনিং রিপোর্ট',
                                      style: _tnr(
                                        size: 23,
                                        weight: FontWeight.bold,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Authorized Color Vision Diagnostic Summary',
                                      style: _tnr(
                                        size: 13.5,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: sevColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: sevColor.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Text(
                                  d15.detectedType.label,
                                  style: _tnr(
                                    size: 14.5,
                                    weight: FontWeight.bold,
                                    color: sevColor,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // 2. Highlighted Diagnosis & Severity Bar Card
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  sevColor.withValues(alpha: 0.08),
                                  const Color(0xFFF8FAFC),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: sevColor.withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'শনাক্তকৃত ধরন (CVD Type): ${d15.detectedType.label}',
                                            style: _tnr(
                                              size: 17.5,
                                              weight: FontWeight.bold,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            d15.detectedType.banglaDescription,
                                            style: _tnr(
                                              size: 14.5,
                                              color: const Color(0xFF334155),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '$pct%',
                                          style: _tnr(
                                            size: 28,
                                            weight: FontWeight.bold,
                                            color: sevColor,
                                          ),
                                        ),
                                        Text(
                                          _severityLabel(pct),
                                          style: _tnr(
                                            size: 12.5,
                                            weight: FontWeight.bold,
                                            color: sevColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    height: 10,
                                    color: const Color(0xFFE2E8F0),
                                    child: FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: (pct / 100).clamp(0.03, 1.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              sevColor.withValues(alpha: 0.75),
                                              sevColor,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // 3. Three Colorful Clinical Metric Cards
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isWide = constraints.maxWidth >= 560;
                              final m1 = _metricCard(
                                icon: Icons.remove_red_eye_rounded,
                                accent: const Color(0xFF2563EB),
                                bgTint: const Color(0xFFEFF6FF),
                                label: 'Ishihara স্কোর',
                                value: '${ish.correctCount} / ${ish.totalPlates}',
                                sub: 'Tendency: ${ish.suspectedTendency}',
                              );
                              final m2 = _metricCard(
                                icon: Icons.analytics_rounded,
                                accent: const Color(0xFF7C3AED),
                                bgTint: const Color(0xFFF5F3FF),
                                label: 'D-15 Error Score (TES)',
                                value: d15.totalErrorScore.toStringAsFixed(1),
                                sub: 'CIE Lab Distance',
                              );
                              final m3 = _metricCard(
                                icon: Icons.explore_rounded,
                                accent: const Color(0xFF0F766E),
                                bgTint: const Color(0xFFECFDF5),
                                label: 'Confusion Angle',
                                value: '${d15.confusionAngle.toStringAsFixed(1)}°',
                                sub: 'Vingrys-King-Smith',
                              );

                              if (isWide) {
                                return Row(
                                  children: [
                                    Expanded(child: m1),
                                    const SizedBox(width: 12),
                                    Expanded(child: m2),
                                    const SizedBox(width: 12),
                                    Expanded(child: m3),
                                  ],
                                );
                              }
                              return Column(
                                children: [
                                  m1,
                                  const SizedBox(height: 10),
                                  m2,
                                  const SizedBox(height: 10),
                                  m3,
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 18),

                          // 4. Sleek Dark Card for 3x3 Daltonization Matrix
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF0F172A),
                                  Color(0xFF1E293B),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFF334155),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.16),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(7),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF38BDF8)
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.grid_on_rounded,
                                        color: Color(0xFF38BDF8),
                                        size: 19,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'অটো-জেনারেটেড 3×3 Daltonization Matrix',
                                        style: _tnr(
                                          size: 16,
                                          weight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF10B981)
                                            .withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        'GLSL Ready',
                                        style: _tnr(
                                          size: 11.5,
                                          weight: FontWeight.bold,
                                          color: const Color(0xFF34D399),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                for (int r = 0; r < matrix.length; r++)
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 26,
                                          height: 26,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: channelColors[r]
                                                .withValues(alpha: 0.22),
                                            borderRadius:
                                                BorderRadius.circular(7),
                                            border: Border.all(
                                              color: channelColors[r],
                                            ),
                                          ),
                                          child: Text(
                                            channelLabels[r],
                                            style: TextStyle(
                                              color: channelColors[r],
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            '[  ${matrix[r].map((v) => v.toStringAsFixed(2).padLeft(6)).join(" ,  ")}  ]',
                                            style: const TextStyle(
                                              fontFamily: 'monospace',
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFFE2E8F0),
                                              letterSpacing: 0.6,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // 5. Vibrant Gradient Launch Button
                          DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF1D4ED8),
                                  Color(0xFF6D28D9),
                                  Color(0xFF0F766E),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF4F46E5)
                                      .withValues(alpha: 0.35),
                                  blurRadius: 16,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await context
                                    .read<AppState>()
                                    .completeScreening(
                                      cvdType: d15.detectedType,
                                      severityScore: d15.severityScore,
                                    );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 17),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(
                                Icons.rocket_launch_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              label: Text(
                                'Save Profile & Launch RongChokh Features',
                                style: _tnr(
                                  size: 16.5,
                                  weight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.3,
                                ),
                              ),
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
    );
  }

  Widget _metricCard({
    required IconData icon,
    required Color accent,
    required Color bgTint,
    required String label,
    required String value,
    required String sub,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: accent),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: _tnr(
                    size: 13.5,
                    weight: FontWeight.bold,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: _tnr(
              size: 22,
              weight: FontWeight.bold,
              color: accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: _tnr(
              size: 12.5,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}