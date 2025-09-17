class Patient {
  final String id;
  final String name;
  final DateTime arrivalTime;
  final int priority;
  final String symptoms;

  Patient({
    required this.id,
    required this.name,
    required this.arrivalTime,
    required this.priority,
    required this.symptoms,
  });
}