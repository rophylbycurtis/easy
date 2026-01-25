import 'package:flutter/material.dart';

class ParcelsTab extends StatelessWidget {
  const ParcelsTab ({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Parcels',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
    );
  }
}
