import 'package:flutter/foundation.dart';

// Manages the search and filtering selections in the mistake library.
class LibraryFilterProvider extends ChangeNotifier {
  String search = '';
  String? subject;
  String? status;
  String? category;

  void changeSearch(String value) {
    search = value;
    notifyListeners();
  }

  void changeSubject(String? value) {
    subject = value;
    notifyListeners();
  }

  void changeStatus(String? value) {
    status = value;
    notifyListeners();
  }

  void changeCategory(String? value) {
    category = value;
    notifyListeners();
  }

  // Restores the library to its original unfiltered state.
  void clearFilters() {
    search = '';
    subject = null;
    status = null;
    category = null;

    notifyListeners();
  }
}

// Manages the selections used by both Add and Edit Mistake forms.
class MistakeFormProvider extends ChangeNotifier {
  String? category;
  int difficulty;
  int confidence;

  // New mistakes use medium difficulty and confidence by default.
  // Existing mistakes use their previously saved values.
  MistakeFormProvider({
    this.category,
    this.difficulty = 2,
    this.confidence = 2,
  });

  void changeCategory(String? value) {
    category = value;
    notifyListeners();
  }

  void changeDifficulty(int value) {
    difficulty = value;
    notifyListeners();
  }

  void changeConfidence(int value) {
    confidence = value;
    notifyListeners();
  }
}
