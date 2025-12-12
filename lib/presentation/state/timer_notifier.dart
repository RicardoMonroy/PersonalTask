import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/time_entry.dart';
import 'providers.dart';

// State class for the timer
// State class for the timer
class TimerState {
  final TimeEntry? activeEntry;
  final Task? activeTask; // Persists even when paused
  final Duration elapsed;
  final bool isRunning;

  const TimerState({
    this.activeEntry,
    this.activeTask,
    this.elapsed = Duration.zero,
    this.isRunning = false,
  });

  TimerState copyWith({
    TimeEntry? activeEntry,
    Task? activeTask,
    Duration? elapsed,
    bool? isRunning,
    bool clearActiveEntry = false, // Helper to force clear nullable
  }) {
    return TimerState(
      activeEntry: clearActiveEntry ? null : (activeEntry ?? this.activeEntry),
      activeTask: activeTask ?? this.activeTask,
      elapsed: elapsed ?? this.elapsed,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

class TimerNotifier extends AsyncNotifier<TimerState> {
  Timer? _ticker;

  @override
  FutureOr<TimerState> build() async {
    final repo = ref.read(timeEntriesRepositoryProvider);
    final userId = 'user_default'; 
    final activeEntry = await repo.getActiveTimer(userId);

    if (activeEntry != null) {
      final now = DateTime.now();
      final elapsed = now.difference(activeEntry.inicio);
      
      // We need to fetch the task for this entry to populate activeTask
      final task = await ref.read(tasksRepositoryProvider).getTaskById(activeEntry.tareaId);
      // Valid task or fallback (if task deleted?)
      if (task == null) {
         // If task not found, maybe stop timer or just return state with null task (UI handles null task).
         // Better to return valid state but without task.
         return TimerState(activeEntry: activeEntry, elapsed: elapsed, isRunning: true);
      }

      _startTicker();
      return TimerState(
        activeEntry: activeEntry,
        activeTask: task, // Hydrate task
        elapsed: elapsed,
        isRunning: true,
      );
    }

    return const TimerState();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentState = state.asData?.value;
      if (currentState != null && currentState.isRunning) {
        state = AsyncValue.data(currentState.copyWith(
          elapsed: currentState.elapsed + const Duration(seconds: 1),
        ));
      }
    });
  }

  Future<void> startTimer(Task task) async {
    final currentState = state.value;
    
    // Check if we are resuming the SAME task
    bool isResuming = currentState?.activeTask?.id == task.id && (currentState?.isRunning == false);
    
    if (currentState?.isRunning == true) {
      // If running another task, stop it completely.
      // If running same task? We shouldn't be here if button logic is correct, but effectively it's a restart or ignore. 
      // User says: "Si se selecciona otro track... se detiene el timer del track anterior y corre el de la nueva"
      await stopTimer();
    } else if (!isResuming) {
      // If inactive or switching tasks (while paused), reset elapsed.
      // Wait, if I am paused on Task A (elapsed 10m), and I click Task B.
      // I should stop Task A context and Start Task B from 0.
      await stopTimer(); 
    }
    // If isResuming, we don't call stopTimer (which resets elapsed).

    final repo = ref.read(timeEntriesRepositoryProvider);
    final userId = 'user_default';
    
    final newEntry = TimeEntry(
      id: const Uuid().v4(),
      workspaceId: task.workspaceId,
      tareaId: task.id,
      userId: userId,
      inicio: DateTime.now(),
      creadoEn: DateTime.now(),
      actualizadoEn: DateTime.now(),
    );

    await repo.createTimeEntry(newEntry);

    // If resuming, keep existing elapsed. If new, use zero.
    // stopTimer() above resets state to default (elapsed 0). 
    // So if isResuming was true, we didn't call stop, so currentState.elapsed is preserved.
    Duration startElapsed = isResuming ? (currentState?.elapsed ?? Duration.zero) : Duration.zero;

    state = AsyncValue.data(TimerState(
      activeEntry: newEntry,
      activeTask: task,
      elapsed: startElapsed,
      isRunning: true,
    ));
    _startTicker();
  }

  Future<void> stopTimer() async {
    final currentState = state.value;
    // We only close DB entry if there is one open
    if (currentState != null && currentState.activeEntry != null) {
       final repo = ref.read(timeEntriesRepositoryProvider);
       final userId = 'user_default';
       final endTime = DateTime.now();
       await repo.stopActiveTimer(userId, endTime);
    }

    _ticker?.cancel();
    // Complete reset
    state = const AsyncValue.data(TimerState(
      activeEntry: null, // Clear
      activeTask: null, // Clear
      elapsed: Duration.zero,
      isRunning: false,
    ));
  }

  Future<void> pauseTimer() async {
    final currentState = state.value;
    if (currentState == null || !currentState.isRunning) return;

    // Stop the DB entry
    await _stopDbEntryOnly();

    _ticker?.cancel();
    
    // Retain Task and Elapsed, but set isRunning false and activeEntry null
    state = AsyncValue.data(currentState.copyWith(
      isRunning: false,
      clearActiveEntry: true,
       // activeTask and elapsed are preserved by copyWith defaults
    ));
  }

  Future<void> _stopDbEntryOnly() async {
     final repo = ref.read(timeEntriesRepositoryProvider);
     final userId = 'user_default';
     final endTime = DateTime.now();
     await repo.stopActiveTimer(userId, endTime);
  }
}

final timerProvider = AsyncNotifierProvider<TimerNotifier, TimerState>(() {
  return TimerNotifier();
});
