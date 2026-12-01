import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../color_engine/color_math.dart';
import '../database/local_db.dart';
import '../models/user_profile.dart';
import 'firebase_sync_stub.dart';

class AppState extends ChangeNotifier {
  final LocalDbService _db = LocalDbService();
  final FirebaseSyncService _cloud = FirebaseSyncService();
  final FlutterTts _tts = FlutterTts();

  UserProfile? _currentUser;
  bool _isLoading = true;
  bool _voiceEnabled = true;

  UserProfile? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get voiceEnabled => _voiceEnabled;
  VisionProfile get visionProfile =>
      _currentUser?.visionProfile ?? VisionProfile.defaultNormal();

  AppState() {
    _init();
  }

  Future<void> _init() async {
    try {
      await _tts.setLanguage('bn-BD');
      await _tts.setSpeechRate(0.48);
    } catch (_) {}
    _currentUser = await _db.restoreSession();
    _isLoading = false;
    notifyListeners();
  }

  void toggleVoice(bool enabled) {
    _voiceEnabled = enabled;
    notifyListeners();
  }

  Future<void> speak(String text) async {
    if (!_voiceEnabled) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<String?> register(String name, String email, String password) async {
    final user = await _db.registerUser(name: name, email: email, password: password);
    if (user == null) {
      return 'এই ইমেইল দিয়ে আগেই অ্যাকাউন্ট তৈরি করা আছে। লগইন করুন।';
    }
    _currentUser = user;
    notifyListeners();
    return null;
  }

  Future<String?> login(String email, String password) async {
    final user = await _db.loginUser(email: email, password: password);
    if (user == null) {
      return 'ইমেইল অথবা পাসওয়ার্ড সঠিক নয়।';
    }
    _currentUser = user;
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    await _db.setActiveSession(null);
    _currentUser = null;
    notifyListeners();
  }

  Future<void> completeScreening({
    required CvdType cvdType,
    required double severityScore,
  }) async {
    if (_currentUser == null) return;
    final matrix = ColorMath.generateDaltonizationMatrix(cvdType, severityScore);
    final updatedProfile = VisionProfile(
      cvdType: cvdType,
      severityScore: severityScore,
      correctionMatrix: matrix,
      customPreferences: CustomPreferences(
        intensitySlider: cvdType == CvdType.normal ? 0.0 : 0.75,
        contrastBoost: cvdType == CvdType.normal ? 1.0 : 1.15,
        hueShift: 0.0,
        preferredPattern: 'dashed_and_labels',
      ),
    );

    _currentUser = _currentUser!.copyWith(
      isNewUser: false,
      visionProfile: updatedProfile,
    );
    await _db.saveUser(_currentUser!);
    await _cloud.syncProfileToCloud(_currentUser!);
    notifyListeners();
  }

  Future<void> updateCustomPreferences(CustomPreferences prefs) async {
    if (_currentUser == null) return;
    final updatedVision = _currentUser!.visionProfile.copyWith(
      customPreferences: prefs,
    );
    _currentUser = _currentUser!.copyWith(visionProfile: updatedVision);
    await _db.saveUser(_currentUser!);
    notifyListeners();
  }

  Future<void> requestRetakeTest() async {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(isNewUser: true);
    await _db.saveUser(_currentUser!);
    notifyListeners();
  }
}
