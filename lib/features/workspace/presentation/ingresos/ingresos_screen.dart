import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class IngresosScreen extends StatelessWidget {
  const IngresosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final db = FirebaseFirestore.instance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ingresos',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('Resumen de tus reparaciones entregadas',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 32),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: db
                .collection('repairs')
                .where('technician_id', isEqualTo: uid)
                .orderBy('created_at', descending: true)
                .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snap.data?.docs ?? [];
              final all = docs.map((d) => d.data() as Map<String, dynamic>).toList();

              // Calcular stats
              final delivered = all.where((r) => r['status'] == 'delivered').toList();
              final active = all.where((r) => r['status'] != 'delivered').toList();
              double totalIngresos = 0;
              double totalEstimado = 0;
              for (final r in delivered) {
                totalIngresos += (r['price'] as num? ?? 0).toDouble();
              }
              for (final r in active) {
                totalEstimado += (r['price'] as num? ?? 0).toDouble();
              }

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats
                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            label: 'Total cobrado',
                            value: 'S/ ${totalIngresos.toStringAsFixed(2)}',
                            icon: Icons.check_circle_outline,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _statCard(
                            label: 'Por cobrar',
                            value: 'S/ ${totalEstimado.toStringAsFixed(2)}',
                            icon: Icons.pending_outlined,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _statCard(
                            label: 'Reparaciones entregadas',
                            value: '${delivered.length}',
                            icon: Icons.build_outlined,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _statCard(
                            label: 'En proceso',
                            value: '${active.length}',
                            icon: Icons.autorenew,
                            color: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Tabla de reparaciones
                    const Text('Historial de reparaciones',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 16),

                    if (all.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(40),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFEEEEEE)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text('Aún no tienes reparaciones registradas',
                              style: TextStyle(color: Colors.grey)),
                        ),
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFEEEEEE)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            // Header tabla
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF8F8F8),
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(12)),
                              ),
                              child: const Row(
                                children: [
                                  Expanded(
                                      flex: 3,
                                      child: Text('Dispositivo',
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                              fontWeight: FontWeight.w500))),
                                  Expanded(
                                      flex: 3,
                                      child: Text('Problema',
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                              fontWeight: FontWeight.w500))),
                                  Expanded(
                                      flex: 2,
                                      child: Text('Estado',
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                              fontWeight: FontWeight.w500))),
                                  Expanded(
                                      flex: 2,
                                      child: Text('Precio',
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                              fontWeight: FontWeight.w500))),
                                ],
                              ),
                            ),
                            // Filas
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: docs.length,
                              separatorBuilder: (_, __) => const Divider(
                                  height: 1, color: Color(0xFFEEEEEE)),
                              itemBuilder: (context, index) {
                                final data = docs[index].data()
                                    as Map<String, dynamic>;
                                final status = data['status'] ?? 'received';
                                final price =
                                    (data['price'] as num?)?.toDouble();
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          '${data['device_type']} · ${data['device_model']}',
                                          style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          data['issue'] ?? '',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: _statusChip(status),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          price != null
                                              ? 'S/ ${price.toStringAsFixed(2)}'
                                              : '—',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: status == 'delivered'
                                                ? Colors.green
                                                : Colors.black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 12),
          Text(value,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    const labels = {
      'received': 'Recibido',
      'diagnosing': 'Diagnóstico',
      'repairing': 'Reparando',
      'ready': 'Listo',
      'delivered': 'Entregado',
    };
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        labels[status] ?? status,
        style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w500),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'received':   return Colors.blue;
      case 'diagnosing': return Colors.orange;
      case 'repairing':  return Colors.purple;
      case 'ready':      return Colors.green;
      case 'delivered':  return Colors.grey;
      default:           return Colors.grey;
    }
  }
}