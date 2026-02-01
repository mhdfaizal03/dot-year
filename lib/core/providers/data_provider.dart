import 'package:flutter/material.dart';

class DataProvider extends ChangeNotifier {
  int _updateCount = 0;

  int get updateCount => _updateCount;

  void notifyDataChanged() {
    _updateCount++;
    notifyListeners();
  }
}
