import 'dart:async';
import 'package:animations/animations.dart';
import 'package:delight/features/reflection/daily_reflection_page.dart';
import 'package:delight/features/goals/monthly_objective_page.dart';
import 'package:delight/core/providers/data_provider.dart';
import 'package:delight/features/motivation/pro_active_motivation_page.dart';
import 'package:delight/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final StorageService _storage = StorageService();
  late Timer _timer;
  DateTime _now = DateTime.now();
  int _totalDays = 365;
  int _dayOfYear = 0;
  bool _is24HourFormat = false; // Default to 12h

  // Goal of the Year Data
  String _goalTitle = "Run a Marathon";
  double _goalProgress = 0.25;
  DateTime _goalDate = DateTime(2026, 11, 15);
  int _lastUpdateCount = -1;

  @override
  void initState() {
    super.initState();
    _loadData();
    _updateTime(); // Initial call to set _now, _totalDays, _dayOfYear
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _updateTime()); // Update time every second
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dataProvider = Provider.of<DataProvider>(context);
    if (dataProvider.updateCount != _lastUpdateCount) {
      _lastUpdateCount = dataProvider.updateCount;
      _loadData();
    }
  }

  Future<void> _loadData() async {
    // Load Settings
    bool is24 = await _storage.getIs24HourFormat();

    // Load Goal Title (keep title manual, but progress automatic)
    Map<String, dynamic>? goalData = await _storage.getGoalOfYear();

    // Load Monthly Goals for automatic progress
    List<Map<String, dynamic>> goals = await _storage.getGoals();
    double computedProgress = 0.0;
    if (goals.isNotEmpty) {
      int completed = goals.where((g) => g['isCompleted'] == true).length;
      computedProgress = completed / goals.length;
    }

    if (mounted) {
      setState(() {
        _is24HourFormat = is24;
        if (goalData != null) {
          _goalTitle = goalData['title'] ?? "Run a Marathon";
          // _goalProgress = computedProgress; // Overwrite manual progress
          if (goalData['date'] != null) {
            _goalDate = DateTime.parse(goalData['date']);
          }
        }
        _goalProgress = computedProgress;
      });
    }
  }

  Future<void> _editGoalOfYear() async {
    // Simple dialog to edit title and progress
    TextEditingController titleController = TextEditingController(
      text: _goalTitle,
    );

    final colorScheme = Theme.of(context).colorScheme;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorScheme.surface,
        title: Text(
          "Edit Yearly Goal",
          style: TextStyle(color: colorScheme.onSurface),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Goal Title",
                labelStyle: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: colorScheme.onSurface.withOpacity(0.2),
                  ),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: colorScheme.primary),
                ),
              ),
              style: TextStyle(color: colorScheme.onSurface),
            ),
            const SizedBox(height: 16),
            Text(
              "Progress is calculated automatically from your Monthly Objectives.",
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(color: colorScheme.onSurface.withOpacity(0.5)),
            ),
          ),
          TextButton(
            onPressed: () async {
              setState(() {
                _goalTitle = titleController.text;
                // Progress is now automatic, do not manual set
              });

              // Save to storage
              await _storage.saveGoalOfYear({
                'title': _goalTitle,
                'progress':
                    _goalProgress, // Will be 0.0 or calculated, but storage might ignore it on load now
                'date': _goalDate.toIso8601String(),
              });

              Navigator.pop(context);
            },
            child: Text("Save", style: TextStyle(color: colorScheme.primary)),
          ),
        ],
      ),
    );
  }

  void _updateTime() {
    _now = DateTime.now();
    _totalDays = DateTime(_now.year, 2, 29).month == 2 ? 366 : 365;
    _dayOfYear = int.parse(DateFormat("D").format(_now));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double progress = (_dayOfYear / _totalDays);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat(
                          _is24HourFormat ? 'HH:mm' : 'h:mm a',
                        ).format(_now),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('EEEE, MMM d, y').format(_now).toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${(progress * 100).toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        'YEAR COMPLETED',
                        style: TextStyle(
                          color: colorScheme.onSurface.withOpacity(0.5),
                          fontSize: 10,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: colorScheme.onSurface.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Contribution Grid (Year Dots)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 26,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                ),
                itemCount: _totalDays,
                itemBuilder: (context, index) {
                  int dayNum = index + 1;
                  bool isPast = dayNum < _dayOfYear;
                  bool isToday = dayNum == _dayOfYear;

                  Color color = isPast
                      ? colorScheme.primary
                      : (isToday ? colorScheme.primary : Colors.transparent);

                  return GestureDetector(
                    onTap: () {
                      DateTime estimatedDate = DateTime(
                        _now.year,
                      ).add(Duration(days: index));

                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => DailyReflectionPage(
                          date: estimatedDate,
                          dayOfYear: dayNum,
                          totalDays: _totalDays,
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isPast
                            ? color
                            : (isToday ? color : Colors.transparent),
                        border: isPast
                            ? null
                            : Border.all(
                                color: isToday
                                    ? colorScheme.primary
                                    : colorScheme.onSurface.withOpacity(0.1),
                                width: isToday ? 0 : 1.5,
                              ),
                        boxShadow: isToday
                            ? [
                                BoxShadow(
                                  color: colorScheme.primary.withOpacity(0.6),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),

              // Live Stat Cards (Countdown)
              _buildCountdownRow(colorScheme),
              const SizedBox(height: 20),
              _LiveDayCountdown(now: _now),

              // Goal of the Year
              Text(
                'Focus',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 15),
              _buildMarathonCard(colorScheme),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ProactiveMotivationPage(),
            ),
          );
        },
        backgroundColor: colorScheme.primary,
        icon: const Icon(Icons.auto_awesome, color: Colors.black, size: 20),
        label: const Text(
          'Best Ideas',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildCountdownRow(ColorScheme colorScheme) {
    DateTime endOfYear = DateTime(_now.year + 1, 1, 1);
    Duration remaining = endOfYear.difference(_now);
    int days = remaining.inDays;

    return Row(
      children: [
        // Year Countdown
        Expanded(child: _buildStatCard('${days}', 'Days Left', colorScheme)),
        const SizedBox(width: 15),
        Expanded(
          child: _buildStatCard(
            '${(days / 7).floor()}',
            'Weeks Left',
            colorScheme,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _buildStatCard(
            '${(days / 30).floor()}',
            'Months Left',
            colorScheme,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String value, String label, ColorScheme colorScheme) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: colorScheme.primary.withOpacity(isDark ? 0.1 : 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: colorScheme.onSurface.withOpacity(0.5),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarathonCard(ColorScheme colorScheme) {
    return OpenContainer(
      closedElevation: 0,
      openElevation: 0,
      closedColor: Colors.transparent,
      openColor: colorScheme.surface,
      transitionDuration: const Duration(milliseconds: 500),
      openBuilder: (context, _) => const MonthlyObjectivePage(),
      onClosed: (_) => _loadData(),
      closedBuilder: (context, openContainer) {
        bool isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            border: Border.all(
              color: colorScheme.primary.withOpacity(isDark ? 0.1 : 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
            color: isDark ? const Color(0xFF0A120A) : colorScheme.surface,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Tag & Icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(
                        0.2,
                      ), // Darker green
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "GOAL OF ${_goalDate.year}",
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.05)
                          : Colors.black.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.directions_run,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                _goalTitle,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              // Subtitle (Date + Location Placeholder)
              Text(
                "${DateFormat('MMM d').format(_goalDate)} • Berlin, Germany",
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.5),
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 30),

              // Progress Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        "Current Progress",
                        style: TextStyle(
                          color: colorScheme.onSurface.withOpacity(0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "${(_goalProgress * 100).toInt()}%",
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _goalProgress,
                  minHeight: 8,
                  backgroundColor: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.05),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colorScheme.primary,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Update Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _editGoalOfYear, // Opens the edit dialog
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? Colors.white.withOpacity(0.05)
                        : Colors.black.withOpacity(0.05),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Update Progress",
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: colorScheme.onSurface,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LiveSecondsCard extends StatefulWidget {
  final DateTime endOfYear;
  const _LiveSecondsCard({required this.endOfYear});

  @override
  State<_LiveSecondsCard> createState() => _LiveSecondsCardState();
}

class _LiveSecondsCardState extends State<_LiveSecondsCard> {
  late Timer _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _update();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _update());
  }

  void _update() {
    if (!mounted) return;
    setState(() {
      _seconds = widget.endOfYear.difference(DateTime.now()).inSeconds % 60;
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: colorScheme.primary.withOpacity(isDark ? 0.1 : 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$_seconds',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Seconds Left',
            style: TextStyle(color: colorScheme.primary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _LiveDayCountdown extends StatefulWidget {
  final DateTime now;
  const _LiveDayCountdown({required this.now});

  @override
  State<_LiveDayCountdown> createState() => _LiveDayCountdownState();
}

class _LiveDayCountdownState extends State<_LiveDayCountdown> {
  late Timer _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _update();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _update());
  }

  void _update() {
    if (!mounted) return;
    final now = DateTime.now();
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    setState(() {
      _remaining = endOfDay.difference(now);
      if (_remaining.isNegative) _remaining = Duration.zero;
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "TODAY ENDS IN",
          style: TextStyle(
            color: colorScheme.primary,
            fontSize: 10,
            letterSpacing: 1,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildUnit(_remaining.inHours, "HRS", colorScheme),
            const SizedBox(width: 10),
            _buildUnit(_remaining.inMinutes % 60, "MIN", colorScheme),
            const SizedBox(width: 10),
            _buildUnit(_remaining.inSeconds % 60, "SEC", colorScheme),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildUnit(int value, String label, ColorScheme colorScheme) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0A120A) : colorScheme.surface,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: colorScheme.primary.withOpacity(isDark ? 0.1 : 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.1)
                  : Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              "$value".padLeft(2, '0'),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 8,
                color: colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
