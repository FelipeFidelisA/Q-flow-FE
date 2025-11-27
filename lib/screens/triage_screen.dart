import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'classification_screen.dart';

class TriageScreen extends StatefulWidget {
  final String patientName;
  final String patientId;

  const TriageScreen({
    super.key,
    required this.patientName,
    required this.patientId,
  });

  @override
  State<TriageScreen> createState() => _TriageScreenState();
}

class _TriageScreenState extends State<TriageScreen> {
  final _apiService = ApiService();
  // Prioridade local não mais usada (backend decide); mantida apenas se futura lógica extra for adicionada.
  bool _submitting = false;
  bool _loadingQuestions = true;
  String? _error;
  List<Map<String, dynamic>> _questions = [];
  final Map<String, dynamic> _formValues = {};
  // Controllers vitais
  final _oxygenController = TextEditingController(text: '95');
  final _systolicController = TextEditingController(text: '120');
  final _diastolicController = TextEditingController(text: '80');
  final _heartRateController = TextEditingController(text: '75');
  final _respiratoryRateController = TextEditingController(text: '16');
  final _temperatureController = TextEditingController(text: '37');

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _loadingQuestions = true;
      _error = null;
    });
    try {
      final list = await _apiService.getTriageFormQuestions();
      // Inicializa valores booleanos false
      for (final q in list) {
        if (q['type'] == 'boolean') {
          _formValues[q['key']] = false;
        }
      }
      setState(() {
        _questions = list;
        _loadingQuestions = false;
      });
    } catch (e) {
      setState(() {
        _loadingQuestions = false;
        _error = 'Erro ao carregar perguntas: $e';
      });
    }
  }

  // Remove lógica de perguntas estáticas; perguntas vem do backend.

  void _submit() async {
    setState(() => _submitting = true);
    final body = <String, dynamic>{
      ..._formValues,
      'oxygenSaturation': double.tryParse(_oxygenController.text) ?? 95.0,
      'systolicPressure': int.tryParse(_systolicController.text) ?? 120,
      'diastolicPressure': int.tryParse(_diastolicController.text) ?? 80,
      'heartRate': int.tryParse(_heartRateController.text) ?? 75,
      'respiratoryRate': int.tryParse(_respiratoryRateController.text) ?? 16,
      'temperature': double.tryParse(_temperatureController.text) ?? 37.0,
    };
    try {
      final suggested = await _apiService.submitTriageForm(
        patientId: int.parse(widget.patientId),
        formData: body,
      );
      setState(() => _submitting = false);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ClassificationScreen(
            patientName: widget.patientName,
            patientId: widget.patientId,
            suggestedPriority: _mapColorToInt(suggested),
            apiSuggestedPriority: suggested,
          ),
        ),
      );
    } catch (e) {
      print('🔴 Erro ao submeter triagem: $e');
      setState(() => _submitting = false);
      if (!mounted) return;
      
      String errorMessage = 'Falha ao enviar triagem: $e';
      
      // Tratamento específico para 403
      if (e.toString().contains('403') || e.toString().contains('Forbidden')) {
        errorMessage = 'Acesso negado. Verifique se:\n'
            '• Você tem permissão para realizar triagem\n'
            '• O paciente pertence ao seu tenant\n'
            '• Seu token de autenticação é válido';
      } else if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        errorMessage = 'Sessão expirada. Faça login novamente.';
      } else if (e.toString().contains('404')) {
        errorMessage = 'Endpoint de triagem não encontrado no servidor.';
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

  int _mapColorToInt(String code) {
    switch (code.toUpperCase()) {
      case 'RED':
        return 5;
      case 'ORANGE':
        return 4;
      case 'YELLOW':
        return 3;
      case 'GREEN':
        return 2;
      case 'BLUE':
      default:
        return 1;
    }
  }

  // Funções antigas de cálculo local removidas (backend retorna prioridade Manchester)

  // Remove lógica antiga de navegação por perguntas sequenciais.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Triagem - ${widget.patientName}'),
        backgroundColor: const Color(0xFF87CEEB),
        foregroundColor: Colors.white,
      ),
      body: _loadingQuestions
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 64),
                      const SizedBox(height: 16),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _loadQuestions,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4682B4),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Tentar novamente'),
                      )
                    ],
                  ),
                )
              : Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFFB2FFFF).withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.medical_information, size: 72, color: Color(0xFF4682B4)),
                              SizedBox(height: 12),
                              Text(
                                'FORMULÁRIO DE TRIAGEM',
                                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        Expanded(
                          child: ListView(
                            children: [
                              _buildVitalsSection(),
                              const SizedBox(height: 24),
                              _buildBooleanSection(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 70,
                          child: ElevatedButton(
                            onPressed: _submitting ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4682B4),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: _submitting
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                                    'ENVIAR TRIAGEM',
                                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildVitalsSection() {
    return Container(
          padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sinais Vitais', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _vitalField('Sat. O2 (%)', _oxygenController),
                  _vitalField('PA Sistólica (mmHg)', _systolicController),
                  _vitalField('PA Diastólica (mmHg)', _diastolicController),
                  _vitalField('FC (bpm)', _heartRateController),
                  _vitalField('FR (rpm)', _respiratoryRateController),
                  _vitalField('Temp (°C)', _temperatureController),
                ],
              ),
            ],
      ),
    );
  }

  Widget _vitalField(String label, TextEditingController controller) {
    return SizedBox(
      width: 300,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(fontSize: 22),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildBooleanSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Critérios Clínicos', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ..._questions.where((q) => q['type'] == 'boolean').map((q) {
            final key = q['key'];
            return SwitchListTile(
              title: Text(q['label'] ?? key),
              subtitle: q['description'] != null ? Text(q['description']) : null,
              value: _formValues[key] ?? false,
              activeColor: const Color(0xFF4682B4),
              onChanged: (val) {
                setState(() {
                  _formValues[key] = val;
                });
              },
            );
          }).toList(),
        ],
      ),
    );
  }

  // Remove widgets antigos.
}
