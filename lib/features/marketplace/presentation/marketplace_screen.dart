import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/product.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  String _selectedCategory = 'Todos';
  final _db = FirebaseFirestore.instance;

  final List<String> _categories = [
    'Todos', 'Smartphones', 'Laptops', 'Tablets', 'Componentes PC', 'Accesorios'
  ];

  Stream<List<Product>> _getProducts() {
    Query query = _db
        .collection('products')
        .where('is_published', isEqualTo: true);

    return query.snapshots().map((snap) => snap.docs
        .map((d) => Product.fromJson({...d.data() as Map<String, dynamic>, 'id': d.id}))
        .toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 800;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Navbar
                _buildNavbar(isMobile),

                // Hero
                _buildHero(isMobile),

                // Aviso anonimato
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 40, vertical: 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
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
                            'La identidad y ubicación del taller se revelan solo al confirmar la compra.',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Sección productos
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 40, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Últimas publicaciones',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

                // Filtros
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 16 : 40),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedCategory = cat),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.black
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: isSelected
                                    ? Colors.black
                                    : const Color(0xFFDDDDDD)),
                          ),
                          child: Text(cat,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.grey,
                                  fontWeight: isSelected
                                      ? FontWeight.w500
                                      : FontWeight.normal)),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // Grid de productos
                StreamBuilder<List<Product>>(
                  stream: _getProducts(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(),
                      ));
                    }

                    var products = snap.data ?? [];

                    if (_selectedCategory != 'Todos') {
                      products = products
                          .where((p) => p.category == _selectedCategory)
                          .toList();
                    }

                    if (products.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(60),
                        child: Center(
                          child: Text('No hay productos en esta categoría',
                              style: TextStyle(color: Colors.grey)),
                        ),
                      );
                    }

                    final columns = isMobile ? 2 : 4;
                    return Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16 : 40),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.78,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) =>
                            _buildProductCard(products[index]),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 60),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNavbar(bool isMobile) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 40, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('SERVIGO',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2)),
          if (!isMobile)
            Row(
              children: [
                _navLink('Shop'),
                _navLink('¿Cómo funciona?'),
              ],
            ),
          Row(
            children: [
              if (!isMobile)
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Iniciar sesión',
                      style: TextStyle(color: Colors.black)),
                ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => context.go('/login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                ),
                child: const Text('Workspace',
                    style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHero(bool isMobile) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 40),
      height: isMobile ? 260 : 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.black,
      ),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 24 : 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white24),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Liquidación técnica verificada',
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.white60,
                      letterSpacing: 1)),
            ),
            const SizedBox(height: 16),
            Text(
              'Stock con baja\nrotación a precio real.',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 24 : 36,
                  fontWeight: FontWeight.bold,
                  height: 1.2),
            ),
            const SizedBox(height: 12),
            const Text(
              'Repuestos y accesorios de talleres técnicos.\nHasta 70% de descuento. Vendedor anónimo.',
              style: TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
              ),
              child: const Text('Ver productos',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFEEEEEE)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF8F8F8),
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: product.imageUrl != null
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12)),
                      child: Image.network(product.imageUrl!,
                          fit: BoxFit.cover),
                    )
                  : Center(
                      child: Icon(_categoryIcon(product.category),
                          size: 40, color: Colors.grey[300]),
                    ),
            ),
          ),
          // Info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.category,
                    style: const TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        letterSpacing: 0.5)),
                const SizedBox(height: 2),
                Text(product.name,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('S/ ${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    if (product.originalPrice != null) ...[
                      const SizedBox(width: 6),
                      Text(
                          'S/ ${product.originalPrice!.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough)),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('-${product.discountPercent}%',
                            style: TextStyle(
                                fontSize: 9,
                                color: Colors.green[700],
                                fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navLink(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(title,
          style: const TextStyle(fontSize: 14, color: Colors.black87)),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Smartphones':    return Icons.smartphone;
      case 'Laptops':        return Icons.laptop;
      case 'Tablets':        return Icons.tablet;
      case 'Componentes PC': return Icons.memory;
      case 'Accesorios':     return Icons.headphones;
      default:               return Icons.devices_other;
    }
  }
}