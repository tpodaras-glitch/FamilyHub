import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/member_role.dart';
import '../../services/auth_service.dart';
import '../../services/family_service.dart';
import '../../theme/app_theme.dart';

class FamilySetupScreen extends StatefulWidget {
  const FamilySetupScreen({super.key});

  @override
  State<FamilySetupScreen> createState() => _FamilySetupScreenState();
}

class _FamilySetupScreenState extends State<FamilySetupScreen> {
  final _familyNameController = TextEditingController(text: 'My Family');
  final _inviteCodeController = TextEditingController();
  bool _isCreating = true;
  bool _isLoading = false;
  MemberRole _selectedRole = MemberRole.child;

  @override
  void dispose() {
    _familyNameController.dispose();
    _inviteCodeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isLoading = true);

    try {
      final auth = context.read<AuthService>();
      final familyService = context.read<FamilyService>();
      final user = auth.currentUser!;

      if (_isCreating) {
        await familyService.createFamily(
          uid: user.uid,
          displayName: user.displayName ?? 'Parent',
          email: user.email ?? '',
          familyName: _familyNameController.text.trim(),
          photoUrl: user.photoURL,
        );
      } else {
        await familyService.joinFamily(
          uid: user.uid,
          displayName: user.displayName ?? 'Member',
          email: user.email ?? '',
          inviteCode: _inviteCodeController.text.trim(),
          role: _selectedRole,
          photoUrl: user.photoURL,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up your family')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Create family')),
                ButtonSegment(value: false, label: Text('Join with code')),
              ],
              selected: {_isCreating},
              onSelectionChanged: (value) {
                setState(() => _isCreating = value.first);
              },
            ),
            const SizedBox(height: 24),
            if (_isCreating) ...[
              TextField(
                controller: _familyNameController,
                decoration: const InputDecoration(
                  labelText: 'Family name',
                  hintText: 'e.g. Smith Family',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'You will get a 6-character invite code to share with family members.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
            ] else ...[
              TextField(
                controller: _inviteCodeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Invite code',
                  hintText: 'ABC123',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<MemberRole>(
                value: _selectedRole,
                decoration: const InputDecoration(labelText: 'Your role'),
                items: MemberRole.values
                    .where((role) => role != MemberRole.parent)
                    .map(
                      (role) => DropdownMenuItem(
                        value: role,
                        child: Text(role.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedRole = value);
                },
              ),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isCreating ? 'Create family' : 'Join family'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
