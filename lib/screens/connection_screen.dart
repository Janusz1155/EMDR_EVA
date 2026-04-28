import 'package:flutter/material.dart';
import '../widgets/ok_button.dart';

class ConnectionScreen extends StatelessWidget {
  const ConnectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Połączenie BLE')),
      body: Center(
        child: OkButton(
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }
} 