import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../models/family_member.dart';
import '../../models/place.dart';
import '../../services/family_service.dart';
import '../../services/place_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/member_card.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  String? _selectedMemberId;

  @override
  Widget build(BuildContext context) {
    final familyId = context.watch<FamilyService>().familyId;
    if (familyId == null) {
      return const Center(child: Text('No family loaded'));
    }

    return StreamBuilder<List<FamilyMember>>(
      stream: context.read<FamilyService>().watchMembers(familyId),
      builder: (context, memberSnapshot) {
        final members = memberSnapshot.data ?? [];
        final placesStream = context.read<PlaceService>().watchPlaces(familyId);

        return StreamBuilder(
          stream: placesStream,
          builder: (context, placeSnapshot) {
            final places = placeSnapshot.data ?? [];
            final markers = _buildMarkers(members);
            final circles = _buildCircles(places);

            return Column(
              children: [
                Expanded(
                  child: GoogleMap(
                    initialCameraPosition: _initialCamera(members),
                    markers: markers,
                    circles: circles,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    onMapCreated: (controller) => _mapController = controller,
                  ),
                ),
                Container(
                  height: 140,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: members.isEmpty
                      ? const Center(child: Text('Invite family members to see them here'))
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: members.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final member = members[index];
                            return SizedBox(
                              width: 280,
                              child: MemberCard(
                                member: member,
                                isSelected: _selectedMemberId == member.uid,
                                onTap: () {
                                  setState(() => _selectedMemberId = member.uid);
                                  if (member.hasLocation) {
                                    _mapController?.animateCamera(
                                      CameraUpdate.newLatLng(
                                        LatLng(member.latitude!, member.longitude!),
                                      ),
                                    );
                                  }
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  CameraPosition _initialCamera(List<FamilyMember> members) {
    final located = members.where((m) => m.hasLocation).toList();
    if (located.isEmpty) {
      return const CameraPosition(target: LatLng(51.5074, -0.1278), zoom: 11);
    }
    return CameraPosition(
      target: LatLng(located.first.latitude!, located.first.longitude!),
      zoom: 13,
    );
  }

  Set<Marker> _buildMarkers(List<FamilyMember> members) {
    return members.where((m) => m.hasLocation).map((member) {
      final hue = member.sosActive
          ? BitmapDescriptor.hueOrange
          : _selectedMemberId == member.uid
              ? BitmapDescriptor.hueAzure
              : BitmapDescriptor.hueRed;

      return Marker(
        markerId: MarkerId(member.uid),
        position: LatLng(member.latitude!, member.longitude!),
        infoWindow: InfoWindow(
          title: member.sosActive
              ? '${member.displayName} — SOS'
              : member.displayName,
          snippet: member.currentPlaceName ?? 'On the move',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
      );
    }).toSet();
  }

  Set<Circle> _buildCircles(List<Place> places) {
    return places.map((place) {
      return Circle(
        circleId: CircleId(place.id),
        center: LatLng(place.latitude, place.longitude),
        radius: place.radius,
        fillColor: AppTheme.secondary.withValues(alpha: 0.15),
        strokeColor: AppTheme.secondary,
        strokeWidth: 1,
      );
    }).toSet();
  }
}
