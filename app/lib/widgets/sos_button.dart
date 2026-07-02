import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../services/alert_service.dart';
import '../services/family_service.dart';
import '../services/location_service.dart';
import '../services/place_service.dart';
import '../theme/app_theme.dart';

class SosButton extends StatefulWidget {
  const SosButton({super.key});

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton> {
  static const Duration _holdDuration = Duration(seconds: 2);

  Timer? _holdTimer;
  Timer? _progressTimer;
  double _holdProgress = 0;
  bool _isSending = false;

  @override
  void dispose() {
    _holdTimer?.cancel();
    _progressTimer?.cancel();
    super.dispose();
  }

  void _startHold() {
    if (_isSending) return;

    HapticFeedback.mediumImpact();
    setState(() => _holdProgress = 0);

    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted) return;
      setState(() {
        _holdProgress += 50 / _holdDuration.inMilliseconds;
        if (_holdProgress >= 1) _holdProgress = 1;
      });
    });

    _holdTimer?.cancel();
    _holdTimer = Timer(_holdDuration, _triggerSos);
  }

  void _cancelHold() {
    _holdTimer?.cancel();
    _progressTimer?.cancel();
    if (_holdProgress > 0 && _holdProgress < 1) {
      setState(() => _holdProgress = 0);
    }
  }

  Future<void> _triggerSos() async {
    _holdTimer?.cancel();
    _progressTimer?.cancel();
    if (_isSending) return;

    setState(() {
      _isSending = true;
      _holdProgress = 1;
    });

    HapticFeedback.heavyImpact();

    final familyService = context.read<FamilyService>();
    final member = familyService.currentMember;
    final familyId = familyService.familyId;

    if (member == null || familyId == null) {
      _showError('Unable to send SOS — not signed in to a family');
      return;
    }

    try {
      if (!mounted) return;
      final placeService = context.read<PlaceService>();
      final alertService = context.read<AlertService>();
      final locationService = context.read<LocationService>();

      final places = await placeService
          .watchPlaces(familyId)
          .first
          .timeout(const Duration(seconds: 5), onTimeout: () => <Place>[]);

      if (!mounted) return;
      await alertService.triggerSos(
        memberId: member.uid,
        familyId: familyId,
        memberName: member.displayName,
        locationService: locationService,
        places: places,
      );

      if (!mounted) return;
      HapticFeedback.vibrate();
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: AppTheme.success, size: 48),
          title: const Text('SOS sent'),
          content: const Text(
            'Your family has been notified with your current location. '
            'Stay safe — help is on the way.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } on SosCooldownException catch (e) {
      _showError(e.toString());
    } catch (e) {
      _showError('Failed to send SOS: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
          _holdProgress = 0;
        });
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppTheme.danger),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      shadowColor: AppTheme.danger.withValues(alpha: 0.4),
      shape: const CircleBorder(),
      color: AppTheme.danger,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTapDown: (_) => _startHold(),
        onTapUp: (_) => _cancelHold(),
        onTapCancel: _cancelHold,
        child: SizedBox(
          width: 72,
          height: 72,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_holdProgress > 0 && !_isSending)
                SizedBox(
                  width: 68,
                  height: 68,
                  child: CircularProgressIndicator(
                    value: _holdProgress,
                    strokeWidth: 3,
                    color: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
              if (_isSending)
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.white,
                  ),
                )
              else
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.sos, color: Colors.white, size: 28),
                    Text(
                      'SOS',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
