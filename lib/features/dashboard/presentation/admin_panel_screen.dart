import 'package:flutter/material.dart';

class Technician {
  final String id;
  final String name;
  final String email;
  final String specialty;
  final String status;

  Technician({
    required this.id,
    required this.name,
    required this.email,
    required this.specialty,
    required this.status,
  });
}

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final List<Technician> _technicians = [
    Technician(id: '1', name: 'John Doe', email: 'john@servigo.com', specialty: 'Smartphones', status: 'Active'),
    Technician(id: '2', name: 'Jane Smith', email: 'jane@servigo.com', specialty: 'Laptops', status: 'Active'),
  ];

  void _showTechnicianForm({Technician? technician}) {
    final nameController = TextEditingController(text: technician?.name);
    final emailController = TextEditingController(text: technician?.email);
    final specialtyController = TextEditingController(text: technician?.specialty);
    String status = technician?.status ?? 'Active';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(technician == null ? 'Add Technician' : 'Edit Technician'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: specialtyController, decoration: const InputDecoration(labelText: 'Specialty')),
              DropdownButtonFormField<String>(
                value: status,
                items: ['Active', 'Inactive'].map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
                onChanged: (val) => status = val ?? 'Active',
                decoration: const InputDecoration(labelText: 'Status'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                if (technician == null) {
                  _technicians.add(Technician(
                    id: DateTime.now().toString(),
                    name: nameController.text,
                    email: emailController.text,
                    specialty: specialtyController.text,
                    status: status,
                  ));
                } else {
                  final index = _technicians.indexWhere((t) => t.id == technician.id);
                  _technicians[index] = Technician(
                    id: technician.id,
                    name: nameController.text,
                    email: emailController.text,
                    specialty: specialtyController.text,
                    status: status,
                  );
                }
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel - Management'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Technicians Overview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: () => _showTechnicianForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Tech'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isDesktop ? _buildDesktopTable() : _buildMobileList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopTable() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(side: BorderSide(color: Colors.grey[200]!), borderRadius: BorderRadius.circular(8)),
      child: ListView(
        children: [
          DataTable(
            columns: const [
              DataColumn(label: Text('Name')),
              DataColumn(label: Text('Email')),
              DataColumn(label: Text('Specialty')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Actions')),
            ],
            rows: _technicians.map((tech) {
              return DataRow(cells: [
                DataCell(Text(tech.name)),
                DataCell(Text(tech.email)),
                DataCell(Text(tech.specialty)),
                DataCell(Chip(
                  label: Text(tech.status),
                  backgroundColor: tech.status == 'Active' ? Colors.green[50] : Colors.red[50],
                  labelStyle: TextStyle(color: tech.status == 'Active' ? Colors.green : Colors.red),
                )),
                DataCell(Row(
                  children: [
                    IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _showTechnicianForm(technician: tech)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => setState(() => _technicians.removeWhere((t) => t.id == tech.id)),
                    ),
                  ],
                )),
              ]);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileList() {
    return ListView.builder(
      itemCount: _technicians.length,
      itemBuilder: (context, index) {
        final tech = _technicians[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(tech.name),
            subtitle: Text('${tech.email}\n${tech.specialty}'),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.edit), onPressed: () => _showTechnicianForm(technician: tech)),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => setState(() => _technicians.removeWhere((t) => t.id == tech.id)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}