import 'package:flutter/foundation.dart';
import '../models/patient.dart';

class QueueProvider with ChangeNotifier {
  final List<Patient> _queue = [];

  List<Patient> get queue => List.unmodifiable(_queue);

  void addPatient(Patient patient) {
    _queue.add(patient);
    _sortQueue();
    notifyListeners();
  }

  void _sortQueue() {
    _queue.sort((a, b) {
      if (a.priority != b.priority) {
        return b.priority.compareTo(a.priority);
      }
      return a.arrivalTime.compareTo(b.arrivalTime);
    });
  }

  void removePatient(String id) {
    _queue.removeWhere((patient) => patient.id == id);
    notifyListeners();
  }
}