import 'package:delight/core/providers/data_provider.dart';
import 'package:delight/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NewGoalPage extends StatefulWidget {
  const NewGoalPage({super.key});

  @override
  State<NewGoalPage> createState() => _NewGoalPageState();
}

class _NewGoalPageState extends State<NewGoalPage> {
  final TextEditingController _goalController = TextEditingController();
  final StorageService _storage = StorageService();

  double _dotEstimation = 30;
  String _selectedCategory = 'HEALTH';
  String _selectedFrequency = 'Daily';
  bool _isLoading = false;

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _createGoal() async {
    if (_goalController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter a goal name")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Get existing goals
      final goals = await _storage.getGoals();

      // Add new goal
      goals.add({
        "title": _goalController.text,
        "isCompleted": false,
        "category": _selectedCategory,
        "frequency": _selectedFrequency,
        "daysEstimated": _dotEstimation.toInt(),
        "createdAt": DateTime.now().toIso8601String(),
      });

      // Save updated list
      await _storage.saveGoals(goals);

      if (mounted) {
        // Notify app-wide listeners (like HomeScreen) to refresh
        context.read<DataProvider>().notifyDataChanged();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Goal created successfully!")),
        );
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error saving goal: $e")));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: colorScheme.onSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "New Goal",
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("GOAL NAME", colorScheme),
            _buildTextField("e.g., Learn Piano", colorScheme),
            const SizedBox(height: 32),

            _buildLabel("CATEGORY", colorScheme),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCategoryItem(
                  Icons.fitness_center,
                  "HEALTH",
                  colorScheme.primary,
                  colorScheme,
                ),
                _buildCategoryItem(
                  Icons.school,
                  "SKILLS",
                  Colors.blueAccent,
                  colorScheme,
                ),
                _buildCategoryItem(
                  Icons.person,
                  "PERSONAL",
                  Colors.purpleAccent,
                  colorScheme,
                ),
                _buildCategoryItem(
                  Icons.work,
                  "WORK",
                  Colors.orangeAccent,
                  colorScheme,
                ),
              ],
            ),
            const SizedBox(height: 32),

            _buildLabel("FREQUENCY", colorScheme),
            const SizedBox(height: 16),
            _buildFrequencySelector(colorScheme),
            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLabel("DOT ESTIMATION", colorScheme),
                Text(
                  "${_dotEstimation.toInt()} DOTS",
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: colorScheme.onSurface.withOpacity(0.2),
                inactiveTrackColor: colorScheme.onSurface.withOpacity(0.1),
                thumbColor: colorScheme.primary,
                overlayColor: colorScheme.primary.withOpacity(0.2),
                trackHeight: 4,
              ),
              child: Slider(
                value: _dotEstimation,
                min: 1,
                max: 365,
                onChanged: (val) => setState(() => _dotEstimation = val),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "1 DAY",
                  style: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.3),
                    fontSize: 10,
                  ),
                ),
                Text(
                  "1 YEAR",
                  style: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.3),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            _buildQuoteCard(colorScheme),
            const SizedBox(height: 40),

            _buildCreateButton(colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, ColorScheme colorScheme) {
    return Text(
      text,
      style: TextStyle(
        color: colorScheme.onSurface.withOpacity(0.4),
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildTextField(String hint, ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
      ),
      child: TextField(
        controller: _goalController,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.2)),
          border: InputBorder.none,
        ),
        style: TextStyle(color: colorScheme.onSurface),
      ),
    );
  }

  Widget _buildCategoryItem(
    IconData icon,
    String label,
    Color color,
    ColorScheme colorScheme,
  ) {
    bool isSelected = _selectedCategory == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = label),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              shape: BoxShape.circle,
              border: isSelected ? Border.all(color: color, width: 2) : null,
            ),
            child: Icon(
              icon,
              color: isSelected
                  ? color
                  : colorScheme.onSurface.withOpacity(0.2),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? colorScheme.onSurface
                  : colorScheme.onSurface.withOpacity(0.2),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrequencySelector(ColorScheme colorScheme) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: ["Daily", "Weekly", "One-time"].map((type) {
          bool isSelected = _selectedFrequency == type;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedFrequency = type),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.onSurface.withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  type,
                  style: TextStyle(
                    color: isSelected
                        ? colorScheme.onSurface
                        : colorScheme.onSurface.withOpacity(0.4),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildQuoteCard(ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.primary.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "\"Small progress every day leads to massive results.\"",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: colorScheme.onSurface.withOpacity(0.6),
          fontStyle: FontStyle.italic,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildCreateButton(ColorScheme colorScheme) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _createGoal,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.black)
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.black, size: 20),
                  SizedBox(width: 10),
                  Text(
                    "Create Goal",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
