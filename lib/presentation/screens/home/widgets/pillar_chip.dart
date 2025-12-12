import 'package:flutter/material.dart';

class PillarChip extends StatelessWidget {
  final String nombre;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const PillarChip({
    super.key,
    required this.nombre,
    required this.color,
    this.selected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: FilterChip(
        selected: selected,
        showCheckmark: false,
        label: Text(
          nombre,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        backgroundColor: color.withValues(alpha: 0.2),
        selectedColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: selected ? Colors.transparent : color.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
