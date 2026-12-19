import 'package:flutter_test/flutter_test.dart';

import 'package:mistakemate/domain/entities/mistake.dart';
import 'package:mistakemate/domain/usecases/revision_use_case.dart';
import 'package:mistakemate/domain/usecases/progress_use_case.dart';

// Creates sample mistake records for unit testing.
Mistake createTestMistake({
  String id = '1',
  String subject = 'Mathematics',
  String topic = 'Algebra',
  String category = 'Conceptual error',
  int difficulty = 3,
  int confidence = 1,
  String status = Mistake.unresolved,
}) {
  return Mistake(
    id: id,
    subject: subject,
    topic: topic,
    category: category,
    description: 'Sample mistake description',
    correction: 'Sample mistake correction',
    difficulty: difficulty,
    confidence: confidence,
    status: status,
    createdAt: DateTime(2026, 12, 20),
    updatedAt: DateTime(2026, 12, 20),
  );
}

void main() {
  final revisionUseCase = RevisionUseCase();
  final progressUseCase = ProgressUseCase();

  group('Smart Revision Algorithm Tests', () {
    test('REV-UT-01: Calculates mistake scores correctly', () {
      final hardMistake = createTestMistake(difficulty: 3, confidence: 1);

      final mediumMistake = createTestMistake(difficulty: 2, confidence: 2);

      final easyMistake = createTestMistake(difficulty: 1, confidence: 3);

      expect(revisionUseCase.calculateMistakeScore(hardMistake), 7);

      expect(revisionUseCase.calculateMistakeScore(mediumMistake), 5);

      expect(revisionUseCase.calculateMistakeScore(easyMistake), 3);
    });

    test('REV-UT-02: Mastered mistakes receive zero score', () {
      final mistake = createTestMistake(status: Mistake.mastered);

      expect(revisionUseCase.calculateMistakeScore(mistake), 0);
    });

    test('REV-UT-03: Priority boundaries are correct', () {
      expect(revisionUseCase.getPriority(7), 'Low');
      expect(revisionUseCase.getPriority(8), 'Medium');
      expect(revisionUseCase.getPriority(14), 'Medium');
      expect(revisionUseCase.getPriority(15), 'High');
    });

    test('REV-UT-04: Related mistakes are grouped correctly', () {
      final mistakes = [
        createTestMistake(id: '1'),
        createTestMistake(
          id: '2',
          subject: ' mathematics ',
          topic: ' algebra ',
          difficulty: 2,
          confidence: 2,
          status: Mistake.practicing,
        ),
      ];

      final recommendations = revisionUseCase.generateRecommendations(mistakes);

      expect(recommendations.length, 1);
      expect(recommendations.first.subject, 'Mathematics');
      expect(recommendations.first.topic, 'Algebra');
      expect(recommendations.first.pendingCount, 2);
      expect(recommendations.first.score, 12);
      expect(recommendations.first.priority, 'Medium');
    });

    test('REV-UT-05: Mastered mistakes are excluded', () {
      final mistakes = [
        createTestMistake(id: '1'),
        createTestMistake(id: '2', status: Mistake.mastered),
      ];

      final recommendations = revisionUseCase.generateRecommendations(mistakes);

      expect(recommendations.length, 1);
      expect(recommendations.first.pendingCount, 1);
      expect(recommendations.first.score, 7);
    });

    test('REV-UT-06: Recommendations are sorted by score', () {
      final mistakes = [
        createTestMistake(
          id: '1',
          subject: 'Chemistry',
          topic: 'Bonding',
          difficulty: 2,
          confidence: 2,
        ),
        createTestMistake(id: '2'),
        createTestMistake(id: '3'),
        createTestMistake(id: '4'),
      ];

      final recommendations = revisionUseCase.generateRecommendations(mistakes);

      expect(recommendations.length, 2);
      expect(recommendations.first.subject, 'Mathematics');
      expect(recommendations.first.score, 21);
      expect(recommendations.first.priority, 'High');
      expect(recommendations.last.subject, 'Chemistry');
      expect(recommendations.last.score, 5);
    });

    test('REV-UT-07: Empty and fully mastered lists are handled', () {
      expect(revisionUseCase.generateRecommendations([]), isEmpty);

      final mistakes = [createTestMistake(status: Mistake.mastered)];

      expect(revisionUseCase.generateRecommendations(mistakes), isEmpty);
    });
  });

  group('Learning Progress Algorithm Tests', () {
    test('PROG-UT-01: Empty records produce zero progress', () {
      final progress = progressUseCase.calculateProgress([]);

      expect(progress.totalMistakes, 0);
      expect(progress.masteredMistakes, 0);
      expect(progress.pendingMistakes, 0);
      expect(progress.recoveryRate, 0.0);
      expect(progress.recoveryBySubject, isEmpty);
      expect(progress.categoryCounts, isEmpty);
    });

    test('PROG-UT-02: Overall recovery is calculated correctly', () {
      final mistakes = [
        createTestMistake(id: '1', status: Mistake.mastered),
        createTestMistake(id: '2'),
        createTestMistake(id: '3', status: Mistake.practicing),
        createTestMistake(id: '4', status: Mistake.mastered),
      ];

      final progress = progressUseCase.calculateProgress(mistakes);

      expect(progress.totalMistakes, 4);
      expect(progress.masteredMistakes, 2);
      expect(progress.pendingMistakes, 2);
      expect(progress.recoveryRate, 50.0);
    });

    test('PROG-UT-03: Subject recovery is calculated correctly', () {
      final mistakes = [
        createTestMistake(id: '1', status: Mistake.mastered),
        createTestMistake(
          id: '2',
          subject: ' mathematics ',
          status: Mistake.mastered,
        ),
        createTestMistake(id: '3'),
        createTestMistake(id: '4', subject: 'Physics', topic: 'Mechanics'),
      ];

      final progress = progressUseCase.calculateProgress(mistakes);

      expect(progress.recoveryBySubject.length, 2);

      expect(
        progress.recoveryBySubject['Mathematics'],
        closeTo(66.6667, 0.001),
      );

      expect(progress.recoveryBySubject['Physics'], 0.0);
    });

    test('PROG-UT-04: Mistake categories are counted correctly', () {
      final mistakes = [
        createTestMistake(id: '1'),
        createTestMistake(id: '2'),
        createTestMistake(id: '3', category: 'Calculation error'),
        createTestMistake(id: '4', category: 'Careless mistake'),
      ];

      final progress = progressUseCase.calculateProgress(mistakes);

      expect(progress.categoryCounts['Conceptual error'], 2);
      expect(progress.categoryCounts['Calculation error'], 1);
      expect(progress.categoryCounts['Careless mistake'], 1);
    });

    test('PROG-UT-05: Fully mastered records produce 100% recovery', () {
      final mistakes = [
        createTestMistake(id: '1', status: Mistake.mastered),
        createTestMistake(id: '2', status: Mistake.mastered),
      ];

      final progress = progressUseCase.calculateProgress(mistakes);

      expect(progress.totalMistakes, 2);
      expect(progress.masteredMistakes, 2);
      expect(progress.pendingMistakes, 0);
      expect(progress.recoveryRate, 100.0);
      expect(progress.recoveryBySubject['Mathematics'], 100.0);
    });
  });
}
