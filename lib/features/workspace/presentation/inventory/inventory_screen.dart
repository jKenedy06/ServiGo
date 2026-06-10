import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/models/product.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final db = FirebaseFirestore.instance;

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
                Text('Inventario',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Gestiona tus productos',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showProductForm(context, db, uid),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nuevo producto'),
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
          child: StreamBuilder<QuerySnapshot>(
            stream: db
                .collection('products')
                .where('technician_id', isEqualTo: uid)
                .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snap.hasData || snap.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 48, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      const Text('Aún no tienes productos en tu inventario',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => _showProductForm(context, db, uid),
                        child: const Text('Agregar primer producto'),
                      ),
                    ],
                  ),
                );
              }

              final products = snap.data!.docs.map((d) {
                return Product.fromJson({...d.data() as Map<String, dynamic>, 'id': d.id});
              }).toList();

              return Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.separated(
                  itemCount: products.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  itemBuilder: (context, index) {
                    final p = products[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFF0F0F0),
                        child: Icon(_categoryIcon(p.category),
                            size: 20, color: Colors.black54),
                      ),
                      title: Text(p.name,
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                      subtitle: Text(
                          '${p.category} · Stock: ${p.stock}',
                          style: const TextStyle(fontSize: 12)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Precio
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('S/ ${p.price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              if (p.originalPrice != null)
                                Text('S/ ${p.originalPrice!.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                        decoration: TextDecoration.lineThrough)),
                            ],
                          ),
                          const SizedBox(width: 12),
                          // Toggle publicar
                          Switch(
                            value: p.isPublished,
                            activeColor: Colors.black,
                            onChanged: (val) {
                              db.collection('products').doc(p.id).update({
                                'is_published': val,
                              });
                            },
                          ),
                          // Menú
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert, size: 18),
                            onSelected: (val) {
                              if (val == 'edit') {
                                _showProductForm(context, db, uid, product: p);
                              } else if (val == 'delete') {
                                db.collection('products').doc(p.id).delete();
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                  value: 'edit', child: Text('Editar')),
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

  void _showProductForm(
      BuildContext context, FirebaseFirestore db, String uid,
      {Product? product}) {
    final nameController = TextEditingController(text: product?.name);
    final priceController =
        TextEditingController(text: product?.price.toString());
    final originalPriceController =
        TextEditingController(text: product?.originalPrice?.toString());
    final stockController =
        TextEditingController(text: product?.stock.toString() ?? '1');
    String category = product?.category ?? 'Smartphones';

    final categories = [
      'Smartphones',
      'Laptops',
      'Tablets',
      'Componentes PC',
      'Accesorios',
      'Otros',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text(product == null ? 'Nuevo producto' : 'Editar producto'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                        labelText: 'Nombre del producto',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: category,
                    decoration: const InputDecoration(
                        labelText: 'Categoría',
                        border: OutlineInputBorder()),
                    items: categories
                        .map((c) =>
                            DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) =>
                        setStateDialog(() => category = val!),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: priceController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Precio (S/)',
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: originalPriceController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Precio original (opcional)',
                              border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Stock disponible',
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
                if (nameController.text.isEmpty ||
                    priceController.text.isEmpty) return;

                final data = {
                  'technician_id': uid,
                  'name': nameController.text.trim(),
                  'category': category,
                  'price': double.tryParse(priceController.text) ?? 0,
                  'original_price': originalPriceController.text.isEmpty
                      ? null
                      : double.tryParse(originalPriceController.text),
                  'stock': int.tryParse(stockController.text) ?? 1,
                  'is_published': product?.isPublished ?? false,
                  'image_url': null,
                };

                if (product == null) {
                  await db.collection('products').add({
                    ...data,
                    'created_at': FieldValue.serverTimestamp(),
                  });
                } else {
                  await db.collection('products').doc(product.id).update(data);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white),
              child: Text(product == null ? 'Guardar' : 'Actualizar'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Smartphones':   return Icons.smartphone;
      case 'Laptops':       return Icons.laptop;
      case 'Tablets':       return Icons.tablet;
      case 'Componentes PC':return Icons.memory;
      case 'Accesorios':    return Icons.headphones;
      default:              return Icons.inventory_2_outlined;
    }
  }
}