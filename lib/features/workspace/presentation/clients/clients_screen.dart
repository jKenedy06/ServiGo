import 'package:flutter/material.dart';
import '../../../../core/models/client.dart';
import '../../../../core/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ClientsScreen extends StatelessWidget {
  const ClientsScreen({super.key});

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
        Text('Clientes',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text('Gestiona tus clientes',
            style: TextStyle(color: Colors.grey)),
      ],
    ),
    ElevatedButton.icon(
      onPressed: () => _showClientForm(context, service),
      icon: const Icon(Icons.add, size: 18),
      label: const Text('Nuevo cliente'),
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
          child: StreamBuilder<List<Client>>(
            stream: service.getClients(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snap.hasData || snap.data!.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people_outline, size: 48, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      const Text('Aún no tienes clientes registrados',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => _showClientForm(context, service),
                        child: const Text('Agregar primer cliente'),
                      ),
                    ],
                  ),
                );
              }

              final clients = snap.data!;
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.separated(
                  itemCount: clients.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  itemBuilder: (context, index) {
                    final c = clients[index];
                    return ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFF0F0F0),
                        child: Text(
                          c.name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.black54),
                        ),
                      ),
                      title: Text(c.name,
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                      subtitle: Text('${c.phone}${c.email != null ? ' · ${c.email}' : ''}',
                          style: const TextStyle(fontSize: 12)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            onPressed: () =>
                                _showClientForm(context, service, client: c),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                size: 18, color: Colors.red),
                            onPressed: () =>
                                _confirmDelete(context, service, c.id),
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

  void _showClientForm(BuildContext context, FirestoreService service,
      {Client? client}) {
    final nameController = TextEditingController(text: client?.name);
    final phoneController = TextEditingController(text: client?.phone);
    final emailController = TextEditingController(text: client?.email);
    final notesController = TextEditingController(text: client?.notes);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(client == null ? 'Nuevo cliente' : 'Editar cliente'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                    labelText: 'Nombre completo', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                    labelText: 'Teléfono', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                    labelText: 'Correo (opcional)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                    labelText: 'Notas (opcional)',
                    border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (client == null) {
                await service.addClient(Client(
                  id: '',
                  technicianId: FirebaseAuth.instance.currentUser!.uid,
                  name: nameController.text.trim(),
                  phone: phoneController.text.trim(),
                  email: emailController.text.trim().isEmpty
                      ? null
                      : emailController.text.trim(),
                  notes: notesController.text.trim().isEmpty
                      ? null
                      : notesController.text.trim(),
                  createdAt: DateTime.now(),
                ));
              } else {
                await service.updateClient(client.id, {
                  'name': nameController.text.trim(),
                  'phone': phoneController.text.trim(),
                  'email': emailController.text.trim().isEmpty
                      ? null
                      : emailController.text.trim(),
                  'notes': notesController.text.trim().isEmpty
                      ? null
                      : notesController.text.trim(),
                });
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black, foregroundColor: Colors.white),
            child: Text(client == null ? 'Guardar' : 'Actualizar'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, FirestoreService service, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar cliente'),
        content: const Text('¿Seguro que quieres eliminar este cliente?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              await service.deleteClient(id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}