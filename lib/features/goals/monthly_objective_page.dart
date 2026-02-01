import 'package:delight/core/providers/data_provider.dart';
import 'package:delight/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class MonthlyObjectivePage extends StatefulWidget {
  const MonthlyObjectivePage({super.key});

  @override
  State<MonthlyObjectivePage> createState() => _MonthlyObjectivePageState();
}

class _MonthlyObjectivePageState extends State<MonthlyObjectivePage> {
  final StorageService _storage = StorageService();
  List<Map<String, dynamic>> _goals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final goals = await _storage.getGoals();
    if (mounted) {
      setState(() {
        _goals = goals;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveGoals() async {
    await _storage.saveGoals(_goals);
    if (mounted) {
      // Notify HomeScreen to update its automatic progress calculation
      context.read<DataProvider>().notifyDataChanged();
    }
  }

  void _toggleGoal(int index) {
    setState(() {
      _goals[index]["isCompleted"] = !_goals[index]["isCompleted"];
    });
    _saveGoals();
  }

  void _addGoal(String title) {
    setState(() {
      _goals.add({"title": title, "isCompleted": false});
    });
    _saveGoals();
  }

  void _deleteGoal(int index) {
    setState(() {
      _goals.removeAt(index);
    });
    _saveGoals();
  }

  @override
  Widget build(BuildContext context) {
    String currentMonth = DateFormat('MMMM yyyy').format(DateTime.now());
    int completedCount = _goals.where((g) => g["isCompleted"]).length;
    double progress = _goals.isEmpty ? 0 : completedCount / _goals.length;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.arrow_back,
                      color: colorScheme.onSurface,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    currentMonth,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "$completedCount of ${_goals.length} goals completed",
                    style: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.5),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: colorScheme.onSurface.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Goals List
              _isLoading
                  ? const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : Expanded(
                      child: ListView.builder(
                        itemCount:
                            _goals.length +
                            1, // +1 for the "Add" button at the end
                        itemBuilder: (context, index) {
                          if (index == _goals.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: Center(
                                child: TextButton.icon(
                                  onPressed: _showAddGoalDialog,
                                  icon: Icon(
                                    Icons.add_circle_outline,
                                    color: colorScheme.primary,
                                  ),
                                  label: Text(
                                    "Add mini goal",
                                    style: TextStyle(
                                      color: colorScheme.primary,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }

                          final goal = _goals[index];
                          return Dismissible(
                            key: Key(goal["title"] + index.toString()),
                            direction: DismissDirection.endToStart,
                            onDismissed: (direction) {
                              _deleteGoal(index);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Goal deleted")),
                              );
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: Colors.redAccent.withOpacity(0.2),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.redAccent,
                              ),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: colorScheme.surface,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ListTile(
                                leading: Transform.scale(
                                  scale: 1.2,
                                  child: Checkbox(
                                    value: goal["isCompleted"],
                                    onChanged: (_) => _toggleGoal(index),
                                    activeColor: colorScheme.primary,
                                    checkColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    side: BorderSide(
                                      color: colorScheme.onSurface.withOpacity(
                                        0.3,
                                      ),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  goal["title"],
                                  style: TextStyle(
                                    color: colorScheme.onSurface,
                                    fontSize: 16,
                                    decoration: goal["isCompleted"]
                                        ? TextDecoration.lineThrough
                                        : null,
                                    decorationColor: colorScheme.onSurface
                                        .withOpacity(0.5),
                                  ),
                                ),
                                // Removed edit icon for simplicity/focus, added Dismissible for delete
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddGoalDialog() {
    TextEditingController controller = TextEditingController();
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorScheme.surface,
        title: Text("New Goal", style: TextStyle(color: colorScheme.onSurface)),
        content: TextField(
          controller: controller,
          style: TextStyle(color: colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: "Enter your goal...",
            hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.5)),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: colorScheme.onSurface.withOpacity(0.1),
              ),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colorScheme.primary),
            ),
          ),
          autofocus: true,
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
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _addGoal(controller.text);
                Navigator.pop(context);
              }
            },
            child: Text("Add", style: TextStyle(color: colorScheme.primary)),
          ),
        ],
      ),
    );
  }
}
