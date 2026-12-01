import '../models/user_profile.dart';

/// Ready-to-enable Firebase Auth & Firestore adapter.
/// Follow README.md Step 5 to add firebase_core, firebase_auth & cloud_firestore
/// and connect your Firebase project's google-services.json.
class FirebaseSyncService {
  bool get isConfigured => false;

  Future<void> syncProfileToCloud(UserProfile profile) async {
    // Once Firebase is configured:
    // await FirebaseFirestore.instance
    //     .collection('users')
    //     .doc(profile.userId)
    //     .set(profile.toJson(), SetOptions(merge: true));
  }
}
