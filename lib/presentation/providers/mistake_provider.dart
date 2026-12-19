import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/mistake.dart';
import '../../domain/entities/mistake_snapshot.dart';
import '../../domain/entities/learning_progress.dart';
import '../../domain/entities/revision_recommendation.dart';
import '../../domain/usecases/mistake_use_cases.dart';
import '../../domain/usecases/revision_use_case.dart';
import '../../domain/usecases/progress_use_case.dart';
import 'auth_provider.dart';

// Manages mistake records, learning progress and revision recommendations.
// Communicates data and synchronisation changes to listening UI widgets.
class MistakeProvider extends ChangeNotifier {
  final MistakeUseCases useCases;
  final RevisionUseCase revisionUseCase;
  final ProgressUseCase progressUseCase;
  final AuthProvider authProvider;

  // Stores the mistake records currently available to the signed-in user.
  List<Mistake> _mistakes = [];

  // Identifies the user whose mistake records are being observed.
  String? _uid;

  // Identifies the current provider session to prevent outdated asynchronous
  // operations from affecting another user's data.
  int _session = 0;

  // Stores the current loading and Firestore synchronisation states.
  bool isLoading = false;
  bool isFromCache = true;
  bool hasPendingWrites = false;

  // Tracks write operations that have not yet completed.
  int pendingOperations = 0;

  // Indicates whether existing pending writes are being checked.
  bool checkingPendingWrites = false;

  // Stores errors separately for reading and writing mistake records.
  String? loadError;
  String? writeError;

  bool _disposed = false;

  // Maintains the real-time subscription to the user's mistake records.
  StreamSubscription<MistakeSnapshot>? _subscription;

  MistakeProvider(
    this.useCases,
    this.revisionUseCase,
    this.progressUseCase,
    this.authProvider,
  ) {
    // Observes authentication changes to load the correct user's records.
    authProvider.addListener(_onUserChanged);

    // Checks whether a user is already authenticated.
    _onUserChanged();
  }

  // Returns an unmodifiable list to prevent external modification
  // of the provider's internal mistake records.
  List<Mistake> get mistakes {
    return List.unmodifiable(_mistakes);
  }

  // Calculates learning progress using the currently available records.
  LearningProgress get progress {
    return progressUseCase.calculateProgress(_mistakes);
  }

  // Generates updated Smart Revision recommendations from current records.
  List<RevisionRecommendation> get recommendations {
    return revisionUseCase.generateRecommendations(_mistakes);
  }

  // Handles changes to the authenticated user.
  // Ensures that records from a previous user are not displayed.
  void _onUserChanged() {
    String? uid = authProvider.user?.uid;

    // Avoids restarting the subscription when the user has not changed.
    if (_uid == uid) {
      return;
    }

    // Creates a new session identifier to invalidate older callbacks.
    _session++;
    int currentSession = _session;

    // Stops observing the previous user's mistake records.
    unawaited(_subscription?.cancel());
    _subscription = null;

    // Clears previously loaded records when the authenticated user changes.
    _uid = uid;
    _mistakes = [];

    // Resets loading and synchronisation information for the new session.
    isLoading = false;
    isFromCache = true;
    hasPendingWrites = false;
    pendingOperations = 0;
    checkingPendingWrites = false;

    loadError = null;
    writeError = null;

    // No mistake records should be loaded when the user is signed out.
    if (uid == null) {
      _notify();
      return;
    }

    isLoading = true;
    checkingPendingWrites = true;

    // Starts observing the authenticated user's mistake records.
    _subscription = useCases
        .watchMistakes(uid)
        .listen(
          (snapshot) {
            // Ignores updates belonging to an outdated or disposed session.
            if (_session != currentSession || _disposed) {
              return;
            }

            // Updates records and synchronisation metadata.
            // Snapshots may contain locally cached or server data.
            _mistakes = snapshot.mistakes;
            isFromCache = snapshot.isFromCache;
            hasPendingWrites = snapshot.hasPendingWrites;
            isLoading = false;
            loadError = null;

            // Refreshes listening widgets with the latest available records.
            _notify();
          },
          onError: (Object error) {
            // Prevents errors from an older session affecting the current user.
            if (_session != currentSession || _disposed) {
              return;
            }

            loadError = error.toString().replaceFirst('Exception: ', '');

            isLoading = false;
            _notify();
          },
        );

    // Checks existing pending writes without blocking the application.
    unawaited(_checkPendingWrites(currentSession));

    _notify();
  }

  // Checks whether previously pending writes have been acknowledged.
  // This operation may remain pending while the device is offline.
  Future<void> _checkPendingWrites(int currentSession) async {
    try {
      await useCases.waitForPendingWrites();
    } catch (error) {
      // Reports the error only if the original session is still active.
      if (_session == currentSession && !_disposed) {
        writeError = 'Unable to confirm pending changes.';
      }
    } finally {
      // Updates the synchronisation state after the check finishes.
      if (_session == currentSession && !_disposed) {
        checkingPendingWrites = false;
        _notify();
      }
    }
  }

  // Generates a new mistake identifier for the authenticated user.
  String newMistakeId() {
    String? uid = _uid;

    // Prevents identifier generation without an authenticated user.
    if (uid == null) {
      throw StateError('Please sign in first.');
    }

    return useCases.newMistakeId(uid);
  }

  // CREATE: Validates and submits a new mistake record.
  bool addMistake(Mistake mistake) {
    return _submit(
      (uid) {
        return useCases.addMistake(uid, mistake);
      },
      validate: () {
        useCases.validateMistake(mistake);
      },
    );
  }

  // UPDATE: Validates and submits changes to an existing mistake.
  bool updateMistake(Mistake mistake) {
    return _submit(
      (uid) {
        return useCases.updateMistake(uid, mistake);
      },
      validate: () {
        useCases.validateMistake(mistake);
      },
    );
  }

  // DELETE: Submits a request to remove the selected mistake.
  bool deleteMistake(String mistakeId) {
    return _submit((uid) {
      return useCases.deleteMistake(uid, mistakeId);
    });
  }

  // Validates and submits a change to the mistake's recovery status.
  bool updateStatus(String mistakeId, String status) {
    return _submit(
      (uid) {
        return useCases.updateStatus(uid, mistakeId, status);
      },
      validate: () {
        useCases.validateStatus(status);
      },
    );
  }

  // Provides common authentication and validation checks for write operations.
  // Submits valid operations without waiting for server acknowledgement.
  bool _submit(
    Future<void> Function(String uid) action, {
    void Function()? validate,
  }) {
    String? uid = _uid;

    // Prevents write operations when no user is authenticated.
    if (uid == null) {
      writeError = 'Please sign in first.';
      _notify();
      return false;
    }

    // Performs validation before starting the asynchronous write operation.
    try {
      if (validate != null) {
        validate();
      }
    } on FormatException catch (error) {
      writeError = error.message;
      _notify();
      return false;
    }

    // Starts the write without blocking the UI while waiting for the server.
    // Firestore can queue supported write operations while offline.
    unawaited(_runWrite(uid, action));

    // True indicates that validation passed and the operation was submitted.
    // It does not indicate that the write has been saved or synced.
    return true;
  }

  // Executes an asynchronous write and tracks its completion.
  Future<void> _runWrite(
    String uid,
    Future<void> Function(String uid) action,
  ) async {
    // Captures the session that initiated this operation.
    int currentSession = _session;

    // Increases the pending operation count to provide sync feedback.
    pendingOperations++;
    _notify();

    try {
      // Waits for the repository operation to complete.
      await action(uid);
    } catch (error) {
      // Reports write errors only to the session that initiated the operation.
      if (_session == currentSession && !_disposed) {
        writeError = error.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      // Updates the pending count when the operation finishes.
      // The session check prevents an old operation affecting a new user.
      if (_session == currentSession && !_disposed) {
        pendingOperations--;
        _notify();
      }
    }
  }

  // Searches and filters the currently available mistake records.
  // Delegates filtering rules to the Domain Layer.
  List<Mistake> filterMistakes({
    String search = '',
    String? status,
    String? category,
    String? subject,
    String? topic,
  }) {
    return useCases.filterMistakes(
      _mistakes,
      search: search,
      status: status,
      category: category,
      subject: subject,
      topic: topic,
    );
  }

  // Searches the available records for a specific mistake identifier.
  Mistake? findMistake(String id) {
    for (Mistake mistake in _mistakes) {
      if (mistake.id == id) {
        return mistake;
      }
    }

    // Returns null if the selected mistake is no longer available.
    return null;
  }

  // Determines the synchronisation message displayed to the user.
  // Errors and pending operations take priority over successful sync messages.
  String get syncStatus {
    if (loadError != null || writeError != null) {
      return 'Sync error';
    }

    if (isLoading) {
      return 'Loading records';
    }

    // Indicates that local changes are still awaiting completion.
    if (pendingOperations > 0 || hasPendingWrites) {
      return 'Changes pending';
    }

    if (checkingPendingWrites) {
      return 'Checking pending changes';
    }

    // Indicates that the available snapshot is from the local cache.
    // Cached data does not necessarily mean the device is offline.
    if (isFromCache) {
      return 'Showing cached data';
    }

    // No pending changes or errors are currently reported by the provider.
    return 'All changes synced';
  }

  // Clears the current write error message.
  void clearWriteError() {
    writeError = null;
    _notify();
  }

  // Notifies listening widgets only while the provider is active.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Releases listeners and subscriptions when the provider is removed.
  @override
  void dispose() {
    _disposed = true;

    // Stops observing authentication changes.
    authProvider.removeListener(_onUserChanged);

    // Cancels the mistake record subscription.
    unawaited(_subscription?.cancel());

    super.dispose();
  }
}
