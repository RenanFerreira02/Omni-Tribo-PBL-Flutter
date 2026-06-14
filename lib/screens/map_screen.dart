import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../components/shared_components.dart';
import '../models/mission.dart';
import '../models/weather_dto.dart';
import '../repositories/missions_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/weather_repository.dart';
import '../theme/app_colors.dart';
import 'mission_detail_screen.dart';
import 'create_mission_screen.dart';

class MapScreen extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabTap;

  const MapScreen({super.key, required this.selectedIndex, required this.onTabTap});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  LatLng? _userLocation;
  WeatherDto? _weather;
  Mission? _selectedMission;

  Set<Marker> _cachedMarkers = const {};
  List<Mission>? _lastMissions;

  static const _spDefault = LatLng(-23.5589, -46.6916);

  @override
  void initState() {
    super.initState();
    _requestLocation();
    _fetchWeather();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _requestLocation() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        if (!mounted) return;
        final loc = LatLng(pos.latitude, pos.longitude);
        setState(() => _userLocation = loc);
        _mapController?.animateCamera(CameraUpdate.newLatLng(loc));
      }
    } catch (_) {}
  }

  Future<void> _fetchWeather() async {
    final w = await WeatherRepository().getCurrentWeather();
    if (mounted) setState(() => _weather = w);
  }

  Set<Marker> _getMarkers(List<Mission> missions) {
    if (identical(missions, _lastMissions)) return _cachedMarkers;
    _lastMissions = missions;
    _cachedMarkers = missions
        .where((m) => m.lat != null && m.lng != null)
        .map((m) => Marker(
              markerId: MarkerId('m${m.id}'),
              position: LatLng(m.lat!, m.lng!),
              icon: BitmapDescriptor.defaultMarkerWithHue(_tagHue(m.tag)),
              infoWindow: InfoWindow(
                title: m.title,
                snippet: '${m.xp} XP · ${m.dist}',
              ),
              onTap: () => setState(() => _selectedMission = m),
            ))
        .toSet();
    return _cachedMarkers;
  }

  double _tagHue(String tag) => switch (tag) {
        'Entrega' => BitmapDescriptor.hueGreen,
        'Coleta' => BitmapDescriptor.hueBlue,
        'Tribo' => BitmapDescriptor.hueOrange,
        'Ajuda' => BitmapDescriptor.hueRed,
        _ => BitmapDescriptor.hueRose,
      };

  @override
  Widget build(BuildContext context) {
    final missions = context.select<MissionsRepository, List<Mission>>((r) => r.missions);
    final firstName = context.select<UserRepository, String>(
      (r) => r.profile.name.split(' ').first,
    );
    final preview = _selectedMission ?? (missions.isNotEmpty ? missions.first : null);

    return Scaffold(
      backgroundColor: paper,
      appBar: OmniTopBar(title: 'Olá, $firstName'),
      bottomNavigationBar: OmniBottomNav(selectedIndex: widget.selectedIndex, onTabTap: widget.onTabTap),
      floatingActionButton: OmniFab(onTap: () => openCreateMission(context, widget.onTabTap)),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _userLocation ?? _spDefault,
              zoom: 14.5,
            ),
            onMapCreated: (c) => _mapController = c,
            myLocationEnabled: _userLocation != null,
            myLocationButtonEnabled: _userLocation != null,
            markers: _getMarkers(missions),
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            onTap: (_) => setState(() => _selectedMission = null),
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: const [
                              Icon(Icons.search, color: ink50, size: 18),
                              SizedBox(width: 8),
                              Text('Buscar missões próximas', style: TextStyle(color: ink50, fontSize: 14)),
                            ],
                          ),
                        ),
                      ),
                      if (_weather != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${_weather!.icon} ${_weather!.temperature.toStringAsFixed(0)}°C',
                            style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: ListView(
                    padding: const EdgeInsets.only(left: 12),
                    scrollDirection: Axis.horizontal,
                    children: const [
                      _FilterChip(label: 'Todas · 9', active: true),
                      SizedBox(width: 8),
                      _FilterChip(label: 'Entrega'),
                      SizedBox(width: 8),
                      _FilterChip(label: 'Coleta'),
                      SizedBox(width: 8),
                      _FilterChip(label: 'Tribo'),
                      SizedBox(width: 8),
                      _FilterChip(label: 'Ajuda'),
                      SizedBox(width: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (preview != null)
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: _MissionPreviewCard(
                mission: preview,
                onAccept: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => MissionDetailScreen(missionId: preview.id, onTabTap: widget.onTabTap, selectedIndex: 0),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MissionPreviewCard extends StatelessWidget {
  final Mission mission;
  final VoidCallback onAccept;

  const _MissionPreviewCard({required this.mission, required this.onAccept});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: coral, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(
                '${mission.tag} · ${mission.dist}',
                style: const TextStyle(color: coral, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.6),
              ),
              const Spacer(),
              Text(mission.time, style: const TextStyle(color: ink50, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: greenLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: line),
                ),
                child: Icon(_tagIcon(mission.tag), color: greenDark, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mission.title, style: const TextStyle(color: ink, fontWeight: FontWeight.w600, fontSize: 15)),
                    Text(mission.subtitle, style: const TextStyle(color: ink70, fontSize: 12)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        XpChip(xp: mission.xp),
                        const SizedBox(width: 6),
                        BrlChip(amount: mission.brl),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onAccept,
            child: Container(
              width: double.infinity,
              height: 44,
              decoration: BoxDecoration(color: greenPrimary, borderRadius: BorderRadius.circular(12)),
              alignment: Alignment.center,
              child: const Text('Aceitar missão', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  IconData _tagIcon(String tag) => switch (tag) {
        'Entrega' => Icons.local_shipping_outlined,
        'Coleta' => Icons.recycling_outlined,
        'Tribo' => Icons.groups_outlined,
        'Ajuda' => Icons.volunteer_activism_outlined,
        _ => Icons.task_alt_outlined,
      };
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;

  const _FilterChip({required this.label, this.active = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: active ? greenPrimary : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: active ? null : const [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1))],
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(color: active ? Colors.white : ink70, fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }
}
