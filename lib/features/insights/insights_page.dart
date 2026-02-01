import 'package:delight/core/providers/data_provider.dart';
import 'package:delight/core/services/storage_service.dart';
import 'package:delight/features/achievements/streaks_achievement_page.dart';
import 'year_recap_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  final StorageService _storage = StorageService();

  // Analytics State
  double _yearProgress = 0.0;
  int _daysCompleted = 0;
  int _daysRemaining = 0;

  int _currentStreak = 0;
  int _bestStreak = 0; // In a full app, this would be stored separately

  Map<String, int> _moodCounts = {"😊": 0, "😐": 0, "😞": 0};
  int _lastUpdateCount = -1;

  @override
  void initState() {
    super.initState();
    _calculateInsights();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dataProvider = Provider.of<DataProvider>(context);
    if (dataProvider.updateCount != _lastUpdateCount) {
      _lastUpdateCount = dataProvider.updateCount;
      _calculateInsights();
    }
  }

  Future<void> _calculateInsights() async {
    final now = DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final endOfYear = DateTime(now.year + 1, 1, 1);

    // Year Progress
    final totalDays = endOfYear.difference(startOfYear).inDays;
    final passed =
        now.difference(startOfYear).inDays + 1; // +1 to include today

    // Mood Analytics
    final moods = await _storage.getAllMoods();
    final streakData = await _storage.getStreakAnalytics();

    // Mood counts
    Map<String, int> counts = {"😊": 0, "😐": 0, "😞": 0};
    moods.values.forEach((data) {
      String m = data['mood'] ?? "";
      if (m == "Happy") {
        counts["😊"] = (counts["😊"] ?? 0) + 1;
      } else if (m == "Neutral") {
        counts["😐"] = (counts["😐"] ?? 0) + 1;
      } else if (m == "Sad") {
        counts["😞"] = (counts["😞"] ?? 0) + 1;
      }
    });

    if (mounted) {
      setState(() {
        _yearProgress = passed / totalDays;
        _daysCompleted = passed;
        _daysRemaining = totalDays - passed;
        _currentStreak = streakData['current'] ?? 0;
        _bestStreak = streakData['best'] ?? 0;
        _moodCounts = counts;
      });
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
          "Insights & Analytics",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "ANNUAL TRAJECTORY",
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                if (_yearProgress < 1.0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "Come back on Dec 31st to see your Year Recap!",
                        style: TextStyle(color: colorScheme.onSurface),
                      ),
                      backgroundColor: colorScheme.surface,
                    ),
                  );
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const YearRecapPage(),
                  ),
                );
              },
              child: _buildTrajectoryHeader(colorScheme),
            ),
            const SizedBox(height: 20),
            _buildLineChart(colorScheme),
            const SizedBox(height: 30),
            _buildLiveTracker(colorScheme),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildStreakCard(
                  context,
                  "CURRENT STREAK",
                  "$_currentStreak",
                  Icons.local_fire_department,
                  Colors.green,
                  true,
                  colorScheme,
                ),
                const SizedBox(width: 15),
                _buildStreakCard(
                  context,
                  "BEST STREAK",
                  "$_bestStreak",
                  Icons.emoji_events,
                  Colors.orange,
                  false,
                  colorScheme,
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildMoodDistribution(colorScheme),
            const SizedBox(height: 20),
            _buildScreenTime(colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildTrajectoryHeader(ColorScheme colorScheme) {
    return Row(
      children: [
        Text(
          "${(_yearProgress * 100).toStringAsFixed(1)}%",
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          "Year Progress",
          style: TextStyle(color: colorScheme.primary, fontSize: 14),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(Icons.trending_up, color: colorScheme.primary, size: 14),
              const SizedBox(width: 4),
              Text(
                "+2.4%", // This would be dynamic in a full real app comparing to last month
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLineChart(ColorScheme colorScheme) {
    return Column(
      children: [
        SizedBox(
          height: 120,
          width: double.infinity,
          child: CustomPaint(
            painter: TrajectoryPainter(colorScheme: colorScheme),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "JAN",
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontSize: 10,
              ),
            ),
            Text(
              "APR",
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontSize: 10,
              ),
            ),
            Text(
              "JUL",
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontSize: 10,
              ),
            ),
            Text(
              "OCT",
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontSize: 10,
              ),
            ),
            Text(
              "DEC",
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLiveTracker(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_month,
                    color: colorScheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Time Distribution",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              Text(
                "LIVE TRACKER",
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.5),
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _yearProgress,
              minHeight: 14,
              backgroundColor: colorScheme.onSurface.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation(colorScheme.primary),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSimpleStat(
                "COMPLETED",
                "$_daysCompleted",
                "days",
                colorScheme,
              ),
              _buildSimpleStat(
                "REMAINING",
                "$_daysRemaining",
                "days",
                colorScheme,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleStat(
    String label,
    String val,
    String unit,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colorScheme.onSurface.withOpacity(0.5),
            fontSize: 10,
            letterSpacing: 1,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              val,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              unit,
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStreakCard(
    BuildContext context,
    String title,
    String val,
    IconData icon,
    Color color,
    bool isClickable,
    ColorScheme colorScheme,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: isClickable
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StreaksAchievementsPage(),
                  ),
                );
              }
            : null,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                bottom: 0,
                child: Icon(
                  icon,
                  size: 40,
                  color: colorScheme.onSurface.withOpacity(0.05),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.5),
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        val,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Days",
                        style: TextStyle(
                          color: colorScheme.onSurface.withOpacity(0.5),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoodDistribution(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Mood Distribution",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              Text(
                "ALL TIME",
                style: TextStyle(color: colorScheme.primary, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMoodItem(
                "😊",
                "${_moodCounts['😊'] ?? 0}",
                colorScheme.primary,
                colorScheme,
              ),
              _buildMoodItem(
                "😐",
                "${_moodCounts['😐'] ?? 0}",
                Colors.yellow,
                colorScheme,
              ),
              _buildMoodItem(
                "😞",
                "${_moodCounts['😞'] ?? 0}",
                Colors.redAccent,
                colorScheme,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMoodItem(
    String emoji,
    String count,
    Color color,
    ColorScheme colorScheme,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 20)),
        ),
        const SizedBox(height: 8),
        Text(
          count,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildScreenTime(ColorScheme colorScheme) {
    // Placeholder for Screen Time as accessing real screen time requires platform channels/permissions
    return Container(
      padding: const EdgeInsets.all(20),
      // ... same as before
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "SCREEN TIME (Demo)",
            style: TextStyle(
              color: colorScheme.onSurface.withOpacity(0.5),
              fontSize: 10,
            ),
          ),
          // ... rest of the widget
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "34h 12m",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              CircleAvatar(
                radius: 18,
                backgroundColor: colorScheme.primary,
                child: const Icon(Icons.timer, color: Colors.black, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              double height = [20.0, 30.0, 15.0, 45.0, 60.0, 25.0, 20.0][index];
              return Container(
                width: 35,
                height: height,
                decoration: BoxDecoration(
                  color: index == 4
                      ? colorScheme.primary
                      : colorScheme.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Text(
            "Avg. 4h 53m per day this week",
            style: TextStyle(
              color: colorScheme.onSurface.withOpacity(0.5),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class TrajectoryPainter extends CustomPainter {
  final ColorScheme colorScheme;
  TrajectoryPainter({required this.colorScheme});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = colorScheme.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    path.moveTo(0, size.height * 0.8);
    path.cubicTo(
      size.width * 0.2,
      size.height * 0.4,
      size.width * 0.3,
      size.height * 0.6,
      size.width * 0.5,
      size.height * 0.2,
    );
    path.cubicTo(
      size.width * 0.7,
      size.height * 0.1,
      size.width * 0.8,
      size.height * 0.7,
      size.width,
      size.height * 0.3,
    );

    // Create shadow under line
    final shadowPath = Path.from(path);
    shadowPath.lineTo(size.width, size.height);
    shadowPath.lineTo(0, size.height);
    shadowPath.close();

    final shadowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [colorScheme.primary.withOpacity(0.2), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(shadowPath, shadowPaint);
    canvas.drawPath(path, paint);

    // Draw end point
    canvas.drawCircle(
      Offset(size.width, size.height * 0.3),
      5,
      Paint()..color = colorScheme.primary,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
