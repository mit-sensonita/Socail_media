import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final me = AppScope.of(context).me;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              showSnack(context, 'Profile updated');
            },
            child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Stack(children: [
              Avatar(url: me.avatar, size: 100),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 3),
                  ),
                  child: const Icon(AppIcons.cameraFill, color: Colors.white, size: 16),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(onPressed: () {}, child: const Text('Change photo')),
          ),
          const SizedBox(height: 12),
          _field('Name', me.name),
          _field('Username', me.username),
          _field('Pronouns', ''),
          _field('Bio', me.bio, lines: 4),
          _field('Website', 'linktr.ee/portfolio'),
          const SizedBox(height: 8),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Switch to professional account',
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Personal information settings',
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, String value, {int lines = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          initialValue: value,
          maxLines: lines,
          minLines: 1,
          decoration: InputDecoration(labelText: label),
        ),
      );
}
