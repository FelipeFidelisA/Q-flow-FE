import 'package:flutter/material.dart';
import 'classification_screen.dart';

class TriageScreen extends StatefulWidget {
  final String patientName;

  const TriageScreen({super.key, required this.patientName});

  @override
  State<TriageScreen> createState() => _TriageScreenState();
}

class _TriageScreenState extends State<TriageScreen> {
  int _currentQuestion = 0;
  int _priority = 1;
  final _ageController = TextEditingController();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'Idade do paciente:',
      'type': 'input',
      'inputType': 'age'
    },
    {
      'question': 'Pressão arterial (sistólica/diastólica):',
      'type': 'input',
      'inputType': 'pressure'
    },
    {
      'question': 'Histórico médico:',
      'type': 'buttons',
      'answers': [
        {'text': 'Diabetes + Cardiopatia', 'priority': 4},
        {'text': 'Apenas Diabetes', 'priority': 3},
        {'text': 'Apenas Cardiopatia', 'priority': 3},
        {'text': 'Nenhuma doença', 'priority': 1},
      ]
    },
    {
      'question': 'Sintomas principais:',
      'type': 'buttons',
      'answers': [
        {'text': 'Dor no peito intensa', 'priority': 5},
        {'text': 'Falta de ar severa', 'priority': 5},
        {'text': 'Dor moderada', 'priority': 3},
        {'text': 'Sintomas leves', 'priority': 2},
      ]
    },
  ];

  void _answerQuestion(int priority) {
    if (priority > _priority) {
      _priority = priority;
    }
    _nextQuestion();
  }

  void _nextQuestion() {
    if (_currentQuestion < _questions.length - 1) {
      setState(() {
        _currentQuestion++;
      });
    } else {
      _finishTriage();
    }
  }

  int _calculateAgePriority(int age) {
    if (age < 1) return 4;
    if (age <= 15) return 3;
    if (age <= 64) return 2;
    return 3;
  }

  int _calculatePressurePriority(int systolic, int diastolic) {
    if (systolic > 180 || diastolic > 110) return 5;
    if (systolic >= 140 || diastolic >= 90) return 3;
    if (systolic < 90 || diastolic < 60) return 4;
    return 1;
  }

  void _handleInputSubmit() {
    if (_questions[_currentQuestion]['inputType'] == 'age') {
      int age = int.tryParse(_ageController.text) ?? 0;
      if (age > 0) {
        int priority = _calculateAgePriority(age);
        if (priority > _priority) _priority = priority;
        _nextQuestion();
      }
    } else if (_questions[_currentQuestion]['inputType'] == 'pressure') {
      int systolic = int.tryParse(_systolicController.text) ?? 0;
      int diastolic = int.tryParse(_diastolicController.text) ?? 0;
      if (systolic > 0 && diastolic > 0) {
        int priority = _calculatePressurePriority(systolic, diastolic);
        if (priority > _priority) _priority = priority;
        _nextQuestion();
      }
    }
  }

  void _finishTriage() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ClassificationScreen(
          patientName: widget.patientName,
          suggestedPriority: _priority,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentQuestion];

    return Scaffold(
      appBar: AppBar(
        title: Text('Triagem - ${widget.patientName}'),
        backgroundColor: const Color(0xFF87CEEB),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          padding: const EdgeInsets.all(60.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFB2FFFF).withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: (_currentQuestion + 1) / _questions.length,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4682B4)),
                    minHeight: 12,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Pergunta ${_currentQuestion + 1} de ${_questions.length}',
                    style: const TextStyle(fontSize: 24, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Text(
                question['question'],
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 48),
            Expanded(
              child: question['type'] == 'input'
                  ? _buildInputWidget(question)
                  : _buildButtonsWidget(question),
            ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputWidget(Map<String, dynamic> question) {
    if (question['inputType'] == 'age') {
      return Column(
        children: [
          TextField(
            controller: _ageController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 24),
            decoration: InputDecoration(
              labelText: 'Digite a idade em anos',
              labelStyle: const TextStyle(fontSize: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              prefixIcon: const Icon(Icons.cake, size: 32),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.all(24),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 70,
            child: ElevatedButton(
              onPressed: _handleInputSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4682B4),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'PRÓXIMA',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _systolicController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 24),
                  decoration: InputDecoration(
                    labelText: 'Sistólica',
                    labelStyle: const TextStyle(fontSize: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.all(20),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              const Text('/', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _diastolicController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 24),
                  decoration: InputDecoration(
                    labelText: 'Diastólica',
                    labelStyle: const TextStyle(fontSize: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.all(20),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Ex: 120/80 mmHg',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 70,
            child: ElevatedButton(
              onPressed: _handleInputSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4682B4),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'PRÓXIMA',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      );
    }
  }

  Widget _buildButtonsWidget(Map<String, dynamic> question) {
    return ListView(
      children: question['answers'].map<Widget>((answer) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: SizedBox(
            width: double.infinity,
            height: 70,
            child: ElevatedButton(
              onPressed: () => _answerQuestion(answer['priority']),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4682B4),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 3,
              ),
              child: Text(
                answer['text'],
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}