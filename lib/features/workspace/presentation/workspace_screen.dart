import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/auth_service.dart';
import 'clients/clients_screen.dart';
import 'repairs/repairs_screen.dart';
import 'inventory/inventory_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'publications/publications_screen.dart';
import 'ingresos/ingresos_screen.dart';

class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  int _selectedIndex = 0;
  final _authService = AuthService();

  final List<_NavItem> _navItems = [
    _NavItem(Icons.dashboard_outlined, 'Dashboard'),
    _NavItem(Icons.people_outline, 'Clientes'),
    _NavItem(Icons.build_outlined, 'Reparaciones'),
    _NavItem(Icons.inventory_2_outlined, 'Inventario'),
    _NavItem(Icons.storefront_outlined, 'Publicaciones'),
    _NavItem(Icons.bar_chart_outlined, 'Ingresos'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          Container(
            width: 220,
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: Color(0xFFEEEEEE))),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 32, 24, 8),
                  child: Text('SERVIGO',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2)),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Text('Workspace',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ),
                ...List.generate(_navItems.length, (i) => _buildNavItem(i)),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextButton.icon(
                    onPressed: () async {
                      await _authService.logout();
                      if (mounted) context.go('/login');
                    },
                    icon: const Icon(Icons.logout, size: 16, color: Colors.grey),
                    label: const Text('Cerrar sesión',
                        style: TextStyle(color: Colors.grey, fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final item = _navItems[index];
    final active = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: BoxDecoration(
          color: active ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          dense: true,
          leading: Icon(item.icon,
              size: 18, color: active ? Colors.white : Colors.grey),
          title: Text(item.label,
              style: TextStyle(
                  fontSize: 13,
                  color: active ? Colors.white : Colors.grey,
                  fontWeight:
                      active ? FontWeight.w500 : FontWeight.normal)),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return const ClientsScreen();
      case 2:
        return const RepairsScreen();
      case 3:
        return const InventoryScreen();
      case 4:
        return const PublicationsScreen();
        case 5:
  return const IngresosScreen();
      default:
        return Center(
          child: Text(
            '${_navItems[_selectedIndex].label} — próximamente',
            style: const TextStyle(color: Colors.grey),
          ),
        );
    }
  }

  Widget _buildDashboard() {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  final db = FirebaseFirestore.instance;

  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Dashboard',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Bienvenido a tu workspace',
            style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 32),

        // Stats en tiempo real
        Row(
          children: [
            Expanded(child: _streamStatCard(
              label: 'Clientes',
              stream: db.collection('clients')
                  .where('technician_id', isEqualTo: uid)
                  .snapshots()
                  .map((s) => s.docs.length.toString()),
              icon: Icons.people_outline,
            )),
            const SizedBox(width: 16),
            Expanded(child: _streamStatCard(
              label: 'Reparaciones activas',
              stream: db.collection('repairs')
                  .where('technician_id', isEqualTo: uid)
                  .where('status', whereIn: ['received', 'diagnosing', 'repairing'])
                  .snapshots()
                  .map((s) => s.docs.length.toString()),
              icon: Icons.build_outlined,
            )),
            const SizedBox(width: 16),
            Expanded(child: _streamStatCard(
              label: 'Productos publicados',
              stream: db.collection('products')
                  .where('technician_id', isEqualTo: uid)
                  .where('is_published', isEqualTo: true)
                  .snapshots()
                  .map((s) => s.docs.length.toString()),
              icon: Icons.storefront_outlined,
            )),
            const SizedBox(width: 16),
            Expanded(child: _streamStatCard(
              label: 'Ingresos estimados',
              stream: db.collection('repairs')
                  .where('technician_id', isEqualTo: uid)
                  .where('status', isEqualTo: 'delivered')
                  .snapshots()
                  .map((s) {
                    double total = 0;
                    for (final doc in s.docs) {
                      total += (doc.data()['price'] as num? ?? 0).toDouble();
                    }
                    return 'S/ ${total.toStringAsFixed(0)}';
                  }),
              icon: Icons.attach_money,
            )),
          ],
        ),

        const SizedBox(height: 32),
        const Text('Reparaciones recientes',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),

        // Lista de reparaciones recientes
        StreamBuilder<QuerySnapshot>(
          stream: db.collection('repairs')
              .where('technician_id', isEqualTo: uid)
              .orderBy('created_at', descending: true)
              .limit(5)
              .snapshots(),
          builder: (context, snap) {
            if (!snap.hasData || snap.data!.docs.isEmpty) {
              return Container(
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
              );
            }

            return Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFEEEEEE)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: snap.data!.docs.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: Color(0xFFEEEEEE)),
                itemBuilder: (context, index) {
                  final data = snap.data!.docs[index].data()
                      as Map<String, dynamic>;
                  final status = data['status'] ?? 'received';
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor:
                          _statusColor(status).withOpacity(0.1),
                      child: Icon(_deviceIcon(data['device_type'] ?? ''),
                          size: 18, color: _statusColor(status)),
                    ),
                    title: Text(
                        '${data['device_type']} · ${data['device_model']}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500)),
                    subtitle: Text(data['issue'] ?? '',
                        style: const TextStyle(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    trailing: _statusChip(status),
                  );
                },
              ),
            );
          },
        ),
      ],
    ),
  );
}

Widget _streamStatCard({
  required String label,
  required Stream<String> stream,
  required IconData icon,
}) {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFFF8F8F8),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(height: 12),
        StreamBuilder<String>(
          stream: stream,
          builder: (context, snap) => Text(
            snap.data ?? '—',
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.w600),
          ),
        ),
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
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: _statusColor(status).withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      labels[status] ?? status,
      style: TextStyle(
          fontSize: 11,
          color: _statusColor(status),
          fontWeight: FontWeight.w500),
    ),
  );
}

Color _statusColor(String status) {
  switch (status) {
    case 'received':    return Colors.blue;
    case 'diagnosing':  return Colors.orange;
    case 'repairing':   return Colors.purple;
    case 'ready':       return Colors.green;
    case 'delivered':   return Colors.grey;
    default:            return Colors.grey;
  }
}

IconData _deviceIcon(String type) {
  switch (type.toLowerCase()) {
    case 'smartphone':   return Icons.smartphone;
    case 'laptop':       return Icons.laptop;
    case 'tablet':       return Icons.tablet;
    case 'computadora':  return Icons.desktop_windows;
    default:             return Icons.devices_other;
  }
}

  Widget _statCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}