import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/patient.dart';
import '../providers/queue_provider.dart';
import 'queue_screen.dart';

class ClassificationScreen extends StatefulWidget {
  final String patientName;
  final int suggestedPriority;

  const ClassificationScreen({
    super.key,
    required this.patientName,
    required this.suggestedPriority,
  });

  @override
  State<ClassificationScreen> createState() => _ClassificationScreenState();
}

class _ClassificationScreenState extends State<ClassificationScreen> {
  int? _selectedPriority;

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 5: return const Color(0xFFD32F2F); // Vermelho
      case 4: return const Color(0xFFFF6F00); // Laranja
      case 3: return const Color(0xFFFBC02D); // Amarelo
      case 2: return const Color(0xFF388E3C); // Verde
      default: return const Color(0xFF1976D2); // Azul
    }
  }

  String _getPriorityText(int priority) {
    switch (priority) {
      case 5: return 'EMERGÊNCIA';
      case 4: return 'MUITO URGENTE';
      case 3: return 'URGENTE';
      case 2: return 'POUCO URGENTE';
      default: return 'NÃO URGENTE';
    }
  }

  String _getManchesterCode(int priority) {
    switch (priority) {
      case 5: return 'VERMELHO';
      case 4: return 'LARANJA';
      case 3: return 'AMARELO';
      case 2: return 'VERDE';
      default: return 'AZUL';
    }
  }

  void _confirmClassification() {
    if (_selectedPriority != null) {
      final patient = Patient(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: widget.patientName,
        arrivalTime: DateTime.now(),
        priority: _selectedPriority!,
        symptoms: 'Triagem realizada',
      );

      context.read<QueueProvider>().addToAttendanceQueue(patient);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const QueueScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classificação Manchester'),
        backgroundColor: const Color(0xFF87CEEB),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFFB2FFFF).withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.medical_services,
                    size: 80,
                    color: Color(0xFF4682B4),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    widget.patientName.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: _getPriorityColor(widget.suggestedPriority).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _getPriorityColor(widget.suggestedPriority),
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'SUGESTÃO DO SISTEMA:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _getPriorityColor(widget.suggestedPriority),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getManchesterCode(widget.suggestedPriority),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: _getPriorityColor(widget.suggestedPriority),
                            ),
                          ),
                          Text(
                            _getPriorityText(widget.suggestedPriority),
                            style: const TextStyle(fontSize: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            const Text(
              'CLASSIFICAÇÃO FINAL (Enfermeiro):',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: [5, 4, 3, 2, 1].map((priority) {
                  bool isSelected = _selectedPriority == priority;
                  bool isSuggested = priority == widget.suggestedPriority;
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected 
                              ? _getPriorityColor(priority)
                              : (isSuggested ? _getPriorityColor(priority).withOpacity(0.5) : Colors.grey.shade300),
                          width: isSelected ? 3 : (isSuggested ? 2 : 1),
                        ),
                      ),
                      child: ListTile(
                        onTap: () {
                          setState(() {
                            _selectedPriority = priority;
                          });
                        },
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _getPriorityColor(priority),
                            shape: BoxShape.circle,
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                        title: Text(
                          _getManchesterCode(priority),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _getPriorityColor(priority),
                          ),
                        ),
                        subtitle: Text(_getPriorityText(priority)),
                        trailing: isSuggested
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'SUGERIDO',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 70,
              child: ElevatedButton(
                onPressed: _selectedPriority != null ? _confirmClassification : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4682B4),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'CONFIRMAR CLASSIFICAÇÃO',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}