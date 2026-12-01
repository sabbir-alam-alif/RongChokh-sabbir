import 'dart:convert';

enum CvdType {
  normal,
  protanopia,
  deuteranopia,
  tritanopia,
}

extension CvdTypeX on CvdType {
  String get label {
    switch (this) {
      case CvdType.normal:
        return 'Normal';
      case CvdType.protanopia:
        return 'Protanopia';
      case CvdType.deuteranopia:
        return 'Deuteranopia';
      case CvdType.tritanopia:
        return 'Tritanopia';
    }
  }

  String get banglaDescription {
    switch (this) {
      case CvdType.normal:
        return 'স্বাভাবিক রঙের দৃষ্টিশক্তি (Normal Vision)';
      case CvdType.protanopia:
        return 'লাল রঙের ঘাটতি (Red-Weak / Protan)';
      case CvdType.deuteranopia:
        return 'সবুজ রঙের ঘাটতি (Green-Weak / Deutan)';
      case CvdType.tritanopia:
        return 'নীল-হলুদ রঙের ঘাটতি (Blue-Yellow / Tritan)';
    }
  }

  static CvdType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'protanopia':
      case 'protan':
        return CvdType.protanopia;
      case 'deuteranopia':
      case 'deutan':
        return CvdType.deuteranopia;
      case 'tritanopia':
      case 'tritan':
        return CvdType.tritanopia;
      default:
        return CvdType.normal;
    }
  }
}

class CustomPreferences {
  final double intensitySlider;
  final double contrastBoost;
  final double hueShift;
  final String preferredPattern;

  const CustomPreferences({
    this.intensitySlider = 0.75,
    this.contrastBoost = 1.15,
    this.hueShift = 0.0,
    this.preferredPattern = 'dashed_and_labels',
  });

  CustomPreferences copyWith({
    double? intensitySlider,
    double? contrastBoost,
    double? hueShift,
    String? preferredPattern,
  }) {
    return CustomPreferences(
      intensitySlider: intensitySlider ?? this.intensitySlider,
      contrastBoost: contrastBoost ?? this.contrastBoost,
      hueShift: hueShift ?? this.hueShift,
      preferredPattern: preferredPattern ?? this.preferredPattern,
    );
  }

  Map<String, dynamic> toJson() => {
        'intensity_slider': intensitySlider,
        'contrast_boost': contrastBoost,
        'hue_shift': hueShift,
        'preferred_pattern': preferredPattern,
      };

  factory CustomPreferences.fromJson(Map<String, dynamic> json) {
    return CustomPreferences(
      intensitySlider: (json['intensity_slider'] as num?)?.toDouble() ?? 0.75,
      contrastBoost: (json['contrast_boost'] as num?)?.toDouble() ?? 1.15,
      hueShift: (json['hue_shift'] as num?)?.toDouble() ?? 0.0,
      preferredPattern:
          json['preferred_pattern'] as String? ?? 'dashed_and_labels',
    );
  }
}

class VisionProfile {
  final CvdType cvdType;
  final double severityScore; // 0.0 to 1.0
  final List<List<double>> correctionMatrix; // 3x3 Daltonization matrix
  final CustomPreferences customPreferences;

  const VisionProfile({
    required this.cvdType,
    required this.severityScore,
    required this.correctionMatrix,
    required this.customPreferences,
  });

  factory VisionProfile.defaultNormal() {
    return const VisionProfile(
      cvdType: CvdType.normal,
      severityScore: 0.0,
      correctionMatrix: [
        [1.0, 0.0, 0.0],
        [0.0, 1.0, 0.0],
        [0.0, 0.0, 1.0],
      ],
      customPreferences: CustomPreferences(
        intensitySlider: 0.0,
        contrastBoost: 1.0,
        hueShift: 0.0,
        preferredPattern: 'dashed_and_labels',
      ),
    );
  }

  String get severityCategory {
    if (severityScore < 0.15) return 'Normal';
    if (severityScore < 0.45) return 'Mild';
    if (severityScore < 0.75) return 'Moderate';
    return 'Severe';
  }

  VisionProfile copyWith({
    CvdType? cvdType,
    double? severityScore,
    List<List<double>>? correctionMatrix,
    CustomPreferences? customPreferences,
  }) {
    return VisionProfile(
      cvdType: cvdType ?? this.cvdType,
      severityScore: severityScore ?? this.severityScore,
      correctionMatrix: correctionMatrix ?? this.correctionMatrix,
      customPreferences: customPreferences ?? this.customPreferences,
    );
  }

  Map<String, dynamic> toJson() => {
        'cvd_type': cvdType.label,
        'severity_score': double.parse(severityScore.toStringAsFixed(3)),
        'correction_matrix': correctionMatrix,
        'custom_preferences': customPreferences.toJson(),
      };

  factory VisionProfile.fromJson(Map<String, dynamic> json) {
    final rawMat = json['correction_matrix'] as List<dynamic>?;
    final matrix = rawMat != null
        ? rawMat
            .map((row) =>
                (row as List<dynamic>).map((v) => (v as num).toDouble()).toList())
            .toList()
        : [
            [1.0, 0.0, 0.0],
            [0.0, 1.0, 0.0],
            [0.0, 0.0, 1.0],
          ];
    return VisionProfile(
      cvdType: CvdTypeX.fromString(json['cvd_type'] as String? ?? 'Normal'),
      severityScore: (json['severity_score'] as num?)?.toDouble() ?? 0.0,
      correctionMatrix: matrix,
      customPreferences: json['custom_preferences'] != null
          ? CustomPreferences.fromJson(
              json['custom_preferences'] as Map<String, dynamic>)
          : const CustomPreferences(),
    );
  }
}

class UserProfile {
  final String userId;
  final String name;
  final String email;
  final String passwordHash;
  final bool isNewUser;
  final VisionProfile visionProfile;

  const UserProfile({
    required this.userId,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.isNewUser,
    required this.visionProfile,
  });

  UserProfile copyWith({
    String? name,
    bool? isNewUser,
    VisionProfile? visionProfile,
  }) {
    return UserProfile(
      userId: userId,
      name: name ?? this.name,
      email: email,
      passwordHash: passwordHash,
      isNewUser: isNewUser ?? this.isNewUser,
      visionProfile: visionProfile ?? this.visionProfile,
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'is_new_user': isNewUser,
        'vision_profile': visionProfile.toJson(),
      };

  String toJsonString() => jsonEncode(toJson());

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: json['user_id'] as String,
      name: json['name'] as String? ?? 'User',
      email: json['email'] as String,
      passwordHash: json['password_hash'] as String? ?? '',
      isNewUser: json['is_new_user'] == true || json['is_new_user'] == 1,
      visionProfile: json['vision_profile'] != null
          ? VisionProfile.fromJson(
              json['vision_profile'] as Map<String, dynamic>)
          : VisionProfile.defaultNormal(),
    );
  }
}
