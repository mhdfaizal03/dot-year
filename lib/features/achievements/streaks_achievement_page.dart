import 'package:delight/core/services/storage_service.dart';
import 'package:flutter/material.dart';

class StreaksAchievementsPage extends StatefulWidget {
  const StreaksAchievementsPage({super.key});

  @override
  State<StreaksAchievementsPage> createState() =>
      _StreaksAchievementsPageState();
}

class _StreaksAchievementsPageState extends State<StreaksAchievementsPage> {
  final StorageService _storage = StorageService();
  int _currentStreak = 0;
  int _bestStreak = 0;
  int _totalMoods = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final moods = await _storage.getAllMoods();
    final streakData = await _storage.getStreakAnalytics();

    int total = moods.length;

    if (mounted) {
      setState(() {
        _currentStreak = streakData['current'] ?? 0;
        _bestStreak = streakData['best'] ?? 0;
        _totalMoods = total;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: colorScheme.onSurface.withOpacity(0.1),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: colorScheme.onSurface,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text(
          "Streaks & Achievements",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: colorScheme.onSurface.withOpacity(0.1),
              child: IconButton(
                icon: const Icon(
                  Icons.share,
                  size: 18,
                  color: Color(0xFF13EC3B), // Primary Neon Green
                ),
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Circular Streak Progress
                  Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 180,
                          height: 180,
                          child: CircularProgressIndicator(
                            value:
                                (_currentStreak % 30) / 30, // Visual progress
                            strokeWidth: 8,
                            backgroundColor: colorScheme.onSurface.withOpacity(
                              0.1,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colorScheme.primary,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.local_fire_department,
                          size: 80,
                          color: colorScheme.primary, // Primary neon green
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    "$_currentStreak Day Streak",
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    _currentStreak > 0
                        ? "Keep the fire burning!"
                        : "Start your streak today!",
                    style: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.54),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Stats Row
                  Row(
                    children: [
                      _buildStatBox(
                        "PERSONAL BEST",
                        "$_bestStreak Days",
                        colorScheme,
                        isDark,
                      ),
                      const SizedBox(width: 15),
                      _buildStatBox(
                        "TOTAL MOODS",
                        "$_totalMoods",
                        colorScheme,
                        isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 50),

                  // Milestones Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Milestones",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${_totalMoods >= 10 ? 2 : (_totalMoods >= 1 ? 1 : 0)} / 5 Unlocked",
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Milestone List - Partially Dynamic
                  if (_totalMoods >= 1)
                    _buildUnlockedMilestone(
                      icon: Icons.workspace_premium,
                      title: "First Step",
                      sub: "You started the journey.",
                      colorScheme: colorScheme,
                      isDark: isDark,
                    ),
                  if (_totalMoods >= 10)
                    _buildUnlockedMilestone(
                      icon: Icons.sentiment_satisfied_alt,
                      title: "Mood Tracker",
                      sub: "Logged your first 10 moods.",
                      isGreenCard: false,
                      colorScheme: colorScheme,
                      isDark: isDark,
                    ),

                  _buildLockedMilestone(
                    icon: Icons.calendar_month,
                    title: "First Month",
                    sub: "Complete 30 days of tracking.",
                    progress: (_totalMoods / 30).clamp(0.0, 1.0),
                    progressLabel: "$_totalMoods/30 DAYS",
                    isLocked: _totalMoods < 30,
                    colorScheme: colorScheme,
                    isDark: isDark,
                  ),
                  _buildLockedMilestone(
                    icon: Icons.stars,
                    title: "Year One",
                    sub: "Complete 365 days streak.",
                    progress: (_currentStreak / 365).clamp(0.0, 1.0),
                    progressLabel: "$_currentStreak/365",
                    isLocked: _currentStreak < 365,
                    colorScheme: colorScheme,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildStatBox(
    String label,
    String value,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          // Use specific dark surface if dark, else standard surface
          color: isDark ? colorScheme.surface : colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.4),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnlockedMilestone({
    required IconData icon,
    required String title,
    required String sub,
    required ColorScheme colorScheme,
    required bool isDark,
    bool isGreenCard = true,
  }) {
    Color bgColor;
    Color iconColor;
    Color textColor;
    Color subTextColor;
    Color checkColor;

    if (isGreenCard) {
      bgColor = colorScheme.primary;
      iconColor =
          Colors.black; // Green card always black text/icon for contrast
      textColor = Colors.black;
      subTextColor = Colors.black54;
      checkColor = Colors.black;
    } else {
      // Non-green unlocked card (e.g. gray/surface)
      bgColor = isDark ? const Color(0xFF161B16) : colorScheme.surface;
      iconColor = colorScheme.primary;
      textColor = colorScheme.onSurface;
      subTextColor = colorScheme.onSurface.withOpacity(0.54);
      checkColor = colorScheme.primary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: (!isGreenCard && !isDark)
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isGreenCard
                ? Colors.black12
                : colorScheme.onSurface.withOpacity(0.05),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.check_circle, size: 14, color: checkColor),
                  ],
                ),
                Text(sub, style: TextStyle(fontSize: 12, color: subTextColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockedMilestone({
    required IconData icon,
    required String title,
    required String sub,
    required ColorScheme colorScheme,
    required bool isDark,
    double? progress,
    String? progressLabel,
    bool isLocked = true,
  }) {
    if (!isLocked) return const SizedBox.shrink();

    final cardColor = isDark
        ? const Color(0xFF161B16).withOpacity(0.5)
        : colorScheme.surface.withOpacity(
            0.6,
          ); // Slightly faded in light mode too? Or just surface
    final contentColor = colorScheme.onSurface.withOpacity(0.3);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.onSurface.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: colorScheme.onSurface.withOpacity(0.05),
                child: Icon(icon, color: contentColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                    Text(
                      sub,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurface.withOpacity(0.24),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.lock_outline, color: contentColor, size: 20),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "PROGRESS",
                  style: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.24),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  progressLabel!,
                  style: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.4),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: colorScheme.onSurface.withOpacity(0.05),
                valueColor: AlwaysStoppedAnimation(
                  colorScheme.primary,
                ), // Use primary instead of hardcoded 2E7D32
                minHeight: 6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
