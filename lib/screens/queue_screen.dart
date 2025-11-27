import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/patient.dart';
import '../providers/queue_provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'triage_queue_screen.dart';

class QueueScreen extends StatefulWidget {
  const QueueScreen({super.key});

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  final _apiService = ApiService();
  final _authService = AuthService();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    setState(() => _loading = true);

    try {
      final tenantId = await _authService.getTenantId() ?? 1;
      print('🔵 Carregando pacientes do tenant $tenantId');
      final patientsData = await _apiService.getAllPatients(tenantId);
      print('🔵 Total de pacientes recebidos: ${patientsData.length}');

      if (mounted) {
        final provider = context.read<QueueProvider>();
        provider.clearAttendanceQueue();

        int addedCount = 0;
        for (var patientData in patientsData) {
          print('🔵 Paciente: ${patientData['name']} | priority: ${patientData['priority']} | assignedPriority: ${patientData['assignedPriority']} | suggestedPriority: ${patientData['suggestedPriority']}');
          // Adiciona se tiver assignedPriority, priority OU suggestedPriority definido
          final priorityValue = patientData['assignedPriority'] ?? patientData['priority'] ?? patientData['suggestedPriority'];
          if (priorityValue != null && priorityValue.toString().isNotEmpty) {
            final patient = Patient.fromJson(patientData);
            provider.addToAttendanceQueue(patient);
            addedCount++;
            print('🟢 Paciente ${patient.name} adicionado à fila de atendimento (prioridade: $priorityValue)');
          } else {
            print('🔴 Paciente ${patientData['name']} ignorado (sem prioridade)');
          }
        }
        print('🟢 Total adicionado à fila: $addedCount');
      }
    } catch (e) {
      print('🔴 Erro ao carregar pacientes: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 5:
        return const Color(0xFFD32F2F); // Vermelho - Emergência
      case 4:
        return const Color(0xFFFF6F00); // Laranja - Muito Urgente
      case 3:
        return const Color(0xFFFBC02D); // Amarelo - Urgente
      case 2:
        return const Color(0xFF388E3C); // Verde - Pouco Urgente
      default:
        return const Color(0xFF1976D2); // Azul - Não Urgente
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
        return 'VERMELHO';
      case 4:
        return 'LARANJA';
      case 3:
        return 'AMARELO';
      case 2:
        return 'VERDE';
      default:
        return 'AZUL';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fila de Atendimento'),
        backgroundColor: const Color(0xFF87CEEB),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: _loadPatients,
            icon: const Icon(Icons.refresh, size: 28),
            tooltip: 'Atualizar',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TriageQueueScreen(),
                ),
              );
            },
            icon: const Icon(Icons.medical_services, size: 28),
            tooltip: 'Fila de Triagem',
          ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          padding: const EdgeInsets.all(40.0),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Consumer<QueueProvider>(
                  builder: (context, queueProvider, child) {
                    final queue = queueProvider.attendanceQueue;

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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'FILA DE ATENDIMENTO',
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
                                      '${queue.length}',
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
                        if (queue.isEmpty)
                          const Expanded(
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.queue,
                                      size: 100, color: Colors.grey),
                                  SizedBox(height: 24),
                                  Text(
                                    'Nenhum paciente na fila de atendimento',
                                    style: TextStyle(
                                        fontSize: 24, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Expanded(
                            child: ListView.builder(
                              itemCount: queue.length,
                              itemBuilder: (context, index) {
                                final patient = queue[index];
                                final waitTime = DateTime.now()
                                    .difference(patient.arrivalTime);
                                final isNext = index == 0;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: isNext
                                        ? _getPriorityColor(patient.priority)
                                            .withOpacity(0.1)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.1),
                                        spreadRadius: 2,
                                        blurRadius: 8,
                                      ),
                                    ],
                                    border: isNext
                                        ? Border.all(
                                            color: _getPriorityColor(
                                                patient.priority),
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(20),
                                    leading: Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        color:
                                            _getPriorityColor(patient.priority),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${index + 1}',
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
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                        color: isNext
                                            ? _getPriorityColor(
                                                patient.priority)
                                            : Colors.black,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.access_time,
                                                  size: 16, color: Colors.grey),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Chegada: ${patient.arrivalTime.toString().substring(11, 16)}',
                                                style: const TextStyle(
                                                    fontSize: 16),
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
                                                style: const TextStyle(
                                                    fontSize: 16),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: _getPriorityColor(
                                                patient.priority),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            _getManchesterCode(
                                                patient.priority),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text(
                                            'Atender Paciente',
                                            style: TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          contentPadding: const EdgeInsets.all(24),
                                          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
                                          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                patient.name,
                                                style: const TextStyle(
                                                    fontSize: 24,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              const SizedBox(height: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: _getPriorityColor(
                                                          patient.priority)
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      width: 28,
                                                      height: 28,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            _getPriorityColor(
                                                                patient
                                                                    .priority),
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          'Código: ${_getManchesterCode(patient.priority)}',
                                                          style: const TextStyle(
                                                              fontSize: 18,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                        ),
                                                        Text(
                                                          _getPriorityText(patient.priority),
                                                          style: const TextStyle(fontSize: 16),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 16),
                                              const Text(
                                                'Confirmar atendimento do paciente?',
                                                style: TextStyle(fontSize: 20),
                                              ),
                                            ],
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: const Text(
                                                'CANCELAR',
                                                style: TextStyle(fontSize: 20),
                                              ),
                                            ),
                                            ElevatedButton(
                                              onPressed: () {
                                                queueProvider
                                                    .removeFromAttendance(
                                                        patient.id);
                                                Navigator.pop(context);
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    const Color(0xFF4682B4),
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 32,
                                                        vertical: 16),
                                              ),
                                              child: const Text(
                                                'ATENDER',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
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
