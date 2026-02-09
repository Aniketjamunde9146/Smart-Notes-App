import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/note_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle(context, 'APPEARANCE'),
          _tile(
            icon: Icons.dark_mode_outlined,
            title: 'Theme',
            subtitle: 'System / Light / Dark',
            trailing: DropdownButton<AppThemeMode>(
              value: theme.mode,
              underline: const SizedBox(),
              onChanged: (v) => context.read<ThemeProvider>().setTheme(v!),
              items: const [
                DropdownMenuItem(
                    value: AppThemeMode.system, child: Text('System')),
                DropdownMenuItem(
                    value: AppThemeMode.light, child: Text('Light')),
                DropdownMenuItem(
                    value: AppThemeMode.dark, child: Text('Dark')),
              ],
            ),
          ),

          const Divider(height: 40),

          _sectionTitle(context, 'DATA & STORAGE'),
          _tile(
            icon: Icons.backup_outlined,
            title: 'Backup',
            subtitle: 'Export notes',
            onTap: () => _snack(context, 'Backup created'),
          ),
          _tile(
            icon: Icons.restore_outlined,
            title: 'Restore',
            subtitle: 'Import notes',
            onTap: () => _snack(context, 'Notes restored'),
          ),

          const Divider(height: 40),

          _sectionTitle(context, 'DANGER ZONE', danger: true),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            icon: const Icon(Icons.delete_forever),
            label: const Text('Clear All Notes'),
            onPressed: () async {
              await NoteService.clearAllNotes();
              _snack(context, 'All notes deleted');
            },
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _sectionTitle(BuildContext c, String text, {bool danger = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: Theme.of(c).textTheme.labelSmall?.copyWith(
              color: danger ? Colors.red : Colors.grey,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
      ),
    );
  }

  void _snack(BuildContext c, String msg) {
    ScaffoldMessenger.of(c)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}
