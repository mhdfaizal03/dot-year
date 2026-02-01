import 'package:delight/core/providers/data_provider.dart';
import 'package:delight/features/goals/new_goal_page.dart';
import 'package:delight/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProactiveMotivationPage extends StatefulWidget {
  const ProactiveMotivationPage({super.key});

  @override
  State<ProactiveMotivationPage> createState() =>
      _ProactiveMotivationPageState();
}

class _ProactiveMotivationPageState extends State<ProactiveMotivationPage> {
  final StorageService _storage = StorageService();

  final List<Map<String, dynamic>> _suggestions = [
    {
      "icon": Icons.school,
      "title": "Complete 3 online courses",
      "tag": "SKILL UP",
      "details": "Requires ~4 hours per week until October.",
      "color": Colors.blueAccent,
    },
    {
      "icon": Icons.fitness_center,
      "title": "Run a Half Marathon",
      "tag": "HEALTH",
      "details": "Train 3 times a week. You can do this!",
      "color": Colors.orangeAccent,
    },
    {
      "icon": Icons.book,
      "title": "Read 12 Books",
      "tag": "MINDSET",
      "details": "One book a month. Expand your horizons.",
      "color": Colors.purpleAccent,
    },
    {
      "icon": Icons.code,
      "title": "Build a Side Project",
      "tag": "CAREER",
      "details": "Dedicate weekends to shipping something new.",
      "color": Colors.greenAccent,
    },
  ];

  int _currentIndex = 0;

  void _nextSuggestion() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _suggestions.length;
    });
  }

  Future<void> _addToGoals(Map<String, dynamic> suggestion) async {
    try {
      final goals = await _storage.getGoals();

      goals.add({
        "title": suggestion['title'],
        "isCompleted": false,
        "category": suggestion['tag'],
        "createdAt": DateTime.now().toIso8601String(),
      });

      await _storage.saveGoals(goals);

      if (mounted) {
        context.read<DataProvider>().notifyDataChanged();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Added '${suggestion['title']}' to your goals!"),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Failed to add goal: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggestion = _suggestions[_currentIndex];
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
        title: Column(
          children: [
            Text(
              "AI ASSISTANT",
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              "Proactive Motivation",
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          children: [
            // Smart Analysis Chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: colorScheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    color: colorScheme.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "SMART ANALYSIS",
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Countdown Header
            Text(
              "You still have",
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  "284",
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 72,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "days left",
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              "Based on your current pace and available time, I've curated these high-impact goals for you.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),

            // Hero Image Card
            Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://images.unsplash.com/photo-1545239351-ef35f43d514b?q=80&w=1000&auto=format&fit=crop',
                  ),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black45,
                    BlendMode.darken,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "2026 Potential",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Make every day count",
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Curated Suggestions List
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "CURATED SUGGESTIONS",
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.3),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 20),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: _buildSuggestionCard(
                key: ValueKey<int>(_currentIndex),
                icon: suggestion["icon"],
                title: suggestion["title"],
                tag: suggestion["tag"],
                details: suggestion["details"],
                iconColor: suggestion["color"],
                colorScheme: colorScheme,
              ),
            ),

            const SizedBox(height: 15),

            // Secondary Action Button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: OutlinedButton.icon(
                onPressed: _nextSuggestion,
                icon: Icon(
                  Icons.refresh,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
                label: Text(
                  "Generate another suggestion",
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: colorScheme.onSurface.withOpacity(0.05),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionCard({
    Key? key,
    required IconData icon,
    required String title,
    required String tag,
    required String details,
    required Color iconColor,
    required ColorScheme colorScheme,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: iconColor.withOpacity(0.1),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          tag,
                          style: TextStyle(
                            color: iconColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      details,
                      style: TextStyle(
                        color: colorScheme.onSurface.withOpacity(0.5),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Add to Goals Button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () => _addToGoals(_suggestions[_currentIndex]),
              icon: const Icon(Icons.add_circle, color: Colors.black),
              label: const Text(
                "Add to Goals",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NewGoalPage()),
                );
              },
              icon: const Icon(Icons.add_circle, color: Colors.black),
              label: const Text(
                "Add New Goals",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
