import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/user_profile.dart';

class LabColor {
  final double l;
  final double a;
  final double b;
  const LabColor(this.l, this.a, this.b);
}

class NamedColor {
  final String nameEn;
  final String nameBn;
  final Color color;
  final String iecBand; // For electronic resistor matching if applicable

  const NamedColor(this.nameEn, this.nameBn, this.color, {this.iecBand = ''});
}

class ColorMatchResult {
  final NamedColor match;
  final double deltaE;
  final double confidence; // 0.0 - 1.0
  final Color sampledColor;
  final Color balancedColor;

  const ColorMatchResult({
    required this.match,
    required this.deltaE,
    required this.confidence,
    required this.sampledColor,
    required this.balancedColor,
  });
}

class ColorMath {
  static double _srgbToLinear(double c) {
    return c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  /// Convert RGB (0-255) to CIE L*a*b* (D65 illuminant)
  static LabColor rgbToLab(int r, int g, int b) {
    final lr = _srgbToLinear(r / 255.0);
    final lg = _srgbToLinear(g / 255.0);
    final lb = _srgbToLinear(b / 255.0);

    final x = (lr * 0.4124564 + lg * 0.3575761 + lb * 0.1804375) / 0.95047;
    final y = (lr * 0.2126729 + lg * 0.7151522 + lb * 0.0721750) / 1.00000;
    final z = (lr * 0.0193339 + lg * 0.1191920 + lb * 0.9503041) / 1.08883;

    double f(double t) =>
        t > 0.008856 ? math.pow(t, 1.0 / 3.0).toDouble() : (7.787 * t) + (16.0 / 116.0);

    final fx = f(x);
    final fy = f(y);
    final fz = f(z);

    return LabColor(
      (116.0 * fy) - 16.0,
      500.0 * (fx - fy),
      200.0 * (fy - fz),
    );
  }

  static LabColor colorToLab(Color c) => rgbToLab(c.red, c.green, c.blue);

  /// Complete CIEDE2000 (Delta E 00) perceptual color difference
  static double ciede2000(LabColor c1, LabColor c2) {
    final c1Star = math.sqrt(c1.a * c1.a + c1.b * c1.b);
    final c2Star = math.sqrt(c2.a * c2.a + c2.b * c2.b);
    final cBar = (c1Star + c2Star) / 2.0;
    final cBar7 = math.pow(cBar, 7).toDouble();
    final g = 0.5 * (1.0 - math.sqrt(cBar7 / (cBar7 + math.pow(25.0, 7))));

    final a1p = (1.0 + g) * c1.a;
    final a2p = (1.0 + g) * c2.a;
    final c1p = math.sqrt(a1p * a1p + c1.b * c1.b);
    final c2p = math.sqrt(a2p * a2p + c2.b * c2.b);

    double hp(double b, double ap) {
      if (b == 0 && ap == 0) return 0.0;
      double deg = math.atan2(b, ap) * 180.0 / math.pi;
      return deg < 0 ? deg + 360.0 : deg;
    }

    final h1p = hp(c1.b, a1p);
    final h2p = hp(c2.b, a2p);

    final dLp = c2.l - c1.l;
    final dCp = c2p - c1p;

    double dhp;
    if (c1p * c2p == 0) {
      dhp = 0;
    } else if ((h2p - h1p).abs() <= 180.0) {
      dhp = h2p - h1p;
    } else if (h2p - h1p > 180.0) {
      dhp = (h2p - h1p) - 360.0;
    } else {
      dhp = (h2p - h1p) + 360.0;
    }

    final dHp = 2.0 * math.sqrt(c1p * c2p) * math.sin((dhp / 2.0) * math.pi / 180.0);

    final lBarp = (c1.l + c2.l) / 2.0;
    final cBarp = (c1p + c2p) / 2.0;

    double hBarp;
    if (c1p * c2p == 0) {
      hBarp = h1p + h2p;
    } else if ((h1p - h2p).abs() <= 180.0) {
      hBarp = (h1p + h2p) / 2.0;
    } else if (h1p + h2p < 360.0) {
      hBarp = (h1p + h2p + 360.0) / 2.0;
    } else {
      hBarp = (h1p + h2p - 360.0) / 2.0;
    }

    final t = 1.0 -
        0.17 * math.cos((hBarp - 30.0) * math.pi / 180.0) +
        0.24 * math.cos((2.0 * hBarp) * math.pi / 180.0) +
        0.32 * math.cos((3.0 * hBarp + 6.0) * math.pi / 180.0) -
        0.20 * math.cos((4.0 * hBarp - 63.0) * math.pi / 180.0);

    final dTheta = 30.0 * math.exp(-math.pow((hBarp - 275.0) / 25.0, 2));
    final cBarp7 = math.pow(cBarp, 7).toDouble();
    final rc = 2.0 * math.sqrt(cBarp7 / (cBarp7 + math.pow(25.0, 7)));
    final l50 = (lBarp - 50.0) * (lBarp - 50.0);
    final sl = 1.0 + (0.015 * l50) / math.sqrt(20.0 + l50);
    final sc = 1.0 + 0.045 * cBarp;
    final sh = 1.0 + 0.015 * cBarp * t;
    final rt = -math.sin((2.0 * dTheta) * math.pi / 180.0) * rc;

    final termL = dLp / sl;
    final termC = dCp / sc;
    final termH = dHp / sh;

    return math.sqrt(
      termL * termL + termC * termC + termH * termH + rt * termC * termH,
    );
  }

  /// Shades of Gray Color Constancy (Minkowski norm p=6) on sampled RGB list
  static Color shadesOfGrayBalance(List<Color> patchPixels, Color target) {
    if (patchPixels.isEmpty) return target;
    const p = 6.0;
    double sumR = 0, sumG = 0, sumB = 0;
    for (final c in patchPixels) {
      sumR += math.pow(c.red / 255.0, p).toDouble();
      sumG += math.pow(c.green / 255.0, p).toDouble();
      sumB += math.pow(c.blue / 255.0, p).toDouble();
    }
    final n = patchPixels.length.toDouble();
    final eR = math.pow(sumR / n, 1.0 / p).toDouble().clamp(0.05, 1.0);
    final eG = math.pow(sumG / n, 1.0 / p).toDouble().clamp(0.05, 1.0);
    final eB = math.pow(sumB / n, 1.0 / p).toDouble().clamp(0.05, 1.0);
    final avg = (eR + eG + eB) / 3.0;

    // Gentle illuminant correction (35% blend so saturated colors aren't washed out)
    final gR = 1.0 + 0.35 * ((avg / eR) - 1.0);
    final gG = 1.0 + 0.35 * ((avg / eG) - 1.0);
    final gB = 1.0 + 0.35 * ((avg / eB) - 1.0);

    return Color.fromARGB(
      255,
      (target.red * gR).round().clamp(0, 255),
      (target.green * gG).round().clamp(0, 255),
      (target.blue * gB).round().clamp(0, 255),
    );
  }

  /// Machado (2009) Physiological CVD Simulation Matrix (3x3) interpolated by severity
  static List<List<double>> machadoSimulationMatrix(CvdType type, double severity) {
    final s = severity.clamp(0.0, 1.0);
    List<List<double>> full;
    switch (type) {
      case CvdType.protanopia:
        full = [
          [0.152286, 1.052583, -0.204868],
          [0.114503, 0.786281, 0.099216],
          [-0.003882, -0.048116, 1.051998],
        ];
        break;
      case CvdType.deuteranopia:
        full = [
          [0.367322, 0.860646, -0.227968],
          [0.280085, 0.672501, 0.047413],
          [-0.011820, 0.042940, 0.968881],
        ];
        break;
      case CvdType.tritanopia:
        full = [
          [1.255528, -0.076749, -0.178779],
          [-0.078411, 0.930809, 0.147602],
          [0.004733, 0.691367, 0.303900],
        ];
        break;
      case CvdType.normal:
        return [
          [1.0, 0.0, 0.0],
          [0.0, 1.0, 0.0],
          [0.0, 0.0, 1.0],
        ];
    }

    return List.generate(3, (r) {
      return List.generate(3, (c) {
        final id = r == c ? 1.0 : 0.0;
        return double.parse((id + (full[r][c] - id) * s).toStringAsFixed(4));
      });
    });
  }

  /// Generate personalized 3x3 Daltonization Correction Matrix from CVD type & severity
  static List<List<double>> generateDaltonizationMatrix(CvdType type, double severity) {
    final s = severity.clamp(0.0, 1.0);
    if (type == CvdType.normal || s < 0.05) {
      return [
        [1.0, 0.0, 0.0],
        [0.0, 1.0, 0.0],
        [0.0, 0.0, 1.0],
      ];
    }

    final sim = machadoSimulationMatrix(type, s);
    // Error matrix E = I - Sim
    final e = List.generate(
      3,
      (r) => List.generate(3, (c) => (r == c ? 1.0 : 0.0) - sim[r][c]),
    );

    // Shift lost color error into channels visible to the user
    List<List<double>> errShift;
    switch (type) {
      case CvdType.protanopia:
        errShift = [
          [0.0, 0.0, 0.0],
          [0.7, 1.0, 0.0],
          [0.7, 0.0, 1.0],
        ];
        break;
      case CvdType.deuteranopia:
        errShift = [
          [1.0, 0.7, 0.0],
          [0.0, 0.0, 0.0],
          [0.0, 0.7, 1.0],
        ];
        break;
      case CvdType.tritanopia:
        errShift = [
          [1.0, 0.0, 0.7],
          [0.0, 1.0, 0.7],
          [0.0, 0.0, 0.0],
        ];
        break;
      case CvdType.normal:
        errShift = [
          [0.0, 0.0, 0.0],
          [0.0, 0.0, 0.0],
          [0.0, 0.0, 0.0],
        ];
    }

    // Correction Matrix M = I + errShift * E
    final result = List.generate(3, (r) {
      return List.generate(3, (c) {
        double sum = r == c ? 1.0 : 0.0;
        for (int k = 0; k < 3; k++) {
          sum += errShift[r][k] * e[k][c];
        }
        return double.parse(sum.toStringAsFixed(3));
      });
    });
    return result;
  }

  /// Build Flutter 4x5 ColorFilter matrix combining 3x3 matrix + intensity + contrast + hue shift
  static List<double> buildFlutterColorMatrix({
    required List<List<double>> matrix3x3,
    double intensity = 1.0,
    double contrast = 1.0,
    double hueShiftDegrees = 0.0,
  }) {
    final t = intensity.clamp(0.0, 1.0);
    // Blend identity with matrix3x3
    List<List<double>> m = List.generate(3, (r) {
      return List.generate(3, (c) {
        final id = r == c ? 1.0 : 0.0;
        return id + (matrix3x3[r][c] - id) * t;
      });
    });

    // Optional Hue Rotation Matrix
    if (hueShiftDegrees.abs() > 0.1) {
      final rad = hueShiftDegrees * math.pi / 180.0;
      final cosA = math.cos(rad);
      final sinA = math.sin(rad);
      final hueMat = [
        [
          0.213 + cosA * 0.787 - sinA * 0.213,
          0.715 - cosA * 0.715 - sinA * 0.715,
          0.072 - cosA * 0.072 + sinA * 0.928,
        ],
        [
          0.213 - cosA * 0.213 + sinA * 0.143,
          0.715 + cosA * 0.285 + sinA * 0.140,
          0.072 - cosA * 0.072 - sinA * 0.283,
        ],
        [
          0.213 - cosA * 0.213 - sinA * 0.787,
          0.715 - cosA * 0.715 + sinA * 0.715,
          0.072 + cosA * 0.928 + sinA * 0.072,
        ],
      ];
      m = _multiply3x3(hueMat, m);
    }

    final cBoost = contrast.clamp(0.6, 1.8);
    final translate = 128.0 * (1.0 - cBoost);

    return [
      m[0][0] * cBoost, m[0][1] * cBoost, m[0][2] * cBoost, 0, translate,
      m[1][0] * cBoost, m[1][1] * cBoost, m[1][2] * cBoost, 0, translate,
      m[2][0] * cBoost, m[2][1] * cBoost, m[2][2] * cBoost, 0, translate,
      0, 0, 0, 1, 0,
    ];
  }

  static List<List<double>> _multiply3x3(List<List<double>> a, List<List<double>> b) {
    return List.generate(3, (r) {
      return List.generate(3, (c) {
        return a[r][0] * b[0][c] + a[r][1] * b[1][c] + a[r][2] * b[2][c];
      });
    });
  }

  static Color apply3x3(Color src, List<List<double>> m) {
    final r = (m[0][0] * src.red + m[0][1] * src.green + m[0][2] * src.blue)
        .round()
        .clamp(0, 255);
    final g = (m[1][0] * src.red + m[1][1] * src.green + m[1][2] * src.blue)
        .round()
        .clamp(0, 255);
    final b = (m[2][0] * src.red + m[2][1] * src.green + m[2][2] * src.blue)
        .round()
        .clamp(0, 255);
    return Color.fromARGB(255, r, g, b);
  }

  /// Match a color to the nearest named color using CIEDE2000
  static ColorMatchResult identifyColor(Color sampled, {List<Color>? contextPatch}) {
    final balanced =
        contextPatch != null ? shadesOfGrayBalance(contextPatch, sampled) : sampled;
    final targetLab = colorToLab(balanced);

    NamedColor best = colorDictionary.first;
    double bestDelta = double.infinity;

    for (final entry in colorDictionary) {
      final d = ciede2000(targetLab, colorToLab(entry.color));
      if (d < bestDelta) {
        bestDelta = d;
        best = entry;
      }
    }

    final confidence = (1.0 - (bestDelta / 45.0)).clamp(0.25, 0.99);
    return ColorMatchResult(
      match: best,
      deltaE: bestDelta,
      confidence: confidence,
      sampledColor: sampled,
      balancedColor: balanced,
    );
  }

  /// Match resistor band color using CIEDE2000 against IEC 60062 colors
  static NamedColor matchIecBandColor(Color c) {
    final lab = colorToLab(c);
    NamedColor best = iecResistorColors.first;
    double bestD = double.infinity;
    for (final item in iecResistorColors) {
      final d = ciede2000(lab, colorToLab(item.color));
      if (d < bestD) {
        bestD = d;
        best = item;
      }
    }
    return best;
  }

  static String toHex(Color c) =>
      '#${c.red.toRadixString(16).padLeft(2, '0')}${c.green.toRadixString(16).padLeft(2, '0')}${c.blue.toRadixString(16).padLeft(2, '0')}'.toUpperCase();

  static const List<NamedColor> iecResistorColors = [
    NamedColor('Black', 'কালো', Color(0xFF1A1A1A), iecBand: 'Black'),
    NamedColor('Brown', 'বাদামী', Color(0xFF7B3F00), iecBand: 'Brown'),
    NamedColor('Red', 'লাল', Color(0xFFD32F2F), iecBand: 'Red'),
    NamedColor('Orange', 'কমলা', Color(0xFFF57C00), iecBand: 'Orange'),
    NamedColor('Yellow', 'হলুদ', Color(0xFFFBC02D), iecBand: 'Yellow'),
    NamedColor('Green', 'সবুজ', Color(0xFF2E7D32), iecBand: 'Green'),
    NamedColor('Blue', 'নীল', Color(0xFF1976D2), iecBand: 'Blue'),
    NamedColor('Violet', 'বেগুনি', Color(0xFF7B1FA2), iecBand: 'Violet'),
    NamedColor('Grey', 'ধূসর', Color(0xFF757575), iecBand: 'Grey'),
    NamedColor('White', 'সাদা', Color(0xFFF5F5F5), iecBand: 'White'),
    NamedColor('Gold', 'সোনালী', Color(0xFFC9A227), iecBand: 'Gold'),
    NamedColor('Silver', 'রুপালী', Color(0xFFB0BEC5), iecBand: 'Silver'),
  ];

  static const List<NamedColor> colorDictionary = [
    NamedColor('Pure White', 'সাদা', Color(0xFFFFFFFF)),
    NamedColor('Off White', 'হালকা সাদা', Color(0xFFF5F5F0)),
    NamedColor('Light Grey', 'হালকা ধূসর', Color(0xFFC0C0C0)),
    NamedColor('Grey', 'ধূসর', Color(0xFF808080)),
    NamedColor('Dark Grey', 'গাঢ় ধূসর', Color(0xFF424242)),
    NamedColor('Black', 'কালো', Color(0xFF121212)),
    NamedColor('Red', 'লাল', Color(0xFFE53935)),
    NamedColor('Crimson Red', 'গাঢ় লাল', Color(0xFFB71C1C)),
    NamedColor('Maroon', 'মেরুন', Color(0xFF800000)),
    NamedColor('Coral', 'প্রবাল লাল', Color(0xFFFF6F61)),
    NamedColor('Pink', 'গোলাপি', Color(0xFFF48FB1)),
    NamedColor('Hot Pink', 'গাঢ় গোলাপি', Color(0xFFE91E63)),
    NamedColor('Orange', 'কমলা', Color(0xFFFB8C00)),
    NamedColor('Deep Orange', 'গাঢ় কমলা', Color(0xFFE65100)),
    NamedColor('Peach', 'হালকা কমলা', Color(0xFFFFCCBC)),
    NamedColor('Brown', 'বাদামী', Color(0xFF795548)),
    NamedColor('Dark Brown', 'গাঢ় বাদামী', Color(0xFF4E342E)),
    NamedColor('Beige / Cream', 'ক্রিম', Color(0xFFF5F5DC)),
    NamedColor('Gold', 'সোনালী', Color(0xFFD4AF37)),
    NamedColor('Yellow', 'হলুদ', Color(0xFFFDD835)),
    NamedColor('Lemon Yellow', 'লেবু হলুদ', Color(0xFFFFF176)),
    NamedColor('Mustard', 'সরিষা হলুদ', Color(0xFFDAA520)),
    NamedColor('Lime Green', 'কচি পাতা সবুজ', Color(0xFF9CCC65)),
    NamedColor('Light Green', 'হালকা সবুজ', Color(0xFF81C784)),
    NamedColor('Green', 'সবুজ', Color(0xFF2E7D32)),
    NamedColor('Emerald Green', 'পান্না সবুজ', Color(0xFF009688)),
    NamedColor('Dark Green', 'গাঢ় সবুজ', Color(0xFF1B5E20)),
    NamedColor('Olive Green', 'জলপাই সবুজ', Color(0xFF808000)),
    NamedColor('Teal', 'নীলাভ সবুজ', Color(0xFF008080)),
    NamedColor('Cyan / Aqua', 'আকাশি নীল', Color(0xFF00BCD4)),
    NamedColor('Sky Blue', 'আকাশী', Color(0xFF64B5F6)),
    NamedColor('Blue', 'নীল', Color(0xFF1E88E5)),
    NamedColor('Royal Blue', 'গাঢ় নীল', Color(0xFF1565C0)),
    NamedColor('Navy Blue', 'নেভি ব্লু', Color(0xFF0D2B52)),
    NamedColor('Indigo', 'নীলচে বেগুনি', Color(0xFF3F51B5)),
    NamedColor('Purple', 'বেগুনি', Color(0xFF8E24AA)),
    NamedColor('Lavender', 'হালকা বেগুনি', Color(0xFFCE93D8)),
    NamedColor('Magenta', 'ম্যাজেন্টা', Color(0xFFD81B60)),
  ];
}
