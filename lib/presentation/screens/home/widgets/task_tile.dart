import 'package:flutter/material.dart';

class TaskTile extends StatelessWidget {
  final String titulo;
  final String? descripcion;
  final Color colorPilar;
  final bool isRunning;
  final VoidCallback onPlayPause;

  const TaskTile({
    super.key,
    required this.titulo,
    this.descripcion,
    required this.colorPilar,
    this.isRunning = false,
    required this.onPlayPause,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorPilar.withValues(alpha: 0.2),
          child: Icon(Icons.circle, color: colorPilar, size: 12),
        ),
        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: descripcion != null ? Text(descripcion!) : null,
        trailing: IconButton(
          icon: Icon(
            isRunning ? Icons.pause_circle_filled : Icons.play_circle_fill,
            color: isRunning ? Colors.orange : Colors.green,
            size: 32,
          ),
          onPressed: onPlayPause,
        ),
      ),
    );
  }
}
