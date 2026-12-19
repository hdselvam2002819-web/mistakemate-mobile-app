import 'package:flutter/foundation.dart';

// Manages the selected destination in the bottom navigation bar.
class NavigationProvider extends ChangeNotifier {
  int _selectedIndex = 0;

  // Provides the currently selected navigation index.
  int get selectedIndex {
    return _selectedIndex;
  }

  // Changes the selected screen and updates listening widgets.
  void selectPage(int index) {
    // Prevents invalid navigation indexes.
    if (index < 0 || index > 3) {
      return;
    }

    // Avoids unnecessary updates when the same page is selected.
    if (_selectedIndex == index) {
      return;
    }

    _selectedIndex = index;

    notifyListeners();
  }
}
