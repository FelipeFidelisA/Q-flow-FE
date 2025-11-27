import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/patient.dart';
import '../providers/queue_provider.dart';
import '../services/api_service.dart';
import 'triage_screen.dart';

class TriageQueueScreen extends StatefulWidget {
  const TriageQueueScreen({super.key});

  @override
  State<TriageQueueScreen> createState() => _TriageQueueScreenState();
}

class _TriageQueueScreenState extends State<TriageQueueScreen> {
  final _apiService = ApiService();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadQueueFromBackend();
  }

  Future<void> _loadQueueFromBackend() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final queueData = await _apiService.getTriageQueueList();
      print('🟢 Fila carregada do backend: ${queueData.length} pacientes');

      // Para cada item da fila, buscar dados completos do paciente
      final provider = context.read<QueueProvider>();
      provider.clearTriageQueue(); // Limpa antes de recarregar

      for (var queueItem in queueData) {
        final patientId = queueItem['patientId'];
        try {
          final patientData = await _apiService.getPatient(patientId);
          final patient = Patient.fromJson(patientData);
          provider.addToTriageQueue(patient);
          print('🟢 Paciente ${patient.name} adicionado à fila local');
        } catch (e) {
          print('🔴 Erro ao buscar paciente $patientId: $e');
        }
      }

      setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Erro ao carregar fila: $e';
      });
      print('🔴 Erro ao carregar fila: $e');
    }
  }

  Future<void> _callNextPatient() async {
    final provider = context.read<QueueProvider>();
    
    if (provider.triageQueue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nenhum paciente na fila')),
      );
      return;
    }

    final nextPatient = provider.triageQueue.first;
    
    // Navega para triagem
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TriageScreen(
          patientName: nextPatient.name,
          patientId: nextPatient.id,
        ),
      ),
    ).then((_) {
      // Remove do Provider e recarrega do backend após retornar
      provider.removeFromTriageQueue(nextPatient);
      _loadQueueFromBackend();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fila de Triagem'),
        backgroundColor: const Color(0xFF87CEEB),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadQueueFromBackend,
            tooltip: 'Atualizar fila',
          ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          padding: const EdgeInsets.all(40.0),
          child: Consumer<QueueProvider>(
            builder: (context, queueProvider, child) {
              final triageQueue = queueProvider.triageQueue;

              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4682B4), Color(0xFF87CEEB)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'FILA DE TRIAGEM',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Text(
                                '${triageQueue.length}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4682B4),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.access_time,
                                color: Colors.white70, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Atualizado: ${DateTime.now().toString().substring(11, 16)}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (_loading)
                    const Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Carregando fila...'),
                          ],
                        ),
                      ),
                    )
                  else if (_error != null)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, size: 80, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadQueueFromBackend,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4682B4),
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (triageQueue.isEmpty)
                    const Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.queue, size: 100, color: Colors.grey),
                            SizedBox(height: 24),
                            Text(
                              'Nenhum paciente na fila de triagem',
                              style:
                                  TextStyle(fontSize: 24, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Column(
                        children: [
                          // Card destacado do próximo paciente
                          Container(
                            padding: const EdgeInsets.all(24),
                            margin: const EdgeInsets.only(bottom: 24),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB2FFFF).withOpacity(0.5),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFF4682B4),
                                width: 3,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'PRÓXIMO PACIENTE',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4682B4),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  triageQueue.first.name.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  height: 70,
                                  child: ElevatedButton(
                                    onPressed: _callNextPatient,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF4682B4),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: const Text(
                                      'CHAMAR PARA TRIAGEM',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Lista dos demais pacientes
                          Expanded(
                            child: ListView.builder(
                              itemCount: triageQueue.length - 1, // Exclui o primeiro (já mostrado)
                              itemBuilder: (context, index) {
                                final actualIndex = index + 1; // Pula o primeiro
                                final patient = triageQueue[actualIndex];
                                final waitTime =
                                    DateTime.now().difference(patient.arrivalTime);

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.1),
                                        spreadRadius: 2,
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(20),
                                    leading: Container(
                                      width: 60,
                                      height: 60,
                                      decoration: const BoxDecoration(
                                        color: Colors.grey,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${actualIndex + 1}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      patient.name.toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.access_time,
                                                  size: 16, color: Colors.grey),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Chegada: ${patient.arrivalTime.toString().substring(11, 16)}',
                                                style: const TextStyle(fontSize: 16),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              const Icon(Icons.timer,
                                                  size: 16, color: Colors.grey),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Aguardando: ${waitTime.inMinutes}min',
                                                style: const TextStyle(fontSize: 16),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
