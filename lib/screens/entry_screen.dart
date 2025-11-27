import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/patient.dart';
import '../providers/queue_provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'triage_queue_screen.dart';

class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  final _nameController = TextEditingController();
  final _apiService = ApiService();
  final _authService = AuthService();
  bool _loading = false;

  void _addPatient() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite o nome do paciente')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // Obter tenantId do usuário logado
      final tenantId = await _authService.getTenantId() ?? 1;
      print('🟢 TenantId: $tenantId');

      // Criar paciente na API
      final patientData = await _apiService.createPatient(
        name: _nameController.text,
        tenantId: tenantId,
      );
      print('🟢 Paciente criado: $patientData');

      // Converter para modelo local
      final patient = Patient.fromJson(patientData);
      print('🟢 Patient ID: ${patient.id}');

      // Adicionar à fila de triagem no backend
      print('🟡 Adicionando à fila de triagem (patientId: ${patient.id})...');
      await _apiService.addToTriageQueue(int.parse(patient.id));
      print('🟢 Adicionado à fila de triagem com sucesso!');

      // Adicionar à fila local
      if (mounted) {
        context.read<QueueProvider>().addToTriageQueue(patient);
        _nameController.clear();

        setState(() => _loading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Paciente adicionado à fila de triagem'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const TriageQueueScreen(),
          ),
        );
      }
    } catch (e) {
      print('🔴 ERRO ao adicionar paciente: $e');
      setState(() => _loading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao criar paciente: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entrada - Emergência'),
        backgroundColor: const Color(0xFF87CEEB),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            padding: const EdgeInsets.all(60.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: const Color(0xFFB2FFFF).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Image.asset(
                  'lib/images/QFlow_logo-removebg-preview.png',
                  width: 200,
                  height: 200,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.local_hospital,
                      size: 150,
                      color: Color(0xFF4682B4),
                    );
                  },
                ),
              ),
              const SizedBox(height: 60),
              const Text(
                'Sistema de Triagem',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              const Text(
                'Emergência Hospitalar',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 80),
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: TextField(
                  controller: _nameController,
                  style: const TextStyle(fontSize: 24),
                  decoration: InputDecoration(
                    labelText: 'Nome completo do paciente',
                    labelStyle: const TextStyle(fontSize: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    prefixIcon: const Icon(Icons.person, size: 36),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.all(28),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 70,
                child: ElevatedButton(
                  onPressed: _loading ? null : _addPatient,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4682B4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(28),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 3,
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'ADICIONAR À TRIAGEM',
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
        ),
      ),
    );
  }
}
