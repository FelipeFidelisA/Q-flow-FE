import 'package:flutter/foundation.dart';
import '../models/patient.dart';

class QueueProvider with ChangeNotifier {
  final List<Patient> _triageQueue = [];
  final List<Patient> _attendanceQueue = [];

  List<Patient> get triageQueue => List.unmodifiable(_triageQueue);
  List<Patient> get attendanceQueue => List.unmodifiable(_attendanceQueue);

  void addToTriageQueue(Patient patient) {
    _triageQueue.add(patient);
    notifyListeners();
  }

  void addToAttendanceQueue(Patient patient) {
    _attendanceQueue.add(patient);
    _sortAttendanceQueue();
    notifyListeners();
  }

  void _sortAttendanceQueue() {
    _attendanceQueue.sort((a, b) {
      if (a.priority != b.priority) {
        return b.priority.compareTo(a.priority);
      }
      return a.arrivalTime.compareTo(b.arrivalTime);
    });
  }

  Patient? callNextFromTriage() {
    if (_triageQueue.isNotEmpty) {
      Patient patient = _triageQueue.removeAt(0);
      notifyListeners();
      return patient;
    }
    return null;
  }

  void removeFromTriageQueue(Patient patient) {
    _triageQueue.removeWhere((p) => p.id == patient.id);
    notifyListeners();
  }

  void removeFromAttendance(String id) {
    _attendanceQueue.removeWhere((patient) => patient.id == id);
    notifyListeners();
  }

  void clearAttendanceQueue() {
    _attendanceQueue.clear();
    notifyListeners();
  }

  void clearTriageQueue() {
    _triageQueue.clear();
    notifyListeners();
  }
}
