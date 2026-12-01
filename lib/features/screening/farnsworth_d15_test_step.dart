import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/color_engine/color_math.dart';
import '../../core/models/user_profile.dart';

class D15Result {
  final double totalErrorScore;
  final double confusionAngle;
  final double severityScore; // 0.0 - 1.0
  final CvdType detectedType;
  final List<int> orderedCapIds;

  const D15Result({
    required this.totalErrorScore,
    required this.confusionAngle,
    required this.severityScore,
    required this.detectedType,
    required this.orderedCapIds,
  });
}

class _D15Cap {
  final int id; // 0..15 around the Munsell Hue Circle
  final Color color;
  const _D15Cap(this.id, this.color);
}

class _D15Variant {
  final int variantId; // 1..50
  final int pilotIndex; // 0..15 starting hue anchor
  final int shuffleSeed;
  const _D15Variant(this.variantId, this.pilotIndex, this.shuffleSeed);
}

class FarnsworthD15TestStep extends StatefulWidget {
  final String ishiharaTendency;
  final ValueChanged<D15Result> onCompleted;

  const FarnsworthD15TestStep({
    super.key,
    required this.ishiharaTendency,
    required this.onCompleted,
  });

  @override
  State<FarnsworthD15TestStep> createState() => _FarnsworthD15TestStepState();
}

class _FarnsworthD15TestStepState extends State<FarnsworthD15TestStep> {
  static const String _fontFamily = 'Times New Roman';
  static const List<String> _fontFallback = ['Times', 'Georgia', 'serif'];

  // Complete 16-Cap Munsell-calibrated Farnsworth D-15 Hue Circle
  static const List<_D15Cap> _hueCircle = [
    _D15Cap(0, Color(0xFF3579A0)),
    _D15Cap(1, Color(0xFF3A8198)),
    _D15Cap(2, Color(0xFF3D888C)),
    _D15Cap(3, Color(0xFF428E7E)),
    _D15Cap(4, Color(0xFF4D916E)),
    _D15Cap(5, Color(0xFF60935E)),
    _D15Cap(6, Color(0xFF7B9150)),
    _D15Cap(7, Color(0xFF948A4B)),
    _D15Cap(8, Color(0xFFA98050)),
    _D15Cap(9, Color(0xFFB8745E)),
    _D15Cap(10, Color(0xFFBD6B70)),
    _D15Cap(11, Color(0xFFB76885)),
    _D15Cap(12, Color(0xFFA86C99)),
    _D15Cap(13, Color(0xFF9172A8)),
    _D15Cap(14, Color(0xFF7579B0)),
    _D15Cap(15, Color(0xFF567CAE)),
  ];

  // 50-Variant D-15 Test Storage Bank
  static final List<_D15Variant> _variantBank = List.generate(
    50,
    (i) => _D15Variant(i + 1, i % _hueCircle.length, 1009 + i * 7919),
  );

  late _D15Variant _activeVariant;
  late _D15Cap _pilotCap;
  late List<_D15Cap> _idealOrder;
  late List<_D15Cap> _remaining;
  final List<_D15Cap> _arranged = [];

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
  void initState() {
    super.initState();
    _loadRandomVariant();
  }

  void _loadRandomVariant() {
    final rng = math.Random();
    _activeVariant = _variantBank[rng.nextInt(_variantBank.length)];
    final startIdx = _activeVariant.pilotIndex;

    // Build ideal circular sequence starting at the selected Pilot cap
    _idealOrder = List.generate(
      _hueCircle.length,
      (offset) => _hueCircle[(startIdx + offset) % _hueCircle.length],
    );
    _pilotCap = _idealOrder.first;

    _arranged.clear();
    _remaining = _idealOrder.sublist(1)
      ..shuffle(math.Random(_activeVariant.shuffleSeed + rng.nextInt(500)));
    setState(() {});
  }

  void _pickCap(_D15Cap cap) {
    setState(() {
      _remaining.remove(cap);
      _arranged.add(cap);
    });
  }

  void _undoLast() {
    if (_arranged.isEmpty) return;
    setState(() {
      final last = _arranged.removeLast();
      _remaining.add(last);
    });
  }

  int _circularStepDistance(int a, int b) {
    final diff = (a - b).abs();
    return math.min(diff, _hueCircle.length - diff);
  }

  void _evaluateAndFinish() {
    final seq = [_pilotCap, ..._arranged];

    double totalDist = 0.0;
    double idealDist = 0.0;
    double sumDa2 = 0.0;
    double sumDb2 = 0.0;
    double sumDaDb = 0.0;

    for (int i = 0; i < _idealOrder.length - 1; i++) {
      final l1 = ColorMath.colorToLab(_idealOrder[i].color);
      final l2 = ColorMath.colorToLab(_idealOrder[i + 1].color);
      idealDist +=
          math.sqrt(math.pow(l2.a - l1.a, 2) + math.pow(l2.b - l1.b, 2));
    }

    int majorCrossings = 0;
    for (int i = 0; i < seq.length - 1; i++) {
      final l1 = ColorMath.colorToLab(seq[i].color);
      final l2 = ColorMath.colorToLab(seq[i + 1].color);
      final da = l2.a - l1.a;
      final db = l2.b - l1.b;
      final d = math.sqrt(da * da + db * db);
      totalDist += d;

      if (_circularStepDistance(seq[i + 1].id, seq[i].id) > 2) {
        majorCrossings++;
        sumDa2 += da * da;
        sumDb2 += db * db;
        sumDaDb += da * db;
      }
    }

    double angleDeg = 0.0;
    if (majorCrossings > 0) {
      angleDeg =
          0.5 * math.atan2(2 * sumDaDb, sumDa2 - sumDb2) * 180.0 / math.pi;
    }

    final tes = math.max(0.0, totalDist - idealDist);
    final cIndex = idealDist > 0 ? totalDist / idealDist : 1.0;

    double severity = ((cIndex - 1.15) / 2.2).clamp(0.0, 0.95);
    if (majorCrossings == 0 && widget.ishiharaTendency == 'Normal') {
      severity = 0.0;
    } else if (severity < 0.25 && widget.ishiharaTendency != 'Normal') {
      severity = 0.30;
    }

    CvdType type = CvdType.normal;
    if (severity >= 0.15) {
      if (angleDeg < -45 || angleDeg > 60) {
        type = CvdType.tritanopia;
      } else if (angleDeg > 2.5) {
        type = CvdType.protanopia;
      } else if (angleDeg < -2.5) {
        type = CvdType.deuteranopia;
      } else {
        if (widget.ishiharaTendency == 'Protan') {
          type = CvdType.protanopia;
        } else {
          type = CvdType.deuteranopia;
        }
      }
    }

    widget.onCompleted(
      D15Result(
        totalErrorScore: tes,
        confusionAngle: angleDeg,
        severityScore: severity,
        detectedType: type,
        orderedCapIds: _arranged.map((c) => c.id).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lastColor =
        _arranged.isEmpty ? _pilotCap.color : _arranged.last.color;
    final progress = _arranged.length / 15.0;
    final isComplete = _remaining.isEmpty;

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
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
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
                    // Top Spectrum Accent Bar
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
                      padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Smart Header Row
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF0F766E),
                                      Color(0xFF2563EB),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.palette_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Farnsworth D-15 Arrangement Test',
                                      style: _tnr(
                                        size: 21,
                                        weight: FontWeight.bold,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'সর্বশেষ সাজানো রঙের সাথে সবচেয়ে কাছাকাছি রঙের বক্সটি একের পর এক ট্যাপ করে সাজান (Variant #${_activeVariant.variantId}/50)',
                                      style: _tnr(
                                        size: 13.5,
                                        color: const Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: isComplete
                                      ? const Color(0xFFECFDF5)
                                      : const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isComplete
                                        ? const Color(0xFF6EE7B7)
                                        : const Color(0xFFBFDBFE),
                                  ),
                                ),
                                child: Text(
                                  '${_arranged.length} / 15',
                                  style: _tnr(
                                    size: 14.5,
                                    weight: FontWeight.bold,
                                    color: isComplete
                                        ? const Color(0xFF047857)
                                        : const Color(0xFF1D4ED8),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Gradient Progress Bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              height: 9,
                              color: const Color(0xFFE2E8F0),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: progress.clamp(0.03, 1.0),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF0F766E),
                                        Color(0xFF06B6D4),
                                        Color(0xFF2563EB),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // 2. Arranged Sequence Tray
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFCBD5E1),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.linear_scale_rounded,
                                      size: 18,
                                      color: Color(0xFF334155),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'সাজানো ক্রম (Reference → 15)',
                                      style: _tnr(
                                        size: 14.5,
                                        weight: FontWeight.bold,
                                        color: const Color(0xFF1E293B),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 7,
                                  runSpacing: 7,
                                  children: [
                                    _capChip(_pilotCap.color, 'REF', isRef: true),
                                    for (int i = 0; i < 15; i++)
                                      if (i < _arranged.length)
                                        _capChip(
                                          _arranged[i].color,
                                          '${i + 1}',
                                        )
                                      else
                                        _emptySlot('${i + 1}'),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // 3. Active Target Color Prompt + Undo Button
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFBFDBFE),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: lastColor,
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.2),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    isComplete
                                        ? 'সব ১৫টি রঙ সাজানো সম্পন্ন হয়েছে! নিচের বাটনে ক্লিক করে ফলাফল দেখুন।'
                                        : 'এই রঙটির সবচেয়ে কাছের রঙ নিচ থেকে বেছে নিন:',
                                    style: _tnr(
                                      size: 14.5,
                                      weight: FontWeight.w600,
                                      color: const Color(0xFF1E293B),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed:
                                      _arranged.isEmpty ? null : _undoLast,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF1D4ED8),
                                    side: const BorderSide(
                                      color: Color(0xFF93C5FD),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: const Icon(Icons.undo_rounded, size: 17),
                                  label: Text(
                                    'Undo',
                                    style: _tnr(
                                      size: 14,
                                      weight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // 4. Neutral Clinical Tray for Remaining Color Caps
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: isComplete
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: Color(0xFF10B981),
                                        size: 28,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'All 15 Color Caps Arranged!',
                                        style: _tnr(
                                          size: 16.5,
                                          weight: FontWeight.bold,
                                          color: const Color(0xFF065F46),
                                        ),
                                      ),
                                    ],
                                  )
                                : Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    alignment: WrapAlignment.center,
                                    children: _remaining.map((cap) {
                                      return InkWell(
                                        onTap: () => _pickCap(cap),
                                        borderRadius: BorderRadius.circular(14),
                                        child: Container(
                                          width: 58,
                                          height: 58,
                                          decoration: BoxDecoration(
                                            color: cap.color,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.18),
                                                blurRadius: 6,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                          ),

                          const SizedBox(height: 22),

                          // 5. Action Buttons (New Random Set + Gradient Submit)
                          Row(
                            children: [
                              OutlinedButton.icon(
                                onPressed: _loadRandomVariant,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF475569),
                                  side: const BorderSide(
                                    color: Color(0xFFCBD5E1),
                                    width: 1.5,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(Icons.shuffle_rounded),
                                label: Text(
                                  'New Random Set',
                                  style: _tnr(
                                    size: 15,
                                    weight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    gradient: isComplete
                                        ? const LinearGradient(
                                            colors: [
                                              Color(0xFF0F766E),
                                              Color(0xFF2563EB),
                                              Color(0xFF6D28D9),
                                            ],
                                          )
                                        : null,
                                    color: isComplete
                                        ? null
                                        : const Color(0xFFCBD5E1),
                                    boxShadow: isComplete
                                        ? [
                                            BoxShadow(
                                              color: const Color(0xFF2563EB)
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 14,
                                              offset: const Offset(0, 6),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: ElevatedButton.icon(
                                    onPressed:
                                        isComplete ? _evaluateAndFinish : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      disabledBackgroundColor:
                                          Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    icon: Icon(
                                      Icons.check_circle_outline_rounded,
                                      color: isComplete
                                          ? Colors.white
                                          : const Color(0xFF64748B),
                                    ),
                                    label: Text(
                                      'ফলাফল দেখুন ও প্রোফাইল তৈরি করুন',
                                      style: _tnr(
                                        size: 16,
                                        weight: FontWeight.bold,
                                        color: isComplete
                                            ? Colors.white
                                            : const Color(0xFF475569),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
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

  Widget _capChip(Color c, String label, {bool isRef = false}) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isRef ? const Color(0xFF0F172A) : Colors.white,
          width: isRef ? 2.5 : 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: _tnr(
          color: Colors.white,
          size: 11,
          weight: FontWeight.bold,
        ).copyWith(
          shadows: const [Shadow(color: Colors.black87, blurRadius: 3)],
        ),
      ),
    );
  }

  Widget _emptySlot(String label) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFCBD5E1),
          width: 1.2,
        ),
      ),
      child: Text(
        label,
        style: _tnr(
          color: const Color(0xFF94A3B8),
          size: 11.5,
          weight: FontWeight.w600,
        ),
      ),
    );
  }
}