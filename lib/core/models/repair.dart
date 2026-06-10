class Repair {
  final String id;
  final String clientId;
  final String technicianId;
  final String deviceType;
  final String deviceModel;
  final String issue;
  final String status;
  final double? price;
  final DateTime createdAt;

  Repair({
    required this.id,
    required this.clientId,
    required this.technicianId,
    required this.deviceType,
    required this.deviceModel,
    required this.issue,
    required this.status,
    this.price,
    required this.createdAt,
  });

  static const String received   = 'received';
  static const String diagnosing = 'diagnosing';
  static const String repairing  = 'repairing';
  static const String ready      = 'ready';
  static const String delivered  = 'delivered';

  static const Map<String, String> statusLabels = {
    'received':   'Recibido',
    'diagnosing': 'Diagnóstico',
    'repairing':  'Reparando',
    'ready':      'Listo',
    'delivered':  'Entregado',
  };

  factory Repair.fromJson(Map<String, dynamic> json) => Repair(
        id: json['id'] ?? '',
        clientId: json['client_id'] ?? '',
        technicianId: json['technician_id'] ?? '',
        deviceType: json['device_type'] ?? '',
        deviceModel: json['device_model'] ?? '',
        issue: json['issue'] ?? '',
        status: json['status'] ?? 'received',
        price: (json['price'] as num?)?.toDouble(),
        createdAt: json['created_at'] != null
            ? (json['created_at'] as dynamic).toDate()
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'client_id': clientId,
        'technician_id': technicianId,
        'device_type': deviceType,
        'device_model': deviceModel,
        'issue': issue,
        'status': status,
        'price': price,
      };
}