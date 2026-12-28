import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/kid_profile.dart';

class StoredAppData {
  final List<KidProfile> profiles;
  final String? activeProfileId;

  const StoredAppData({
    required this.profiles,
    required this.activeProfileId,
  });
}

class StorageService {
  static const String _profilesKey = 'mindsprint_profiles_v1';
  static const String _activeProfileKey = 'mindsprint_active_profile_v1';

  Future<StoredAppData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawProfiles = prefs.getString(_profilesKey);
    final activeId = prefs.getString(_activeProfileKey);

    if (rawProfiles == null || rawProfiles.isEmpty) {
      return const StoredAppData(profiles: [], activeProfileId: null);
    }

    try {
      final decoded = jsonDecode(rawProfiles);
      if (decoded is List) {
        final profiles = decoded
            .whereType<Map<String, dynamic>>()
            .map(KidProfile.fromJson)
            .toList();
        return StoredAppData(profiles: profiles, activeProfileId: activeId);
      }
    } catch (_) {
      // Fallback safely if stored JSON is corrupted
    }
    return const StoredAppData(profiles: [], activeProfileId: null);
  }

  Future<void> save({
    required List<KidProfile> profiles,
    required String? activeProfileId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(profiles.map((p) => p.toJson()).toList());
    await prefs.setString(_profilesKey, encoded);
    if (activeProfileId != null) {
      await prefs.setString(_activeProfileKey, activeProfileId);
    } else {
      await prefs.remove(_activeProfileKey);
    }
  }
}
