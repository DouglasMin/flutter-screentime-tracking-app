import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers.dart';
import 'widgets/settings_row.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thresholdsAsync = ref.watch(thresholdsProvider);
    final studyOffsetAsync = ref.watch(studyOffsetEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // ─── PERMISSIONS ─────────────────────────────────────
          const SettingsSectionHeader('PERMISSIONS'),
          SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.timer_outlined,
                iconColor: const Color(0xFF4A90E2),
                label: 'Screen Time access',
                trailing: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SettingsStatusBadge.off(),
                    SizedBox(width: 8),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
                onTap: () {},
              ),
              SettingsRow(
                icon: Icons.notifications_outlined,
                iconColor: const Color(0xFFF5A623),
                label: 'Notifications',
                trailing: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SettingsStatusBadge.off(),
                    SizedBox(width: 8),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
                onTap: () {},
              ),
            ],
          ),

          // ─── BRAINROT SCALE ─────────────────────────────────
          const SettingsSectionHeader('BRAINROT SCALE'),
          SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.straighten,
                iconColor: const Color(0xFF4A90E2),
                label: 'Hour thresholds',
                value: thresholdsAsync.when(
                  data: (t) =>
                      '${t[0] ~/ 60} / ${t[1] ~/ 60} / ${t[2] ~/ 60} / ${t[3] ~/ 60} h',
                  loading: () => '…',
                  error: (_, __) => '!',
                ),
                onTap: () => context.go('/settings/brainrot-scale'),
              ),
              SettingsRow(
                icon: Icons.menu_book_outlined,
                iconColor: const Color(0xFF4A90E2),
                label: 'Use study time in calc',
                trailing: studyOffsetAsync.when(
                  data: (v) => Switch(
                    value: v,
                    onChanged: (newVal) =>
                        ref.read(setStudyOffsetProvider)(newVal),
                  ),
                  loading: () => const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  error: (_, __) => const Icon(Icons.error_outline),
                ),
              ),
            ],
          ),

          // ─── WIDGETS ─────────────────────────────────────────
          const SettingsSectionHeader('WIDGETS'),
          SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.home_outlined,
                iconColor: const Color(0xFF27AE60),
                label: 'Add to home screen',
                onTap: () {},
              ),
              SettingsRow(
                icon: Icons.lock_outline,
                iconColor: const Color(0xFF27AE60),
                label: 'Add to lock screen',
                onTap: () {},
              ),
              SettingsRow(
                icon: Icons.movie_outlined,
                iconColor: const Color(0xFF27AE60),
                label: 'Replay tutorial',
                onTap: () {},
              ),
            ],
          ),

          // ─── NOTIFICATIONS ──────────────────────────────────
          const SettingsSectionHeader('NOTIFICATIONS'),
          SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.notifications_active_outlined,
                iconColor: const Color(0xFFF5A623),
                label: 'Limit alerts',
                trailing: Switch(value: true, onChanged: (_) {}),
              ),
              SettingsRow(
                icon: Icons.bedtime_outlined,
                iconColor: const Color(0xFFF5A623),
                label: 'Quiet hours',
                value: '11pm – 7am',
                onTap: () {},
              ),
              SettingsRow(
                icon: Icons.calendar_today_outlined,
                iconColor: const Color(0xFFF5A623),
                label: 'Daily summary',
                value: '9:00 PM',
                onTap: () {},
              ),
            ],
          ),

          // ─── APPEARANCE ─────────────────────────────────────
          const SettingsSectionHeader('APPEARANCE'),
          SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.color_lens_outlined,
                iconColor: const Color(0xFF6C757D),
                label: 'Theme',
                value: 'System',
                onTap: () {},
              ),
              SettingsRow(
                icon: Icons.language,
                iconColor: const Color(0xFF6C757D),
                label: 'Language',
                value: '한국어',
                onTap: () {},
              ),
            ],
          ),

          // ─── DATA & PRIVACY ─────────────────────────────────
          const SettingsSectionHeader('DATA & PRIVACY'),
          SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.upload_outlined,
                iconColor: const Color(0xFF27AE60),
                label: 'Export my data',
                onTap: () {},
              ),
              SettingsRow(
                icon: Icons.delete_outline,
                iconColor: const Color(0xFFC0392B),
                label: 'Delete all data',
                onTap: () {},
              ),
              SettingsRow(
                icon: Icons.description_outlined,
                iconColor: const Color(0xFF6C757D),
                label: 'Privacy policy',
                onTap: () {},
              ),
            ],
          ),

          // ─── ABOUT ──────────────────────────────────────────
          const SettingsSectionHeader('ABOUT'),
          const SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.info_outline,
                iconColor: Color(0xFF6C757D),
                label: 'Version',
                value: '1.0.0 (1)',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
