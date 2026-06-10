class Product {
  final String id;
  final String title;
  final double originalPrice;
  final double discountPrice;
  final String imageUrl;
  final String condition; // e.g., "New", "Used", "For parts"

  Product({
    required this.id,
    required this.title,
    required this.originalPrice,
    required this.discountPrice,
    required this.imageUrl,
    required this.condition,
  });
}

// Mock data for UI layout prototyping
final List<Product> mockProducts = [
  Product(
    id: '1',
    title: 'Original iPhone 13 Pro Screen Replacement (Minor scratch)',
    originalPrice: 250.00,
    discountPrice: 120.00,
    imageUrl: 'https://images.unsplash.com/photo-1601784551446-20c9e07cd56e?q=80&w=400&auto=format&fit=crop',
    condition: 'Spare Part',
  ),
  Product(
    id: '2',
    title: 'Corsair 16GB DDR4 RAM Memory (Open Box)',
    originalPrice: 85.00,
    discountPrice: 45.00,
    imageUrl: 'https://images.unsplash.com/photo-1562976540-1502c2145186?q=80&w=400&auto=format&fit=crop',
    condition: 'Like New',
  ),
  Product(
    id: '3',
    title: 'Samsung S21 Generic Battery Replacement',
    originalPrice: 40.00,
    discountPrice: 15.00,
    imageUrl: 'https://images.unsplash.com/photo-1610945415295-d9bbf067e59c?q=80&w=400&auto=format&fit=crop',
    condition: 'New',
  ),
  Product(
    id: '4',
    title: 'MacBook Air 2020 (Dead Logic Board - For Parts Only)',
    originalPrice: 300.00,
    discountPrice: 150.00,
    imageUrl: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?q=80&w=400&auto=format&fit=crop',
    condition: 'For Parts',
  ),
];