import 'package:confetti/confetti.dart';
import 'package:delight/core/services/storage_service.dart';
import 'package:flutter/material.dart';

class YearRecapPage extends StatefulWidget {
  const YearRecapPage({super.key});

  @override
  State<YearRecapPage> createState() => _YearRecapPageState();
}

class _YearRecapPageState extends State<YearRecapPage> {
  late ConfettiController _confettiController;
  final StorageService _storage = StorageService();

  int _daysTracked = 0;
  int _bestStreak = 0;
  int _totalMoods = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    _loadData();
    _confettiController.play();
  }

  Future<void> _loadData() async {
    final moods = await _storage.getAllMoods();

    // Total Moods
    int total = moods.length;

    // Days Tracked (unique dates are basically the keys)
    int days = moods.length; // Assuming one mood per day logic max

    // Best Streak Calculation
    int best = 0;
    int current = 0;
    List<DateTime> dates = moods.keys.toList()..sort();

    if (dates.isNotEmpty) {
      current = 1;
      best = 1;
      for (int i = 0; i < dates.length - 1; i++) {
        final d1 = dates[i];
        final d2 = dates[i + 1];
        if (d2.difference(d1).inDays == 1) {
          current++;
        } else {
          current = 1;
        }
        if (current > best) {
          best = current;
        }
      }
    }

    if (mounted) {
      setState(() {
        _daysTracked = days;
        _totalMoods = total;
        _bestStreak = best;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    int currentYear = DateTime.now().year;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  // Close Button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: Icon(Icons.close, color: colorScheme.onSurface),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  // Milestone Header
                  Text(
                    "MILESTONE REACHED",
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "You completed",
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "the year ",
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: "$currentYear",
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Trophy Image
                  Container(
                    width: double.infinity,
                    height: 250,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      image: const DecorationImage(
                        image: NetworkImage(
                          'https://images.unsplash.com/photo-1578262825743-a4e402caab76?q=80&w=1000&auto=format&fit=crop',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Stats Row (Days & Streak)
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Row(
                          children: [
                            _buildSummaryBox(
                              icon: Icons.check_circle,
                              value: "$_daysTracked",
                              label: "DAYS TRACKED",
                              iconColor: colorScheme.primary,
                              colorScheme: colorScheme,
                            ),
                            const SizedBox(width: 16),
                            _buildSummaryBox(
                              icon: Icons.bolt,
                              value: "$_bestStreak",
                              label: "BEST STREAK",
                              iconColor: Colors.orangeAccent,
                              colorScheme: colorScheme,
                            ),
                          ],
                        ),
                  const SizedBox(height: 16),

                  // Moods Captured Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: colorScheme.onSurface.withOpacity(
                            0.05,
                          ),
                          child: const Icon(
                            Icons.favorite,
                            color: Colors.purpleAccent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "$_totalMoods",
                              style: TextStyle(
                                color: colorScheme.onSurface,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Moods Captured",
                              style: TextStyle(
                                color: colorScheme.onSurface.withOpacity(0.5),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        // Emoji badges
                        const Text("😊 😐 😞", style: TextStyle(fontSize: 20)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Share Button Tile
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.share,
                          color: colorScheme.onSurface.withOpacity(0.5),
                          size: 18,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "Share your $currentYear Recap",
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: colorScheme.onSurface.withOpacity(0.2),
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Start New Year Button
                  SizedBox(
                    width: double.infinity,
                    height: 65,
                    child: ElevatedButton(
                      onPressed: () {
                        _confettiController.play();
                        // Logic to reset year could go here if requested,
                        // for now just visual celebration
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 0,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Celebrate",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.celebration, color: Colors.black),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Welcome to ${currentYear + 1}. Let's make it count.",
                    style: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.3),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Confetti Widget
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [
                colorScheme.primary,
                Colors.blueAccent,
                Colors.pinkAccent,
                Colors.orangeAccent,
                Colors.white,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBox({
    required IconData icon,
    required String value,
    required String label,
    required Color iconColor,
    required ColorScheme colorScheme,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: iconColor.withOpacity(0.1),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
