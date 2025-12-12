import 'package:flutter/material.dart';

class TimerBar extends StatelessWidget {
  final String taskTitle;
  final String timeElapsed;
  final VoidCallback onStop;
  final VoidCallback onPause;
  final bool isPaused;

  const TimerBar({
    super.key,
    required this.taskTitle,
    required this.timeElapsed,
    required this.onStop,
    required this.onPause,
    this.isPaused = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    'En curso:',
                    style: TextStyle(
                      fontSize: 12, 
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    taskTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                timeElapsed,
                style: TextStyle(
                  fontFamily: 'Monospace',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: onPause,
              icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
              style: IconButton.styleFrom(
                backgroundColor: isPaused ? Colors.green : Colors.orange,
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              onPressed: onStop,
              icon: const Icon(Icons.stop_circle_outlined),
              color: Colors.red,
            ),
          ],
        ),
      ),
    );
  }
}
