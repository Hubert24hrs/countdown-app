import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final proStatusProvider = StateNotifierProvider<ProStatusNotifier, bool>((ref) {
  return ProStatusNotifier();
});

class ProStatusNotifier extends StateNotifier<bool> {
  static const String _proKey = 'is_pro_user';

  ProStatusNotifier() : super(false) {
    _loadProStatus();
  }

  Future<void> _loadProStatus() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_proKey) ?? false;
  }

  Future<void> upgradeToPro() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proKey, true);
    state = true;
  }

  // For testing purposes
  Future<void> resetProStatus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proKey, false);
    state = false;
  }
}



