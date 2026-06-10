import 'package:flutter/material.dart';
import '../../../../core/models/repair.dart';
import '../../../../core/models/client.dart';
import '../../../../core/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RepairsScreen extends StatelessWidget {
  const RepairsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reparaciones',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Gestiona las reparaciones de tus clientes',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showRepairForm(context, service),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nueva reparación'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Expanded(
          child: StreamBuilder<List<Repair>>(
            stream: service.getRepairs(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snap.hasData || snap.data!.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.build_outlined,
                          size: 48, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      const Text('Aún no tienes reparaciones registradas',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => _showRepairForm(context, service),
                        child: const Text('Agregar primera reparación'),
                      ),
                    ],
                  ),
                );
              }

              final repairs = snap.data!;
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.separated(
                  itemCount: repairs.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  itemBuilder: (context, index) {
                    final r = repairs[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: _statusColor(r.status).withOpacity(0.1),
                        child: Icon(_deviceIcon(r.deviceType),
                            size: 20, color: _statusColor(r.status)),
                      ),
                      title: Text('${r.deviceType} · ${r.deviceModel}',
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                      subtitle: Text(r.issue,
                          style: const TextStyle(fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _statusChip(r.status),
                          const SizedBox(width: 8),
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert, size: 18),
                            onSelected: (val) async {
                              if (val == 'delete') {
                                await service.deleteRepair(r.id);
                              } else {
                                await service.updateRepairStatus(r.id, val);
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(value: 'received',   child: Text('Recibido')),
                              const PopupMenuItem(value: 'diagnosing', child: Text('Diagnóstico')),
                              const PopupMenuItem(value: 'repairing',  child: Text('Reparando')),
                              const PopupMenuItem(value: 'ready',      child: Text('Listo')),
                              const PopupMenuItem(value: 'delivered',  child: Text('Entregado')),
                              const PopupMenuDivider(),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Eliminar',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showRepairForm(BuildContext context, FirestoreService service) {
    final deviceModelController = TextEditingController();
    final issueController = TextEditingController();
    final priceController = TextEditingController();
    String deviceType = 'Smartphone';
    String? selectedClientId;

    final deviceTypes = [
      'Smartphone', 'Laptop', 'Tablet', 'Computadora', 'Accesorio'
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Nueva reparación'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Selector de cliente
                  StreamBuilder<List<Client>>(
                    stream: service.getClients(),
                    builder: (context, snap) {
                      final clients = snap.data ?? [];
                      return DropdownButtonFormField<String>(
                        value: selectedClientId,
                        decoration: const InputDecoration(
                            labelText: 'Cliente',
                            border: OutlineInputBorder()),
                        items: clients.map((c) => DropdownMenuItem(
                            value: c.id, child: Text(c.name))).toList(),
                        onChanged: (val) =>
                            setStateDialog(() => selectedClientId = val),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: deviceType,
                    decoration: const InputDecoration(
                        labelText: 'Tipo de dispositivo',
                        border: OutlineInputBorder()),
                    items: deviceTypes.map((d) =>
                        DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (val) =>
                        setStateDialog(() => deviceType = val!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: deviceModelController,
                    decoration: const InputDecoration(
                        labelText: 'Modelo (ej: iPhone 12, Lenovo i5)',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: issueController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'Problema reportado',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Precio estimado (S/)',
                        border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (selectedClientId == null ||
                    deviceModelController.text.isEmpty ||
                    issueController.text.isEmpty) return;

                await service.addRepair(Repair(
                  id: '',
                  clientId: selectedClientId!,
                  technicianId: FirebaseAuth.instance.currentUser!.uid,
                  deviceType: deviceType,
                  deviceModel: deviceModelController.text.trim(),
                  issue: issueController.text.trim(),
                  status: Repair.received,
                  price: priceController.text.isEmpty
                      ? null
                      : double.tryParse(priceController.text),
                  createdAt: DateTime.now(),
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _statusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        Repair.statusLabels[status] ?? status,
        style: TextStyle(
            fontSize: 11,
            color: _statusColor(status),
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

  IconData _deviceIcon(String type) {
    switch (type.toLowerCase()) {
      case 'smartphone': return Icons.smartphone;
      case 'laptop':     return Icons.laptop;
      case 'tablet':     return Icons.tablet;
      case 'computadora':return Icons.desktop_windows;
      default:           return Icons.devices_other;
    }
  }
}