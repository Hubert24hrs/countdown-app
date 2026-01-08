import 'package:shared_preferences/shared_preferences.dart';

class ProService {
  static const String _proKey = 'is_pro_user';
  static const int freeEventLimit = 3;

  Future<bool> get isPro async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_proKey) ?? false;
  }

  bool canCreateEventSync(int currentCount) {
    // Sync check for free tier - useful when we already have event count
    // For a real app, we'd cache the pro status
    return currentCount < freeEventLimit;
  }

  Future<bool> canCreateEvent(int currentCount) async {
    if (await isPro) return true;
    return currentCount < freeEventLimit;
  }

  Future<void> upgradeToPro() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proKey, true);
  }

  // For testing purposes
  Future<void> resetProStatus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proKey, false);
  }

  int get maxFreeEvents => freeEventLimit;
}



