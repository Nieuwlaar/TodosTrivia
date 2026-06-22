import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/player_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          Text(
            'Settings',
            style: GoogleFonts.quicksand(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.headlineLarge?.color,
            ),
          ),
          const SizedBox(height: 24),
          _buildSection(context, 'Preferences', [
            SwitchListTile(
              title: Text('Sound Effects', style: GoogleFonts.nunito()),
              value: player.soundEnabled,
              onChanged: (_) => player.toggleSound(),
              activeThumbColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            SwitchListTile(
              title: Text('Notifications', style: GoogleFonts.nunito()),
              value: player.notificationsEnabled,
              onChanged: (_) => player.toggleNotifications(),
              activeThumbColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            SwitchListTile(
              title: Text('Dark Mode', style: GoogleFonts.nunito()),
              value: player.darkMode,
              onChanged: (_) => player.toggleDarkMode(),
              activeThumbColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _buildSection(context, 'Data', [
            ListTile(
              leading: Icon(Icons.refresh_rounded, color: AppColors.incorrect),
              title: Text('Reset Progress', style: GoogleFonts.nunito()),
              subtitle: Text(
                'Clear all coins, scores, and purchases',
                style: GoogleFonts.nunito(fontSize: 12),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () => _showResetDialog(context, player),
            ),
          ]),
          const SizedBox(height: 16),
          _buildSection(context, 'About', [
            ListTile(
              leading:
                  Icon(Icons.info_outline_rounded, color: AppColors.primary),
              title: Text('About Todos Trivia', style: GoogleFonts.nunito()),
              subtitle: Text(
                'Version 1.0.0',
                style: GoogleFonts.nunito(fontSize: 12),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Todos Trivia',
                  applicationVersion: '1.0.0',
                  children: [
                    Text(
                      'A learning-first trivia experience. Earn braincoins, level up your knowledge, and build your cozy library.',
                      style: GoogleFonts.nunito(),
                    ),
                  ],
                );
              },
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: GoogleFonts.quicksand(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : AppColors.primary)
                    .withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  void _showResetDialog(BuildContext context, PlayerProvider player) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Reset Progress?',
          style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'This will delete all your braincoins, quiz scores, and purchased items. This cannot be undone.',
          style: GoogleFonts.nunito(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.quicksand()),
          ),
          TextButton(
            onPressed: () {
              player.resetProgress();
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.incorrect),
            child: Text(
              'Reset',
              style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
