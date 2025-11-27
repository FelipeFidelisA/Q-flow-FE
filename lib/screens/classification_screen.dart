import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/patient.dart';
import '../providers/queue_provider.dart';
import '../services/api_service.dart';
import 'queue_screen.dart';

class ClassificationScreen extends StatefulWidget {
  final String patientName;
  final String patientId;
  final int suggestedPriority;
  final String? apiSuggestedPriority;

  const ClassificationScreen({
    super.key,
    required this.patientName,
    required this.patientId,
    required this.suggestedPriority,
    this.apiSuggestedPriority,
  });

  @override
  State<ClassificationScreen> createState() => _ClassificationScreenState();
}

class _ClassificationScreenState extends State<ClassificationScreen> {
  final _apiService = ApiService();
  int? _selectedPriority;
  bool _loading = false;

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 5:
        return const Color(0xFFD32F2F); // Vermelho
      case 4:
        return const Color(0xFFFF6F00); // Laranja
      case 3:
        return const Color(0xFFFBC02D); // Amarelo
      case 2:
        return const Color(0xFF388E3C); // Verde
      default:
        return const Color(0xFF1976D2); // Azul
    }
  }

  String _getPriorityText(int priority) {
    switch (priority) {
      case 5:
        return 'EMERGÊNCIA';
      case 4:
        return 'MUITO URGENTE';
      case 3:
        return 'URGENTE';
      case 2:
        return 'POUCO URGENTE';
      default:
        return 'NÃO URGENTE';
    }
  }

  String _getManchesterCode(int priority) {
    switch (priority) {
      case 5:
        return 'RED';
      case 4:
        return 'ORANGE';
      case 3:
        return 'YELLOW';
      case 2:
        return 'GREEN';
      default:
        return 'BLUE';
    }
  }

  void _confirmClassification() async {
    if (_selectedPriority == null) return;

    setState(() => _loading = true);

    try {
      // Envia prioridade para API
      final priorityString = priorityToApiString(_selectedPriority!);
      await _apiService.setPatientPriority(
        patientId: int.parse(widget.patientId),
        priority: priorityString,
      );

      // Cria paciente local para fila
      final patient = Patient(
        id: widget.patientId,
        name: widget.patientName,
        arrivalTime: DateTime.now(),
        priority: _selectedPriority!,
        symptoms: 'Triagem realizada',
      );

      if (mounted) {
        context.read<QueueProvider>().addToAttendanceQueue(patient);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const QueueScreen()),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      if (!mounted) return;
      String errorMessage = 'Erro ao salvar prioridade: $e';
      if (e.toString().contains('403')) {
        errorMessage = 'Acesso negado ao definir prioridade. Verifique se você possui permissão (ex.: ROLE_NURSE/ROLE_DOCTOR) e se o paciente pertence ao seu tenant.';
      } else if (e.toString().contains('401')) {
        errorMessage = 'Sessão expirada. Faça login novamente.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  String priorityToApiString(int priority) {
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(40.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB2FFFF).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.medical_services,
                        size: 60,
                        color: Color(0xFF4682B4),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.patientName.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(widget.suggestedPriority)
                        .withOpacity(0.1),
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
                          fontSize: 18,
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
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      _getPriorityColor(widget.suggestedPriority),
                                ),
                              ),
                              Text(
                                _getPriorityText(widget.suggestedPriority),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'CLASSIFICAÇÃO FINAL (Enfermeiro):',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ...[5, 4, 3, 2, 1].map((priority) {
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
                                : (isSuggested
                                    ? _getPriorityColor(priority)
                                        .withOpacity(0.5)
                                    : Colors.grey.shade300),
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
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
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
                  }),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 70,
                  child: ElevatedButton(
                    onPressed: (_loading || _selectedPriority == null)
                        ? null
                        : _confirmClassification,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4682B4),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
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
      ),
    );
  }
}
