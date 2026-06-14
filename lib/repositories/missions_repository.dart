import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/mission.dart';

class MissionsRepository extends ChangeNotifier {
  List<Mission> _missions = List.from(seedMissions);
  List<Mission>? _missionsCache;
  bool _firestoreAvailable = false;

  List<Mission> get missions => _missionsCache ??= List.unmodifiable(_missions);

  MissionsRepository() {
    _loadFromFirestore();
  }

  @override
  void notifyListeners() {
    _missionsCache = null;
    super.notifyListeners();
  }

  Future<void> _loadFromFirestore() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('missions')
          .orderBy('id')
          .get()
          .timeout(const Duration(seconds: 8));

      if (snapshot.docs.isEmpty) {
        await _seedFirestore();
        return;
      }

      _missions = snapshot.docs
          .map((doc) => Mission.fromFirestore(doc.data()))
          .toList();
      _firestoreAvailable = true;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _seedFirestore() async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      final col = FirebaseFirestore.instance.collection('missions');
      for (final m in seedMissions) {
        batch.set(col.doc('mission_${m.id}'), m.toFirestore());
      }
      await batch.commit();
      _firestoreAvailable = true;
    } catch (_) {}
  }

  Mission? getMissionById(int id) {
    final matches = _missions.where((m) => m.id == id);
    return matches.isEmpty ? null : matches.first;
  }

  Future<void> completeMission(int id) async {
    final index = _missions.indexWhere((m) => m.id == id);
    if (index == -1) return;
    _missions[index] = _missions[index].copyWith(completed: true);
    notifyListeners();

    if (_firestoreAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection('missions')
            .doc('mission_$id')
            .update({'completed': true});
      } catch (_) {}
    }
  }

  Future<void> addMission({
    required String tag,
    required String title,
    required String subtitle,
    required int xp,
    required String brl,
    required String time,
    double? lat,
    double? lng,
  }) async {
    final newId = _missions.isEmpty
        ? 1
        : _missions.map((m) => m.id).reduce((a, b) => a > b ? a : b) + 1;

    final mission = Mission(
      id: newId,
      tag: tag,
      title: title,
      subtitle: subtitle,
      dist: '—',
      xp: xp,
      brl: brl,
      time: time,
      lat: lat,
      lng: lng,
    );

    _missions.add(mission);
    notifyListeners();

    if (_firestoreAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection('missions')
            .doc('mission_$newId')
            .set(mission.toFirestore());
      } catch (_) {}
    }
  }
}
