import 'package:flutter/material.dart';

class CycleLimiterPicker extends StatefulWidget {
  final int initialValue;
  final ValueChanged<int> onChanged;
  const CycleLimiterPicker({super.key, required this.initialValue, required this.onChanged});

  @override
  State<CycleLimiterPicker> createState() => _CycleLimiterPickerState();
}

class _CycleLimiterPickerState extends State<CycleLimiterPicker> {
  late int value;

  @override
  void initState() {
    super.initState();
    value = widget.initialValue;
  }

  void _changeValue(int delta) {
    setState(() {
      value = (value + delta).clamp(0, 999);
    });
    widget.onChanged(value);
  }

  double _dragStart = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragStart: (details) {
        _dragStart = details.localPosition.dy;
      },
      onVerticalDragUpdate: (details) {
        double dragDelta = details.localPosition.dy - _dragStart;
        if (dragDelta.abs() > 20) {
          _changeValue(dragDelta > 0 ? -1 : 1);
          _dragStart = details.localPosition.dy;
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
        child: Text(
          value.toString().padLeft(3, '0'),
          key: ValueKey(value),
          style: const TextStyle(fontSize: 64, color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
      ),
    );
  }
} 