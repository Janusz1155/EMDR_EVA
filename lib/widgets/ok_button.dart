import 'package:flutter/material.dart';
import '../utils/translations.dart';
import '../services/haptic_service.dart';

class OkButton extends StatelessWidget {
  final VoidCallback onPressed;

  const OkButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await HapticService.lightImpact();
        onPressed();
      },
      child: Container(
        width: 120,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.amber,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          Translations.tr('ok'),
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
} 