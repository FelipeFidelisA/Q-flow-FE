class Patient {
  final String id;
  final String name;
  final DateTime arrivalTime;
  final int priority;
  final String symptoms;
  final int? tenantId;
  final String? suggestedPriority;
  final String? apiPriority;

  Patient({
    required this.id,
    required this.name,
    required this.arrivalTime,
    required this.priority,
    required this.symptoms,
    this.tenantId,
    this.suggestedPriority,
    this.apiPriority,
  });

  // Criar Patient a partir de JSON da API
  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'].toString(),
      name: json['name'],
      arrivalTime: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      priority:
          _priorityFromString(json['priority'] ?? json['suggestedPriority']),
      symptoms: 'Aguardando triagem',
      tenantId: json['tenantId'],
      suggestedPriority: json['suggestedPriority'],
      apiPriority: json['priority'],
    );
  }

  // Converter Patient para JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'tenantId': tenantId,
      'priority': _priorityToString(priority),
      'suggestedPriority': suggestedPriority,
    };
  }

  // Converter prioridade string (API) para int (local)
  static int _priorityFromString(String? priority) {
    switch (priority?.toUpperCase()) {
      case 'IMMEDIATE':
      case 'RED':
        return 5; // Emergência
      case 'VERY_URGENT':
      case 'ORANGE':
        return 4; // Muito urgente
      case 'URGENT':
      case 'YELLOW':
        return 3; // Urgente
      case 'STANDARD':
      case 'GREEN':
        return 2; // Pouco urgente
      case 'NON_URGENT':
      case 'BLUE':
        return 1; // Não urgente
      default:
        return 1;
    }
  }

  static String _priorityToString(int priority) {
    switch (priority) {
      case 5:
        return 'IMMEDIATE';
      case 4:
        return 'VERY_URGENT';
      case 3:
        return 'URGENT';
      case 2:
        return 'STANDARD';
      default:
        return 'NON_URGENT';
    }
  }
}
