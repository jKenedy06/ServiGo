class Client {
  final String id;
  final String technicianId;
  final String name;
  final String phone;
  final String? email;
  final String? notes;
  final DateTime createdAt;

  Client({
    required this.id,
    required this.technicianId,
    required this.name,
    required this.phone,
    this.email,
    this.notes,
    required this.createdAt,
  });

  factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json['id'] ?? '',
        technicianId: json['technician_id'] ?? '',
        name: json['name'] ?? '',
        phone: json['phone'] ?? '',
        email: json['email'],
        notes: json['notes'],
        createdAt: json['created_at'] != null
            ? (json['created_at'] as dynamic).toDate()
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'technician_id': technicianId,
        'name': name,
        'phone': phone,
        'email': email,
        'notes': notes,
      };
}