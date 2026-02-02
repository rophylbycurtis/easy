import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'seat_selection_screen.dart';

class BusListScreen extends StatelessWidget {
  final String departure;
  final String destination;
  final DateTime date;

  const BusListScreen({
    super.key,
    required this.departure,
    required this.destination,
    required this.date,
  });


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Available Buses"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          "$departure → $destination\n${date.day}/${date.month}/${date.year}",
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
