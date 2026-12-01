import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import 'color_math.dart';

enum FilterPreviewMode {
  original,
  corrected,
  simulatedCvd,
}

class PersonalizedColorFilter extends StatelessWidget {
  final VisionProfile profile;
  final FilterPreviewMode mode;
  final Widget child;

  const PersonalizedColorFilter({
    super.key,
    required this.profile,
    required this.mode,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (mode == FilterPreviewMode.original) {
      return child;
    }

    if (mode == FilterPreviewMode.simulatedCvd) {
      final sim = ColorMath.machadoSimulationMatrix(
        profile.cvdType == CvdType.normal ? CvdType.deuteranopia : profile.cvdType,
        profile.cvdType == CvdType.normal ? 0.75 : profile.severityScore,
      );
      final mat = ColorMath.buildFlutterColorMatrix(
        matrix3x3: sim,
        intensity: 1.0,
        contrast: 1.0,
      );
      return ColorFiltered(
        colorFilter: ColorFilter.matrix(mat),
        child: child,
      );
    }

    // Personalized 3x3 Daltonization + intensity + contrast + hue shift
    final prefs = profile.customPreferences;
    final mat = ColorMath.buildFlutterColorMatrix(
      matrix3x3: profile.correctionMatrix,
      intensity: prefs.intensitySlider,
      contrast: prefs.contrastBoost,
      hueShiftDegrees: prefs.hueShift,
    );

    return ColorFiltered(
      colorFilter: ColorFilter.matrix(mat),
      child: child,
    );
  }
}
