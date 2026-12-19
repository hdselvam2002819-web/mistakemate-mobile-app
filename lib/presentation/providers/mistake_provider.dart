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

class MistakeProvider extends ChangeNotifier {
  final MistakeUseCases useCases;
  final RevisionUseCase revisionUseCase;
  final ProgressUseCase progressUseCase;
  final AuthProvider authProvider;

  List<Mistake> _mistakes = [];

  String? _uid;
  int _session = 0;

  bool isLoading = false;
  bool isFromCache = true;
  bool hasPendingWrites = false;

  int pendingOperations = 0;
  bool checkingPendingWrites = false;

  String? loadError;
  String? writeError;

  bool _disposed = false;

  StreamSubscription<MistakeSnapshot>? _subscription;

  MistakeProvider(
    this.useCases,
    this.revisionUseCase,
    this.progressUseCase,
    this.authProvider,
  ) {
    authProvider.addListener(_onUserChanged);
    _onUserChanged();
  }

  List<Mistake> get mistakes {
    return List.unmodifiable(_mistakes);
  }

  LearningProgress get progress {
    return progressUseCase.calculateProgress(_mistakes);
  }

  List<RevisionRecommendation> get recommendations {
    return revisionUseCase.generateRecommendations(_mistakes);
  }

  void _onUserChanged() {
    String? uid = authProvider.user?.uid;

    if (_uid == uid) {
      return;
    }

    _session++;
    int currentSession = _session;

    unawaited(_subscription?.cancel());
    _subscription = null;

    _uid = uid;
    _mistakes = [];

    isLoading = false;
    isFromCache = true;
    hasPendingWrites = false;
    pendingOperations = 0;
    checkingPendingWrites = false;

    loadError = null;
    writeError = null;

    if (uid == null) {
      _notify();
      return;
    }

    isLoading = true;
    checkingPendingWrites = true;

    _subscription = useCases
        .watchMistakes(uid)
        .listen(
          (snapshot) {
            if (_session != currentSession || _disposed) {
              return;
            }

            _mistakes = snapshot.mistakes;
            isFromCache = snapshot.isFromCache;
            hasPendingWrites = snapshot.hasPendingWrites;
            isLoading = false;
            loadError = null;

            _notify();
          },
          onError: (Object error) {
            if (_session != currentSession || _disposed) {
              return;
            }

            loadError = error.toString().replaceFirst('Exception: ', '');

            isLoading = false;
            _notify();
          },
        );

    unawaited(_checkPendingWrites(currentSession));

    _notify();
  }

  Future<void> _checkPendingWrites(int currentSession) async {
    try {
      await useCases.waitForPendingWrites();
    } catch (error) {
      if (_session == currentSession && !_disposed) {
        writeError = 'Unable to confirm pending changes.';
      }
    } finally {
      if (_session == currentSession && !_disposed) {
        checkingPendingWrites = false;
        _notify();
      }
    }
  }

  String newMistakeId() {
    String? uid = _uid;

    if (uid == null) {
      throw StateError('Please sign in first.');
    }

    return useCases.newMistakeId(uid);
  }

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

  bool deleteMistake(String mistakeId) {
    return _submit((uid) {
      return useCases.deleteMistake(uid, mistakeId);
    });
  }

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

  bool _submit(
    Future<void> Function(String uid) action, {
    void Function()? validate,
  }) {
    String? uid = _uid;

    if (uid == null) {
      writeError = 'Please sign in first.';
      _notify();
      return false;
    }

    try {
      if (validate != null) {
        validate();
      }
    } on FormatException catch (error) {
      writeError = error.message;
      _notify();
      return false;
    }

    unawaited(_runWrite(uid, action));

    return true;
  }

  Future<void> _runWrite(
    String uid,
    Future<void> Function(String uid) action,
  ) async {
    int currentSession = _session;

    pendingOperations++;
    _notify();

    try {
      await action(uid);
    } catch (error) {
      if (_session == currentSession && !_disposed) {
        writeError = error.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      if (_session == currentSession && !_disposed) {
        pendingOperations--;
        _notify();
      }
    }
  }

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

  Mistake? findMistake(String id) {
    for (Mistake mistake in _mistakes) {
      if (mistake.id == id) {
        return mistake;
      }
    }

    return null;
  }

  String get syncStatus {
    if (loadError != null || writeError != null) {
      return 'Sync error';
    }

    if (isLoading) {
      return 'Loading records';
    }

    if (pendingOperations > 0 || hasPendingWrites) {
      return 'Changes pending';
    }

    if (checkingPendingWrites) {
      return 'Checking pending changes';
    }

    if (isFromCache) {
      return 'Showing cached data';
    }

    return 'All changes synced';
  }

  void clearWriteError() {
    writeError = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    authProvider.removeListener(_onUserChanged);
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
