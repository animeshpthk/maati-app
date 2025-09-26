import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class ProfileDrawer extends StatelessWidget {
  final VoidCallback? toggleTheme;
  final VoidCallback? toggleLocale;
  const ProfileDrawer({super.key, this.toggleTheme, this.toggleLocale});

  Widget _buildDetail(BuildContext context, String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: scheme.onSurface, // heading text
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(color: scheme.onSurfaceVariant), // value text
          ),
          Divider(color: scheme.outlineVariant),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 10),

            _buildDetail(context, "User ID", "shrey"),
            _buildDetail(context, "Mobile", "9415183687"),
            _buildDetail(context, "Circle", "Raipur (रायपुर)"),
            _buildDetail(context, "Division", "Balodabazar (बलौदाबाजार)"),
            _buildDetail(context, "SubDivision", "Balodabazar (बलौदाबाजार)"),
            _buildDetail(context, "Range", "Balodabazar (बलौदाबाजार)"),
            _buildDetail(context, "Circle 1", "Rohansi (रोहांसी)"),
            _buildDetail(context, "Beat", "Ahmedpur (अहमदपुर)"),
            _buildDetail(
              context,
              "Last Login Time",
              "Sat, 20 Sep 2025 17:24:37 GMT",
            ),
            _buildDetail(context, "Last Login IP", "1.6.29.197"),
            _buildDetail(context, "Last Login Device", "Anugrah/1.0 (Android)"),

            const SizedBox(height: 12),
            Text(
              "Session expires in: 1 h 59 min 53 sec",
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/welcome',
                  (route) => false,
                );
                Navigator.pushNamed(context, '/login');
              },
              child: const Text("Re-Authenticate Employee"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/welcome',
                  (route) => false,
                );
              },
              child: const Text("Logout"),
            ),
            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: toggleTheme,
              child: const Text("Change Theme"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: toggleLocale,
              child: Text(AppLocalizations.of(context)!.languageToggle),
            ),
          ],
        ),
      ),
    );
  }
}
