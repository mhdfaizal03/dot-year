import 'package:delight/core/providers/data_provider.dart';
import 'package:delight/core/services/storage_service.dart';
import 'package:delight/core/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final StorageService _storage = StorageService();
  bool animations = true;
  bool is12HourFormat = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    bool is24 = await _storage.getIs24HourFormat();
    if (mounted) {
      setState(() {
        is12HourFormat = !is24;
      });
    }
  }

  Future<void> _updateTimeFormat(bool is12Hour) async {
    setState(() {
      is12HourFormat = is12Hour;
    });
    await _storage.saveIs24HourFormat(!is12Hour);
    // Notify app-wide listeners (like HomeScreen) to refresh format
    if (mounted) {
      context.read<DataProvider>().notifyDataChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          "Settings",
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // --- APPEARANCE SECTION ---
            _buildSectionHeader("APPEARANCE", colorScheme),
            _buildSettingsGroup(colorScheme, [
              _buildSwitchTile(
                icon: Icons.dark_mode,
                iconColor: Colors.indigoAccent,
                title: "Dark Mode",
                value: context.watch<ThemeProvider>().isDarkMode,
                onChanged: (v) => context.read<ThemeProvider>().toggleTheme(v),
                colorScheme: colorScheme,
              ),
              _buildDivider(colorScheme),
              _buildSwitchTile(
                icon: Icons.bolt,
                iconColor: Colors.amber,
                title: "Animations",
                value: animations,
                onChanged: (v) => setState(() => animations = v),
                colorScheme: colorScheme,
              ),
            ]),

            const SizedBox(height: 32),

            // --- CONFIGURATION SECTION ---
            _buildSectionHeader("CONFIGURATION", colorScheme),
            _buildSettingsGroup(colorScheme, [
              _buildTimeFormatTile(colorScheme),
              _buildDivider(colorScheme),
              _buildNavigationTile(
                icon: Icons.notifications,
                iconColor: Colors.blueAccent,
                title: "Daily Reminders",
                trailingText: "09:00 PM",
                colorScheme: colorScheme,
              ),
            ]),

            const SizedBox(height: 32),

            // --- DATA SECTION ---
            _buildSectionHeader("DATA", colorScheme),
            _buildSettingsGroup(colorScheme, [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_forever,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                ),
                title: const Text(
                  "Reset All Data",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.redAccent,
                  size: 14,
                ),
                onTap: () {},
              ),
            ]),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                "Resetting data will permanently remove all logs, goals, and mood tracking history. This cannot be undone.",
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.3),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),

            const SizedBox(height: 60),

            // --- FOOTER / BRANDING ---
            Center(
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.history_toggle_off,
                      color: Colors.black,
                      size: 35,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Dotify",
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "VERSION 1.0.0",
                    style: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.3),
                      fontSize: 10,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildFooterLink("Privacy", colorScheme),
                      _buildFooterDot(colorScheme),
                      _buildFooterLink("Terms", colorScheme),
                      _buildFooterDot(colorScheme),
                      _buildFooterLink("Support", colorScheme),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildSectionHeader(String title, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: colorScheme.onSurface.withOpacity(0.4),
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(ColorScheme colorScheme, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider(ColorScheme colorScheme) {
    return Divider(
      height: 1,
      thickness: 1,
      color: colorScheme.onSurface.withOpacity(0.05),
      indent: 56,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required ColorScheme colorScheme,
  }) {
    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      value: value,
      activeColor: colorScheme.primary,
      onChanged: onChanged,
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String trailingText,
    required ColorScheme colorScheme,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            trailingText,
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_ios,
            color: colorScheme.onSurface.withOpacity(0.3),
            size: 14,
          ),
        ],
      ),
      onTap: () {},
    );
  }

  Widget _buildTimeFormatTile(ColorScheme colorScheme) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.teal.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.access_time_filled,
          color: Colors.tealAccent,
          size: 20,
        ),
      ),
      title: Text(
        "Time Format",
        style: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Container(
        height: 32,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: colorScheme.onSurface.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTimeToggleOption("12h", is12HourFormat, colorScheme),
            _buildTimeToggleOption("24h", !is12HourFormat, colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeToggleOption(
    String text,
    bool active,
    ColorScheme colorScheme,
  ) {
    return GestureDetector(
      onTap: () => _updateTimeFormat(text == "12h"),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? colorScheme.onSurface.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active
                ? colorScheme.onSurface
                : colorScheme.onSurface.withOpacity(0.4),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildFooterLink(String text, ColorScheme colorScheme) {
    return Text(
      text,
      style: TextStyle(
        color: colorScheme.primary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildFooterDot(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Icon(
        Icons.circle,
        size: 4,
        color: colorScheme.onSurface.withOpacity(0.1),
      ),
    );
  }
}
