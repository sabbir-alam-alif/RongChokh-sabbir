import 'dart:math' as math;
import 'package:flutter/material.dart';

class IshiharaResult {
  final int totalPlates;
  final int correctCount;
  final int protanHits;
  final int deutanHits;
  final String suspectedTendency; // Normal, Protan, Deutan, Red-Green

  const IshiharaResult({
    required this.totalPlates,
    required this.correctCount,
    required this.protanHits,
    required this.deutanHits,
    required this.suspectedTendency,
  });
}

class _PlateSpec {
  final int id;
  final String number;
  final String normalAnswer;
  final String? protanAnswer;
  final String? deutanAnswer;
  final List<Color> fgPalette;
  final List<Color> bgPalette;
  final List<String> options;
  final bool isControl;

  const _PlateSpec({
    required this.id,
    required this.number,
    required this.normalAnswer,
    this.protanAnswer,
    this.deutanAnswer,
    required this.fgPalette,
    required this.bgPalette,
    required this.options,
    this.isControl = false,
  });
}

class _SessionPlate {
  final _PlateSpec spec;
  final List<String> shuffledOptions;
  final int renderSeed;

  const _SessionPlate({
    required this.spec,
    required this.shuffledOptions,
    required this.renderSeed,
  });
}

class IshiharaTestStep extends StatefulWidget {
  final ValueChanged<IshiharaResult> onCompleted;

  const IshiharaTestStep({super.key, required this.onCompleted});

  @override
  State<IshiharaTestStep> createState() => _IshiharaTestStepState();
}

class _IshiharaTestStepState extends State<IshiharaTestStep> {
  static const String _fontFamily = 'Times New Roman';
  static const List<String> _fontFallback = ['Times', 'Georgia', 'serif'];
  static const int _questionsPerSession = 10;

  // Clinical Color Palettes
  static const _controlFg = [
    Color(0xFFE86A33),
    Color(0xFFF2854B),
    Color(0xFFD9532F),
  ];
  static const _controlBg = [
    Color(0xFF4A9B9F),
    Color(0xFF63B3B0),
    Color(0xFF3E848C),
  ];

  static const _rgRedFg = [
    Color(0xFFD95D48),
    Color(0xFFE67855),
    Color(0xFFC84B3C),
  ];
  static const _rgGreenBg = [
    Color(0xFF7B9E59),
    Color(0xFF93B368),
    Color(0xFF6B8A4E),
  ];

  static const _rgGreenFg = [
    Color(0xFF6B9E5B),
    Color(0xFF83B26C),
    Color(0xFF568A49),
  ];
  static const _rgOrangeBg = [
    Color(0xFFD47A53),
    Color(0xFFE09267),
    Color(0xFFC46845),
  ];

  static const _vanishFg = [
    Color(0xFFD65E46),
    Color(0xFFE57E58),
    Color(0xFFBF4E3B),
  ];
  static const _vanishBg = [
    Color(0xFF889E54),
    Color(0xFFA0B167),
    Color(0xFF738945),
  ];

  static const _diagPinkFg = [
    Color(0xFFC94F6D),
    Color(0xFFD96982),
    Color(0xFFB33E5D),
  ];
  static const _diagGrayBg = [
    Color(0xFF8C8C8C),
    Color(0xFFA6A6A6),
    Color(0xFF757575),
  ];

  // 50-Plate Clinical Storage Bank
  static const List<_PlateSpec> _plateBank = [
    // --- 5 Control Plates (1..5) ---
    _PlateSpec(id: 1, number: '12', normalAnswer: '12', fgPalette: _controlFg, bgPalette: _controlBg, options: ['12', '17', '21', 'কিছুই না'], isControl: true),
    _PlateSpec(id: 2, number: '15', normalAnswer: '15', fgPalette: _controlFg, bgPalette: _controlBg, options: ['15', '18', '51', 'কিছুই না'], isControl: true),
    _PlateSpec(id: 3, number: '24', normalAnswer: '24', fgPalette: _controlFg, bgPalette: _controlBg, options: ['24', '29', '42', 'কিছুই না'], isControl: true),
    _PlateSpec(id: 4, number: '38', normalAnswer: '38', fgPalette: _controlFg, bgPalette: _controlBg, options: ['38', '33', '83', 'কিছুই না'], isControl: true),
    _PlateSpec(id: 5, number: '57', normalAnswer: '57', fgPalette: _controlFg, bgPalette: _controlBg, options: ['57', '35', '75', 'কিছুই না'], isControl: true),

    // --- 15 Red-Green Screening Plates (6..20) ---
    _PlateSpec(id: 6, number: '8', normalAnswer: '8', protanAnswer: '3', deutanAnswer: '3', fgPalette: _rgRedFg, bgPalette: _rgGreenBg, options: ['8', '3', '6', 'কিছুই না']),
    _PlateSpec(id: 7, number: '6', normalAnswer: '6', protanAnswer: '5', deutanAnswer: '5', fgPalette: _rgGreenFg, bgPalette: _rgOrangeBg, options: ['6', '5', '9', 'কিছুই না']),
    _PlateSpec(id: 8, number: '29', normalAnswer: '29', protanAnswer: '70', deutanAnswer: '70', fgPalette: _rgRedFg, bgPalette: _rgGreenBg, options: ['29', '70', '20', 'কিছুই না']),
    _PlateSpec(id: 9, number: '57', normalAnswer: '57', protanAnswer: '35', deutanAnswer: '35', fgPalette: _rgGreenFg, bgPalette: _rgOrangeBg, options: ['57', '35', '51', 'কিছুই না']),
    _PlateSpec(id: 10, number: '5', normalAnswer: '5', protanAnswer: '2', deutanAnswer: '2', fgPalette: _rgRedFg, bgPalette: _rgGreenBg, options: ['5', '2', '8', 'কিছুই না']),
    _PlateSpec(id: 11, number: '3', normalAnswer: '3', protanAnswer: '5', deutanAnswer: '5', fgPalette: _rgGreenFg, bgPalette: _rgOrangeBg, options: ['3', '5', '8', 'কিছুই না']),
    _PlateSpec(id: 12, number: '15', normalAnswer: '15', protanAnswer: '17', deutanAnswer: '17', fgPalette: _rgRedFg, bgPalette: _rgGreenBg, options: ['15', '17', '13', 'কিছুই না']),
    _PlateSpec(id: 13, number: '74', normalAnswer: '74', protanAnswer: '21', deutanAnswer: '21', fgPalette: _rgGreenFg, bgPalette: _rgOrangeBg, options: ['74', '21', '71', 'কিছুই না']),
    _PlateSpec(id: 14, number: '2', normalAnswer: '2', protanAnswer: '7', deutanAnswer: '7', fgPalette: _rgRedFg, bgPalette: _rgGreenBg, options: ['2', '7', '5', 'কিছুই না']),
    _PlateSpec(id: 15, number: '45', normalAnswer: '45', protanAnswer: '48', deutanAnswer: '48', fgPalette: _rgGreenFg, bgPalette: _rgOrangeBg, options: ['45', '48', '15', 'কিছুই না']),
    _PlateSpec(id: 16, number: '7', normalAnswer: '7', protanAnswer: '1', deutanAnswer: '1', fgPalette: _rgRedFg, bgPalette: _rgGreenBg, options: ['7', '1', '4', 'কিছুই না']),
    _PlateSpec(id: 17, number: '16', normalAnswer: '16', protanAnswer: '18', deutanAnswer: '18', fgPalette: _rgGreenFg, bgPalette: _rgOrangeBg, options: ['16', '18', '10', 'কিছুই না']),
    _PlateSpec(id: 18, number: '73', normalAnswer: '73', protanAnswer: '78', deutanAnswer: '78', fgPalette: _rgRedFg, bgPalette: _rgGreenBg, options: ['73', '78', '13', 'কিছুই না']),
    _PlateSpec(id: 19, number: '9', normalAnswer: '9', protanAnswer: '4', deutanAnswer: '4', fgPalette: _rgGreenFg, bgPalette: _rgOrangeBg, options: ['9', '4', '6', 'কিছুই না']),
    _PlateSpec(id: 20, number: '97', normalAnswer: '97', protanAnswer: '87', deutanAnswer: '87', fgPalette: _rgRedFg, bgPalette: _rgGreenBg, options: ['97', '87', '91', 'কিছুই না']),

    // --- 15 Vanishing / Transformation Plates (21..35) ---
    _PlateSpec(id: 21, number: '18', normalAnswer: '18', protanAnswer: '13', deutanAnswer: '13', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['18', '13', '16', 'কিছুই না']),
    _PlateSpec(id: 22, number: '23', normalAnswer: '23', protanAnswer: '28', deutanAnswer: '28', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['23', '28', '25', 'কিছুই না']),
    _PlateSpec(id: 23, number: '31', normalAnswer: '31', protanAnswer: '81', deutanAnswer: '81', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['31', '81', '37', 'কিছুই না']),
    _PlateSpec(id: 24, number: '49', normalAnswer: '49', protanAnswer: '44', deutanAnswer: '44', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['49', '44', '19', 'কিছুই না']),
    _PlateSpec(id: 25, number: '52', normalAnswer: '52', protanAnswer: '57', deutanAnswer: '57', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['52', '57', '32', 'কিছুই না']),
    _PlateSpec(id: 26, number: '64', normalAnswer: '64', protanAnswer: '61', deutanAnswer: '61', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['64', '61', '84', 'কিছুই না']),
    _PlateSpec(id: 27, number: '68', normalAnswer: '68', protanAnswer: '63', deutanAnswer: '63', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['68', '63', '88', 'কিছুই না']),
    _PlateSpec(id: 28, number: '71', normalAnswer: '71', protanAnswer: '11', deutanAnswer: '11', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['71', '11', '77', 'কিছুই না']),
    _PlateSpec(id: 29, number: '82', normalAnswer: '82', protanAnswer: '32', deutanAnswer: '32', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['82', '32', '85', 'কিছুই না']),
    _PlateSpec(id: 30, number: '86', normalAnswer: '86', protanAnswer: '36', deutanAnswer: '36', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['86', '36', '89', 'কিছুই না']),
    _PlateSpec(id: 31, number: '91', normalAnswer: '91', protanAnswer: '41', deutanAnswer: '41', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['91', '41', '97', 'কিছুই না']),
    _PlateSpec(id: 32, number: '94', normalAnswer: '94', protanAnswer: '44', deutanAnswer: '44', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['94', '44', '91', 'কিছুই না']),
    _PlateSpec(id: 33, number: '14', normalAnswer: '14', protanAnswer: '11', deutanAnswer: '11', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['14', '11', '74', 'কিছুই না']),
    _PlateSpec(id: 34, number: '27', normalAnswer: '27', protanAnswer: '21', deutanAnswer: '21', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['27', '21', '77', 'কিছুই না']),
    _PlateSpec(id: 35, number: '39', normalAnswer: '39', protanAnswer: '34', deutanAnswer: '34', fgPalette: _vanishFg, bgPalette: _vanishBg, options: ['39', '34', '89', 'কিছুই না']),

    // --- 15 Protan vs Deutan Diagnostic Plates (36..50) ---
    _PlateSpec(id: 36, number: '26', normalAnswer: '26', protanAnswer: '6', deutanAnswer: '2', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['26', '6', '2', 'কিছুই না']),
    _PlateSpec(id: 37, number: '42', normalAnswer: '42', protanAnswer: '2', deutanAnswer: '4', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['42', '2', '4', 'কিছুই না']),
    _PlateSpec(id: 38, number: '35', normalAnswer: '35', protanAnswer: '5', deutanAnswer: '3', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['35', '5', '3', 'কিছুই না']),
    _PlateSpec(id: 39, number: '96', normalAnswer: '96', protanAnswer: '6', deutanAnswer: '9', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['96', '6', '9', 'কিছুই না']),
    _PlateSpec(id: 40, number: '48', normalAnswer: '48', protanAnswer: '8', deutanAnswer: '4', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['48', '8', '4', 'কিছুই না']),
    _PlateSpec(id: 41, number: '53', normalAnswer: '53', protanAnswer: '3', deutanAnswer: '5', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['53', '3', '5', 'কিছুই না']),
    _PlateSpec(id: 42, number: '62', normalAnswer: '62', protanAnswer: '2', deutanAnswer: '6', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['62', '2', '6', 'কিছুই না']),
    _PlateSpec(id: 43, number: '75', normalAnswer: '75', protanAnswer: '5', deutanAnswer: '7', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['75', '5', '7', 'কিছুই না']),
    _PlateSpec(id: 44, number: '84', normalAnswer: '84', protanAnswer: '4', deutanAnswer: '8', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['84', '4', '8', 'কিছুই না']),
    _PlateSpec(id: 45, number: '92', normalAnswer: '92', protanAnswer: '2', deutanAnswer: '9', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['92', '2', '9', 'কিছুই না']),
    _PlateSpec(id: 46, number: '19', normalAnswer: '19', protanAnswer: '9', deutanAnswer: '1', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['19', '9', '1', 'কিছুই না']),
    _PlateSpec(id: 47, number: '28', normalAnswer: '28', protanAnswer: '8', deutanAnswer: '2', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['28', '8', '2', 'কিছুই না']),
    _PlateSpec(id: 48, number: '36', normalAnswer: '36', protanAnswer: '6', deutanAnswer: '3', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['36', '6', '3', 'কিছুই না']),
    _PlateSpec(id: 49, number: '47', normalAnswer: '47', protanAnswer: '7', deutanAnswer: '4', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['47', '7', '4', 'কিছুই না']),
    _PlateSpec(id: 50, number: '59', normalAnswer: '59', protanAnswer: '9', deutanAnswer: '5', fgPalette: _diagPinkFg, bgPalette: _diagGrayBg, options: ['59', '9', '5', 'কিছুই না']),
  ];

  late List<_SessionPlate> _sessionPlates;
  int _index = 0;
  int _correct = 0;
  int _protanHits = 0;
  int _deutanHits = 0;

  @override
  void initState() {
    super.initState();
    _generateRandomSession();
  }

  /// Picks 10 random plates from the 50-plate bank (1 control + 9 diagnostic)
  void _generateRandomSession() {
    final rng = math.Random();
    final controls = _plateBank.where((p) => p.isControl).toList()..shuffle(rng);
    final diagnostics = _plateBank.where((p) => !p.isControl).toList()
      ..shuffle(rng);

    final selected = <_PlateSpec>[
      controls.first,
      ...diagnostics.take(_questionsPerSession - 1),
    ];

    _sessionPlates = selected.map((spec) {
      // Shuffle numeric options while keeping 'কিছুই না' as the 4th option
      final numericOpts = spec.options.where((o) => o != 'কিছুই না').toList()
        ..shuffle(rng);
      final finalOpts = [...numericOpts, 'কিছুই না'];
      return _SessionPlate(
        spec: spec,
        shuffledOptions: finalOpts,
        renderSeed: rng.nextInt(999999) + 1,
      );
    }).toList();
  }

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

  void _selectAnswer(String answer) {
    final plate = _sessionPlates[_index].spec;
    if (answer == plate.normalAnswer) {
      _correct++;
    } else if (!plate.isControl) {
      if (answer == plate.protanAnswer && answer != plate.deutanAnswer) {
        _protanHits += 2;
      } else if (answer == plate.deutanAnswer && answer != plate.protanAnswer) {
        _deutanHits += 2;
      } else {
        _protanHits += 1;
        _deutanHits += 1;
      }
    }

    if (_index + 1 < _sessionPlates.length) {
      setState(() => _index++);
    } else {
      String tendency = 'Normal';
      if (_correct < _sessionPlates.length - 1) {
        if (_protanHits > _deutanHits) {
          tendency = 'Protan';
        } else if (_deutanHits > _protanHits) {
          tendency = 'Deutan';
        } else {
          tendency = 'Red-Green';
        }
      }
      widget.onCompleted(
        IshiharaResult(
          totalPlates: _sessionPlates.length,
          correctCount: _correct,
          protanHits: _protanHits,
          deutanHits: _deutanHits,
          suspectedTendency: tendency,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _sessionPlates[_index];
    final plate = current.spec;
    final progress = (_index + 1) / _sessionPlates.length;
    const optionColors = [
      Color(0xFF2563EB), // Blue
      Color(0xFF7C3AED), // Violet
      Color(0xFF0F766E), // Teal
      Color(0xFFD97706), // Amber
    ];
    const optionTags = ['A', 'B', 'C', 'D'];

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
            constraints: const BoxConstraints(maxWidth: 680),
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
                          // Smart Header & Step Badge
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF2563EB),
                                      Color(0xFF7C3AED),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.remove_red_eye_rounded,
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
                                      'Ishihara Plate Test',
                                      style: _tnr(
                                        size: 21,
                                        weight: FontWeight.bold,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'বৃত্তের ভেতরে কোন সংখ্যাটি দেখতে পাচ্ছেন তা নির্বাচন করুন (Bank ID #${plate.id}/50)',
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
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFBFDBFE),
                                  ),
                                ),
                                child: Text(
                                  'Plate ${_index + 1} / ${_sessionPlates.length}',
                                  style: _tnr(
                                    size: 14,
                                    weight: FontWeight.bold,
                                    color: const Color(0xFF1D4ED8),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Sleek Gradient Progress Bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              height: 9,
                              color: const Color(0xFFE2E8F0),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: progress,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF2563EB),
                                        Color(0xFF06B6D4),
                                        Color(0xFF10B981),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Clinical Neutral Viewing Stage for Ishihara Plate
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF1E3A8A)
                                        .withValues(alpha: 0.12),
                                    blurRadius: 22,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: SizedBox(
                                width: 250,
                                height: 250,
                                child: CustomPaint(
                                  painter: _IshiharaPlatePainter(
                                    seed: current.renderSeed,
                                    digitText: plate.number,
                                    fgPalette: plate.fgPalette,
                                    bgPalette: plate.bgPalette,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Smart Compact 2x2 Answer Option Cards
                          GridView.builder(
                            itemCount: current.shuffledOptions.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              mainAxisExtent: 64,
                            ),
                            itemBuilder: (context, i) {
                              final opt = current.shuffledOptions[i];
                              final accent = optionColors[i % optionColors.length];
                              final tag = optionTags[i % optionTags.length];
                              return Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  onTap: () => _selectAnswer(opt),
                                  borderRadius: BorderRadius.circular(16),
                                  splashColor: accent.withValues(alpha: 0.18),
                                  hoverColor: accent.withValues(alpha: 0.06),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: accent.withValues(alpha: 0.45),
                                        width: 1.6,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: accent.withValues(alpha: 0.08),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 34,
                                          height: 34,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: accent,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            tag,
                                            style: _tnr(
                                              size: 15,
                                              weight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Text(
                                            opt,
                                            style: _tnr(
                                              size: 20,
                                              weight: FontWeight.bold,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          size: 15,
                                          color: accent.withValues(alpha: 0.7),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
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
}

/// Deterministic 5x7 dot-matrix digit mask rendered as Ishihara packed circles
class _IshiharaPlatePainter extends CustomPainter {
  final int seed;
  final String digitText;
  final List<Color> fgPalette;
  final List<Color> bgPalette;

  _IshiharaPlatePainter({
    required this.seed,
    required this.digitText,
    required this.fgPalette,
    required this.bgPalette,
  });

  static const Map<String, List<String>> _glyphs = {
    '0': ['01110', '10001', '10001', '10001', '10001', '10001', '01110'],
    '1': ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
    '2': ['01110', '10001', '00001', '00110', '01000', '10000', '11111'],
    '3': ['11110', '00001', '00001', '01110', '00001', '00001', '11110'],
    '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'],
    '5': ['11111', '10000', '11110', '00001', '00001', '10001', '01110'],
    '6': ['01110', '10000', '11110', '10001', '10001', '10001', '01110'],
    '7': ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
    '8': ['01110', '10001', '10001', '01110', '10001', '10001', '01110'],
    '9': ['01110', '10001', '10001', '01111', '00001', '00001', '01110'],
  };

  bool _isPointInsideText(double nx, double ny) {
    final chars = digitText.split('');
    final totalCols = chars.length * 5 + (chars.length - 1);
    const totalRows = 7;

    final gx = ((nx + 0.62) / 1.24 * totalCols).floor();
    final gy = ((ny + 0.56) / 1.12 * totalRows).floor();

    if (gx < 0 || gx >= totalCols || gy < 0 || gy >= totalRows) return false;
    final charIdx = gx ~/ 6;
    final colInChar = gx % 6;
    if (colInChar == 5 || charIdx >= chars.length) return false;

    final glyph = _glyphs[chars[charIdx]];
    if (glyph == null) return false;
    return glyph[gy][colInChar] == '1';
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(seed);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0xFFF3F3EE),
    );

    final circles = <List<double>>[];
    for (int attempt = 0; attempt < 2600 && circles.length < 480; attempt++) {
      final angle = rng.nextDouble() * math.pi * 2;
      final dist = math.sqrt(rng.nextDouble()) * (radius - 10);
      final x = center.dx + math.cos(angle) * dist;
      final y = center.dy + math.sin(angle) * dist;
      final r = 4.2 + rng.nextDouble() * 5.8;

      bool overlaps = false;
      for (final c in circles) {
        final dx = x - c[0];
        final dy = y - c[1];
        final minDist = r + c[2] + 1.4;
        if (dx * dx + dy * dy < minDist * minDist) {
          overlaps = true;
          break;
        }
      }
      if (!overlaps) {
        circles.add([x, y, r]);
        final nx = (x - center.dx) / radius;
        final ny = (y - center.dy) / radius;
        final isFg = _isPointInsideText(nx, ny);
        final palette = isFg ? fgPalette : bgPalette;
        final color = palette[rng.nextInt(palette.length)];
        canvas.drawCircle(Offset(x, y), r, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _IshiharaPlatePainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.digitText != digitText;
}