import 'mistake.dart';

// Contains the student's mistake records and synchronisation information.
// Allows the application to monitor data updates without depending
// directly on Firebase-specific classes.
class MistakeSnapshot {
  final List<Mistake> mistakes;

  // Indicates whether the snapshot was obtained from the local cache.
  final bool isFromCache;

  // Indicates whether the snapshot contains local changes
  // that have not yet been acknowledged by the server.
  final bool hasPendingWrites;

  const MistakeSnapshot({
    required this.mistakes,
    required this.isFromCache,
    required this.hasPendingWrites,
  });
}
