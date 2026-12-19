import 'mistake.dart';

class MistakeSnapshot {
  final List<Mistake> mistakes;
  final bool isFromCache;
  final bool hasPendingWrites;

  const MistakeSnapshot({
    required this.mistakes,
    required this.isFromCache,
    required this.hasPendingWrites,
  });
}
