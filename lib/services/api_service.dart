import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiService {
  // Permite sobrescrever a URL da API via --dart-define=API_BASE_URL=... na execução.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );
  final AuthService _authService = AuthService();

  // ========== AUTENTICAÇÃO ==========

  /// POST /auth/login
  Future<String> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        return response.body; // Token JWT
      } else {
        // Tenta extrair mensagem amigável se vier JSON
        String mensagem = response.body;
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map && decoded['message'] is String) {
            mensagem = decoded['message'];
          }
        } catch (_) {}

        switch (response.statusCode) {
          case 400:
            throw ApiException(response.statusCode, 'Dados inválidos. Verifique e-mail e senha.');
          case 401:
            throw ApiException(response.statusCode, 'Credenciais incorretas.');
          case 404:
            throw ApiException(response.statusCode, 'Endpoint /auth/login não encontrado.');
          case 500:
            throw ApiException(response.statusCode, 'Erro interno no servidor.');
          default:
            throw ApiException(response.statusCode, mensagem);
        }
      }
    } on http.ClientException {
      throw ApiException(0, 'Falha de conexão com o servidor. Verifique se a API está rodando e CORS habilitado.');
    } catch (e) {
      throw ApiException(0, 'Erro inesperado ao tentar login: $e');
    }
  }

  /// POST /auth/register
  Future<void> register({
    required int tenantId,
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final payload = {
      'tenantId': tenantId,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
    };

    print('🔵 Registrando: $payload');

    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    print('🔴 Status: ${response.statusCode} | Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Erro ${response.statusCode}: ${response.body}');
    }
  }

  // ========== TENANTS ==========

  /// POST /tenants/create
  Future<Map<String, dynamic>> createTenant({
    required String name,
    required String cnpj,
    required String city,
  }) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/tenants/create'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'name': name, 'CNPJ': cnpj, 'city': city}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
          'Falha ao criar tenant: ${response.statusCode} - ${response.body}');
    }
  }

  // ========== PACIENTES ==========

  /// POST /patients/create
  Future<Map<String, dynamic>> createPatient({
    required String name,
    required int tenantId,
  }) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/patients/create'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'name': name, 'tenantId': tenantId}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
          'Falha ao criar paciente: ${response.statusCode} - ${response.body}');
    }
  }

  /// GET /patients/{patientId}
  Future<Map<String, dynamic>> getPatient(int patientId) async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/patients/$patientId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
          'Falha ao buscar paciente: ${response.statusCode} - ${response.body}');
    }
  }

  /// GET /patients/all/{tenantId}
  Future<List<Map<String, dynamic>>> getAllPatients(int tenantId) async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/patients/all/$tenantId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    } else {
      throw Exception(
          'Falha ao listar pacientes: ${response.statusCode} - ${response.body}');
    }
  }

  /// PUT /patients/{patientId}
  Future<Map<String, dynamic>> updatePatient({
    required int patientId,
    required String name,
    required int tenantId,
  }) async {
    final token = await _authService.getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/patients/$patientId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'name': name, 'tenantId': tenantId}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
          'Falha ao atualizar paciente: ${response.statusCode} - ${response.body}');
    }
  }

  /// DELETE /patients/{patientId}
  Future<void> deletePatient(int patientId) async {
    final token = await _authService.getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/patients/$patientId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception(
          'Falha ao deletar paciente: ${response.statusCode} - ${response.body}');
    }
  }

  /// PATCH /patients/set-priority
  Future<Map<String, dynamic>> setPatientPriority({
    required int patientId,
    required String priority,
  }) async {
    final token = await _authService.getToken();
    print('🔵 PATCH /patients/set-priority {patientId: $patientId, priority: $priority}');
    final response = await http.patch(
      Uri.parse('$baseUrl/patients/set-priority'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'patientId': patientId, 'priority': priority}),
    );

    print('🔵 Response status: ${response.statusCode}');
    print('🔵 Response body: ${response.body}');

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Falha ao definir prioridade: ${response.statusCode} - ${response.body}');
    }
  }

  // ========== FORMULÁRIO DE TRIAGEM ==========

  /// POST /triage-form?patientId={patientId}
  Future<String> submitTriageForm({
    required int patientId,
    required Map<String, dynamic> formData,
  }) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/triage-form?patientId=$patientId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(formData),
    );

    if (response.statusCode == 200) {
      return response.body; // Prioridade sugerida como string
    } else {
      throw Exception(
          'Falha ao enviar triagem: ${response.statusCode} - ${response.body}');
    }
  }

  /// GET /triage-form/questions
  Future<List<Map<String, dynamic>>> getTriageFormQuestions() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/triage-form/questions'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(decoded);
    } else {
      throw Exception('Falha ao buscar perguntas: ${response.statusCode} - ${response.body}');
    }
  }

  // ========== FILA DE TRIAGEM ==========

  /// GET /triage-queue/list
  Future<List<Map<String, dynamic>>> getTriageQueueList() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/triage-queue/list'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(decoded);
    } else {
      throw Exception(
          'Falha ao buscar lista da fila: ${response.statusCode} - ${response.body}');
    }
  }

  /// GET /triage-queue
  Future<Map<String, dynamic>?> getNextFromTriageQueue() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/triage-queue'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else {
      throw Exception(
          'Falha ao buscar próximo da fila: ${response.statusCode} - ${response.body}');
    }
  }

  /// POST /triage-queue
  Future<void> addToTriageQueue(int patientId) async {
    final token = await _authService.getToken();
    print('🔵 POST /triage-queue com patientId: $patientId');
    
    final response = await http.post(
      Uri.parse('$baseUrl/triage-queue'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'patientId': patientId}),
    );

    print('🔵 Response status: ${response.statusCode}');
    print('🔵 Response body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
          'Falha ao adicionar à fila: ${response.statusCode} - ${response.body}');
    }
  }

  // ========== TV PANEL ==========

  /// GET /tv-panel/dashboard/tv?tenantId={tenantId}
  Future<Map<String, dynamic>> getTvDashboard(int tenantId) async {
    final token = await _authService.getToken();
    final uri = Uri.parse('$baseUrl/tv-panel/dashboard/tv?tenantId=$tenantId');
    print('🔵 GET $uri');

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    final bodySnippet = response.body.substring(0, response.body.length > 200 ? 200 : response.body.length);
    print('🔵 Status: ${response.statusCode}');
    print('🔵 Body snippet (<=200): $bodySnippet');

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        } else {
          throw Exception('JSON raiz não é objeto. Tipo: ${decoded.runtimeType}');
        }
      } catch (e) {
        final errorSnippet = response.body.substring(0, response.body.length > 100 ? 100 : response.body.length);
        throw Exception('Resposta não é JSON válido. Snippet: $errorSnippet');
      }
    } else {
      throw Exception('Falha ao buscar dashboard TV: ${response.statusCode} - $bodySnippet');
    }
  }
}
