import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

class UserRepository extends ChangeNotifier {
  UserProfile _profile = const UserProfile();

  UserProfile get profile => _profile;

  void completeMission(int xp, String brlStr) {
    final brlEarned = brlStr == '—' ? 0.0 : double.tryParse(brlStr) ?? 0.0;
    final newXp = _profile.xp + xp;
    if (newXp >= _profile.xpThreshold) {
      _profile = _profile.copyWith(
        xp: newXp - _profile.xpThreshold,
        level: _profile.level + 1,
        xpThreshold: _profile.xpThreshold + 1000,
        missionsCompleted: _profile.missionsCompleted + 1,
        brl: _profile.brl + brlEarned,
      );
    } else {
      _profile = _profile.copyWith(
        xp: newXp,
        missionsCompleted: _profile.missionsCompleted + 1,
        brl: _profile.brl + brlEarned,
      );
    }
    notifyListeners();
  }
}
