import 'package:delight/core/providers/data_provider.dart';
import 'package:delight/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class DailyReflectionPage extends StatefulWidget {
  final DateTime date;
  final int dayOfYear;
  final int totalDays;

  const DailyReflectionPage({
    super.key,
    required this.date,
    this.dayOfYear = 1,
    this.totalDays = 365,
  });

  @override
  State<DailyReflectionPage> createState() => _DailyReflectionPageState();
}

class _DailyReflectionPageState extends State<DailyReflectionPage> {
  final StorageService _storage = StorageService();
  final TextEditingController _noteController = TextEditingController();
  String _selectedMood = "Neutral";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _storage.getMood(widget.date);
    if (mounted) {
      setState(() {
        if (data != null) {
          _selectedMood = data['mood'] ?? "Neutral";
          _noteController.text = data['note'] ?? "";
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _saveData() async {
    await _storage.saveMood(widget.date, _selectedMood, _noteController.text);

    if (mounted) {
      context.read<DataProvider>().notifyDataChanged();
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag Handle
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),

                // Day counter badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "DAY ${widget.dayOfYear} OF ${widget.totalDays}",
                    style: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.6),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Main Date Title
                Text(
                  DateFormat('MMM d, yyyy').format(widget.date),
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),

                Text(
                  "HOW'S YOUR ENERGY TODAY?",
                  style: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.5),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 24),

                // Energy Selection Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildEnergyOption(
                      Icons.sentiment_very_satisfied,
                      "Happy",
                      colorScheme,
                    ),
                    _buildEnergyOption(
                      Icons.sentiment_neutral,
                      "Neutral",
                      colorScheme,
                    ),
                    _buildEnergyOption(
                      Icons.sentiment_very_dissatisfied,
                      "Sad",
                      colorScheme,
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Text Input Area
                Container(
                  height: 150,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Stack(
                    children: [
                      TextField(
                        controller: _noteController,
                        maxLines: null,
                        style: TextStyle(color: colorScheme.onSurface),
                        decoration: InputDecoration(
                          hintText: "Write something about today...",
                          hintStyle: TextStyle(
                            color: colorScheme.onSurface.withOpacity(0.3),
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Icon(
                          Icons.edit,
                          color: colorScheme.onSurface.withOpacity(0.3),
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _saveData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary, // Neon Green
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Save Reflection",
                          style: TextStyle(
                            color: Colors.black, // Keep black on neon green
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.check, color: Colors.black, size: 20),
                      ],
                    ),
                  ),
                ),
                // Add padding for keyboard
                SizedBox(
                  height: MediaQuery.of(context).viewInsets.bottom > 0
                      ? MediaQuery.of(context).viewInsets.bottom + 20
                      : 0,
                ),
              ],
            ),
    );
  }

  Widget _buildEnergyOption(
    IconData icon,
    String label,
    ColorScheme colorScheme,
  ) {
    bool isSelected = _selectedMood == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedMood = label),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.onSurface.withOpacity(0.05),
              border: isSelected
                  ? Border.all(color: colorScheme.primary, width: 2)
                  : null,
            ),
            child: Icon(
              icon,
              size: 32,
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.onSurface.withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.onSurface.withOpacity(0.3),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
