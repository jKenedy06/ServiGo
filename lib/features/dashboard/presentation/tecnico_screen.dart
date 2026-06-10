import 'package:flutter/material.dart';

class TecnicoScreen extends StatelessWidget {
  const TecnicoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Gestión Técnica (SaaS)'),
        backgroundColor: Colors.indigo,
      ),
      body: const Center(
        child: Text(
          'Aquí el técnico gestionará de forma independiente sus clientes y reparaciones.',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}