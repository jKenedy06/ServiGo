import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/models/product.dart';

class PublicationsScreen extends StatelessWidget {
  const PublicationsScreen({super.key});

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
            Text('Publicaciones',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('Productos que estás vendiendo en el marketplace',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 32),

        // Info anonimato
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
          child: const Row(
            children: [
              Icon(Icons.lock_outline, size: 16, color: Colors.grey),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tus datos y ubicación son anónimos hasta que un comprador confirme la compra.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: db
                .collection('products')
                .where('technician_id', isEqualTo: uid)
                .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final all = snap.data?.docs ?? [];
              final published = all
                  .where((d) =>
                      (d.data() as Map<String, dynamic>)['is_published'] ==
                      true)
                  .toList();
              final unpublished = all
                  .where((d) =>
                      (d.data() as Map<String, dynamic>)['is_published'] !=
                      true)
                  .toList();

              if (all.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.storefront_outlined,
                          size: 48, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      const Text(
                          'No tienes productos en tu inventario aún',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      const Text(
                          'Agrega productos desde Inventario y activa el switch para publicarlos.',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                          textAlign: TextAlign.center),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats rápidas
                    Row(
                      children: [
                        _statPill('${published.length} publicados',
                            Colors.green),
                        const SizedBox(width: 8),
                        _statPill('${unpublished.length} sin publicar',
                            Colors.grey),
                        const SizedBox(width: 8),
                        _statPill('${all.length} total', Colors.black),
                      ],
                    ),
                    const SizedBox(height: 24),

                    if (published.isNotEmpty) ...[
                      const Text('Publicados',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      _buildProductGrid(published, db, isPublished: true),
                      const SizedBox(height: 24),
                    ],

                    if (unpublished.isNotEmpty) ...[
                      const Text('Sin publicar',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      _buildProductGrid(unpublished, db, isPublished: false),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductGrid(
      List<QueryDocumentSnapshot> docs, FirebaseFirestore db,
      {required bool isPublished}) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final data = docs[index].data() as Map<String, dynamic>;
        final product =
            Product.fromJson({...data, 'id': docs[index].id});
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
                color: isPublished
                    ? const Color(0xFFBBF7D0)
                    : const Color(0xFFEEEEEE)),
            borderRadius: BorderRadius.circular(12),
            color: isPublished
                ? const Color(0xFFF0FDF4)
                : Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(product.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                  Switch(
                    value: isPublished,
                    activeColor: Colors.green,
                    materialTapTargetSize:
                        MaterialTapTargetSize.shrinkWrap,
                    onChanged: (val) {
                      db
                          .collection('products')
                          .doc(product.id)
                          .update({'is_published': val});
                    },
                  ),
                ],
              ),
              Text(product.category,
                  style: const TextStyle(
                      fontSize: 11, color: Colors.grey)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('S/ ${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isPublished
                          ? Colors.green.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isPublished ? 'Visible' : 'Oculto',
                      style: TextStyle(
                          fontSize: 10,
                          color:
                              isPublished ? Colors.green : Colors.grey,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 12, color: color, fontWeight: FontWeight.w500)),
    );
  }
}