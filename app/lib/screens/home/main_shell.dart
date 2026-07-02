import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/alert_service.dart';
import '../../services/auth_service.dart';
import '../../services/family_service.dart';
import '../../services/location_service.dart';
import '../../services/notification_router.dart';
import '../../services/notification_service.dart';
import '../../services/place_service.dart';
import '../../widgets/alert_tile.dart';
import '../../widgets/sos_button.dart';
import '../alerts/alerts_screen.dart';
import '../family/family_screen.dart';
import '../history/history_screen.dart';
import '../map/map_screen.dart';
import '../places/places_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startLocationSharing();
      _registerPushNotifications();
    });
    context.read<NotificationRouter>().addListener(_onNotificationNavigation);
  }

  @override
  void dispose() {
    context.read<NotificationRouter>().removeListener(_onNotificationNavigation);
    super.dispose();
  }

  void _onNotificationNavigation() {
    final tabIndex = context.read<NotificationRouter>().pendingTabIndex;
    if (tabIndex != null && mounted) {
      setState(() => _index = tabIndex);
      context.read<NotificationRouter>().clearPendingNavigation();
    }
  }

  Future<void> _registerPushNotifications() async {
    final member = context.read<FamilyService>().currentMember;
    if (member == null) return;
    await context.read<NotificationService>().registerMember(member.uid);
  }

  Future<void> _startLocationSharing() async {
    final familyService = context.read<FamilyService>();
    final placeService = context.read<PlaceService>();
    final locationService = context.read<LocationService>();

    final familyId = familyService.familyId;
    final member = familyService.currentMember;
    if (familyId == null || member == null) return;

    placeService.watchPlaces(familyId).listen((places) async {
      try {
        await locationService.startTracking(
          memberId: member.uid,
          familyId: familyId,
          places: places,
        );
      } catch (_) {}
    });
  }

  Future<void> _signOut() async {
    final authService = context.read<AuthService>();
    final notificationService = context.read<NotificationService>();
    final uid = context.read<FamilyService>().currentMember?.uid;
    if (uid != null) {
      await notificationService.unregisterMember(uid);
    }
    if (!mounted) return;
    await authService.signOut();
  }

  void _openAlertsTab() => setState(() => _index = 4);

  @override
  Widget build(BuildContext context) {
    final family = context.watch<FamilyService>().family;
    final familyId = context.watch<FamilyService>().familyId;
    final currentUid = context.watch<FamilyService>().currentMember?.uid;

    final pages = [
      const MapScreen(),
      const PlacesScreen(),
      const FamilyScreen(),
      const HistoryScreen(),
      const AlertsScreen(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              if (familyId != null)
                StreamBuilder(
                  stream: context.read<AlertService>().watchActiveSosAlerts(familyId),
                  builder: (context, snapshot) {
                    final sosAlerts = (snapshot.data ?? [])
                        .where((alert) => alert.memberId != currentUid)
                        .toList();
                    return SosBanner(
                      alerts: sosAlerts,
                      onTap: _openAlertsTab,
                    );
                  },
                ),
              Expanded(
                child: IndexedStack(index: _index, children: pages),
              ),
            ],
          ),
          const Positioned(
            right: 16,
            bottom: 16,
            child: SosButton(),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.place_outlined),
            selectedIcon: Icon(Icons.place),
            label: 'Places',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Family',
          ),
          NavigationDestination(
            icon: Icon(Icons.timeline_outlined),
            selectedIcon: Icon(Icons.timeline),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
        ],
      ),
      appBar: _index == 0
          ? AppBar(
              title: Text(family?.name ?? 'FamilyHub'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: _signOut,
                ),
              ],
            )
          : null,
    );
  }
}
