import 'dart:math' as math;
import 'package:flutter/material.dart';

class CalibrationWarningStep extends StatefulWidget {
  final VoidCallback onConfirmed;

  const CalibrationWarningStep({super.key, required this.onConfirmed});

  @override
  State<CalibrationWarningStep> createState() => _CalibrationWarningStepState();
}

class _CalibrationWarningStepState extends State<CalibrationWarningStep> {
  bool _brightnessChecked = false;
  bool _nightLightChecked = false;
  bool _lightingChecked = false;

  bool get _allReady =>
      _brightnessChecked && _nightLightChecked && _lightingChecked;

  int get _checkedCount =>
      (_brightnessChecked ? 1 : 0) +
      (_nightLightChecked ? 1 : 0) +
      (_lightingChecked ? 1 : 0);

  static const String _fontFamily = 'Times New Roman';
  static const List<String> _fontFallback = ['Times', 'Georgia', 'serif'];

  TextStyle _tnr({
    double? size,
    FontWeight? weight,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF0F7FF),
            Color(0xFFF8FAFC),
            Color(0xFFF5F3FF),
          ],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Colorful Header Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF1E3A8A),
                        Color(0xFF4F46E5),
                        Color(0xFF0F766E),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          size: 32,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'স্ক্রিন ক্যালিব্রেশন সতর্কতা (Screen Calibration)',
                              style: _tnr(
                                size: 20,
                                weight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'সঠিক ক্লিনিক্যাল ফলাফলের জন্য টেস্ট শুরুর আগে নিচের ৩টি শর্ত নিশ্চিত করুন:',
                              style: _tnr(
                                size: 14.5,
                                color: Colors.white.withValues(alpha: 0.92),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$_checkedCount / 3',
                          style: _tnr(
                            size: 16,
                            weight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 2. Three Colorful Calibration Cards with Visual Illustrations
                _CalibrationCheckCard(
                  checked: _brightnessChecked,
                  accentColor: const Color(0xFFD97706),
                  bgTint: const Color(0xFFFFFBEB),
                  title: 'ফোনের ব্রাইটনেস ৮০% বা তার বেশি রাখুন',
                  subtitle: 'Set screen brightness to 80% or higher',
                  visual: const _BrightnessVisual(),
                  titleStyle: _tnr(
                    size: 16.5,
                    weight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                  subtitleStyle: _tnr(
                    size: 13.5,
                    color: const Color(0xFF475569),
                  ),
                  onChanged: (v) => setState(() => _brightnessChecked = v),
                ),
                const SizedBox(height: 12),

                _CalibrationCheckCard(
                  checked: _nightLightChecked,
                  accentColor: const Color(0xFF7C3AED),
                  bgTint: const Color(0xFFF5F3FF),
                  title: 'Eye Comfort / Night Light / Reading Mode বন্ধ করুন',
                  subtitle:
                      'Disable blue-light filters to prevent color distortion',
                  visual: const _NightLightVisual(),
                  titleStyle: _tnr(
                    size: 16.5,
                    weight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                  subtitleStyle: _tnr(
                    size: 13.5,
                    color: const Color(0xFF475569),
                  ),
                  onChanged: (v) => setState(() => _nightLightChecked = v),
                ),
                const SizedBox(height: 12),

                _CalibrationCheckCard(
                  checked: _lightingChecked,
                  accentColor: const Color(0xFF0F766E),
                  bgTint: const Color(0xFFECFDF5),
                  title: 'স্ক্রিনে সরাসরি রোদ বা আলোর প্রতিফলন এড়িয়ে চলুন',
                  subtitle: 'Avoid direct glare on the display',
                  visual: const _GlareFreeVisual(),
                  titleStyle: _tnr(
                    size: 16.5,
                    weight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                  subtitleStyle: _tnr(
                    size: 13.5,
                    color: const Color(0xFF475569),
                  ),
                  onChanged: (v) => setState(() => _lightingChecked = v),
                ),

                const SizedBox(height: 22),

                // 3. Visual Guide for the Two Color Blind Tests
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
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
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.visibility_rounded,
                              color: Color(0xFF2563EB),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'টেস্টগুলো কীভাবে কাজ করবে? (Visual Test Guide)',
                              style: _tnr(
                                size: 17.5,
                                weight: FontWeight.bold,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 600;
                          final card1 = _TestPreviewCard(
                            badge: 'ধাপ ১ • Step 1',
                            badgeColor: const Color(0xFF2563EB),
                            title: 'Ishihara Plate Test',
                            description:
                                'রঙিন ডটের বৃত্তের ভেতর লুকানো সংখ্যাটি দেখে সঠিক উত্তর বেছে নিন।',
                            visual: const _IshiharaMiniPreview(),
                            titleStyle: _tnr(
                              size: 16,
                              weight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                            descStyle: _tnr(
                              size: 13.5,
                              color: const Color(0xFF475569),
                              height: 1.35,
                            ),
                            badgeStyle: _tnr(
                              size: 12,
                              weight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );

                          final card2 = _TestPreviewCard(
                            badge: 'ধাপ ২ • Step 2',
                            badgeColor: const Color(0xFF0F766E),
                            title: 'Farnsworth D-15 Test',
                            description:
                                'প্রথম রঙের সাথে মিল রেখে বাকি রঙিন ক্যাপগুলো ধারাবাহিকভাবে সাজান।',
                            visual: const _D15MiniPreview(),
                            titleStyle: _tnr(
                              size: 16,
                              weight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                            descStyle: _tnr(
                              size: 13.5,
                              color: const Color(0xFF475569),
                              height: 1.35,
                            ),
                            badgeStyle: _tnr(
                              size: 12,
                              weight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );

                          if (isWide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: card1),
                                const SizedBox(width: 14),
                                Expanded(child: card2),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              card1,
                              const SizedBox(height: 12),
                              card2,
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // 4. Colorful Start Button
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: _allReady
                        ? const LinearGradient(
                            colors: [
                              Color(0xFF1D4ED8),
                              Color(0xFF6D28D9),
                              Color(0xFF0F766E),
                            ],
                          )
                        : null,
                    color: _allReady ? null : const Color(0xFFCBD5E1),
                    boxShadow: _allReady
                        ? [
                            BoxShadow(
                              color: const Color(0xFF4F46E5)
                                  .withValues(alpha: 0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 7),
                            ),
                          ]
                        : null,
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _allReady ? widget.onConfirmed : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: Icon(
                      _allReady
                          ? Icons.play_circle_fill_rounded
                          : Icons.lock_outline_rounded,
                      color:
                          _allReady ? Colors.white : const Color(0xFF64748B),
                      size: 24,
                    ),
                    label: Text(
                      _allReady
                          ? 'Start Ishihara Plate Test (ধাপ ১/২)'
                          : 'উপরের ৩টি শর্ত টিক দিয়ে টেস্ট শুরু করুন ($_checkedCount/3)',
                      style: _tnr(
                        size: 16.5,
                        weight: FontWeight.bold,
                        color:
                            _allReady ? Colors.white : const Color(0xFF475569),
                      ),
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

/// Interactive colorful checklist card with custom visual illustration
class _CalibrationCheckCard extends StatelessWidget {
  final bool checked;
  final Color accentColor;
  final Color bgTint;
  final String title;
  final String subtitle;
  final Widget visual;
  final TextStyle titleStyle;
  final TextStyle subtitleStyle;
  final ValueChanged<bool> onChanged;

  const _CalibrationCheckCard({
    required this.checked,
    required this.accentColor,
    required this.bgTint,
    required this.title,
    required this.subtitle,
    required this.visual,
    required this.titleStyle,
    required this.subtitleStyle,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => onChanged(!checked),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: checked ? bgTint : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: checked ? accentColor : const Color(0xFFE2E8F0),
            width: checked ? 2 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: (checked ? accentColor : Colors.black)
                  .withValues(alpha: checked ? 0.14 : 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            visual,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: titleStyle),
                  const SizedBox(height: 4),
                  Text(subtitle, style: subtitleStyle),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Transform.scale(
              scale: 1.2,
              child: Checkbox(
                value: checked,
                activeColor: accentColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                onChanged: (v) => onChanged(v ?? false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Visual 1: Brightness 80%+ mini diagram (Overflow-safe)
class _BrightnessVisual extends StatelessWidget {
  const _BrightnessVisual();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF59E0B)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wb_sunny_rounded, color: Color(0xFFD97706), size: 22),
          const SizedBox(height: 5),
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.85,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFD97706),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '80%+',
            style: TextStyle(
              fontSize: 10.5,
              height: 1.0,
              fontWeight: FontWeight.bold,
              color: Color(0xFF92400E),
            ),
          ),
        ],
      ),
    );
  }
}

/// Visual 2: Night Light OFF vs True Color comparison
class _NightLightVisual extends StatelessWidget {
  const _NightLightVisual();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      height: 72,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF8B5CF6)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Row(
          children: [
            Expanded(
              child: Container(
                color: const Color(0xFFFDE68A),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bedtime_rounded,
                        size: 18, color: Color(0xFFB45309)),
                    SizedBox(height: 2),
                    Text(
                      '✕',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.0,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                color: const Color(0xFFDBEAFE),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.palette_rounded,
                        size: 18, color: Color(0xFF1D4ED8)),
                    SizedBox(height: 2),
                    Text(
                      '✓',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.0,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Visual 3: Glare-Free Screen diagram
class _GlareFreeVisual extends StatelessWidget {
  const _GlareFreeVisual();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      height: 72,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD1FAE5), Color(0xFFA7F3D0)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF10B981)),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.smartphone_rounded,
                  size: 23, color: Color(0xFF065F46)),
              SizedBox(width: 2),
              Icon(Icons.do_not_disturb_on_rounded,
                  size: 16, color: Color(0xFFDC2626)),
            ],
          ),
          SizedBox(height: 4),
          Text(
            'No Glare',
            style: TextStyle(
              fontSize: 10.5,
              height: 1.0,
              fontWeight: FontWeight.bold,
              color: Color(0xFF065F46),
            ),
          ),
        ],
      ),
    );
  }
}

/// Visual Test Preview Card
class _TestPreviewCard extends StatelessWidget {
  final String badge;
  final Color badgeColor;
  final String title;
  final String description;
  final Widget visual;
  final TextStyle titleStyle;
  final TextStyle descStyle;
  final TextStyle badgeStyle;

  const _TestPreviewCard({
    required this.badge,
    required this.badgeColor,
    required this.title,
    required this.description,
    required this.visual,
    required this.titleStyle,
    required this.descStyle,
    required this.badgeStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          visual,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(badge, style: badgeStyle),
                ),
                const SizedBox(height: 6),
                Text(title, style: titleStyle),
                const SizedBox(height: 4),
                Text(description, style: descStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom-painted Mini Ishihara Plate Visual ("12")
class _IshiharaMiniPreview extends StatelessWidget {
  const _IshiharaMiniPreview();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      height: 82,
      child: CustomPaint(
        painter: _MiniIshiharaPainter(),
      ),
    );
  }
}

class _MiniIshiharaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0xFFF1F5F9),
    );

    final bgColors = [
      const Color(0xFF4ADE80),
      const Color(0xFF22C55E),
      const Color(0xFF86EFAC),
      const Color(0xFF16A34A),
    ];

    final rnd = math.Random(42);
    for (int i = 0; i < 110; i++) {
      final angle = rnd.nextDouble() * 2 * math.pi;
      final dist = math.sqrt(rnd.nextDouble()) * (radius - 5);
      final dx = center.dx + dist * math.cos(angle);
      final dy = center.dy + dist * math.sin(angle);
      final dotR = 2.0 + rnd.nextDouble() * 2.8;
      canvas.drawCircle(
        Offset(dx, dy),
        dotR,
        Paint()..color = bgColors[i % bgColors.length],
      );
    }

    final textPainter = TextPainter(
      text: const TextSpan(
        text: '12',
        style: TextStyle(
          fontFamily: 'Times New Roman',
          fontSize: 30,
          fontWeight: FontWeight.w900,
          color: Color(0xFFEA580C),
          shadows: [
            Shadow(color: Colors.white, blurRadius: 4),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Mini Farnsworth D-15 Color Sequence Visual
class _D15MiniPreview extends StatelessWidget {
  const _D15MiniPreview();

  @override
  Widget build(BuildContext context) {
    const caps = [
      Color(0xFF2563EB),
      Color(0xFF06B6D4),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFFEC4899),
      Color(0xFF7C3AED),
    ];

    return Container(
      width: 82,
      height: 84,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 5,
            runSpacing: 5,
            alignment: WrapAlignment.center,
            children: [
              for (int i = 0; i < caps.length; i++)
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: caps[i],
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: caps[i].withValues(alpha: 0.4),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            '1 → 15',
            style: TextStyle(
              fontSize: 10.5,
              height: 1.0,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}