/// Mapeia prioridade int (local) para string da API (Manchester cores)
String priorityToString(int priority) {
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

/// Mapeia prioridade string (API Manchester) para int (local)
int priorityFromApiString(String? priority) {
  switch (priority?.toUpperCase()) {
    case 'RED':
      return 5;
    case 'ORANGE':
      return 4;
    case 'YELLOW':
      return 3;
    case 'GREEN':
      return 2;
    case 'BLUE':
      return 1;
    default:
      return 1;
  }
}
