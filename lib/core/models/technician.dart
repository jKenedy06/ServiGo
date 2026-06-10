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

  factory Technician.fromJson(Map<String, dynamic> json) => Technician(
        id: json['id'],
        name: json['name'],
        email: json['email'],
        specialty: json['specialty'],
        status: json['status'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'specialty': specialty,
        'status': status,
      };
}