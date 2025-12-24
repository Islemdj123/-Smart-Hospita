import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/medical_record.dart';

class MLApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000';
    }
    try {
      return 'http://10.0.2.2:5000';
    } catch (_) {
      return 'http://localhost:5000';
    }
  }

  Future<DiagnosisResult> getPreliminaryDiagnosis(ClinicalData data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data.toJson()),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return DiagnosisResult.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to get diagnosis: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error connecting to ML backend: $e');
    }
  }

  Future<bool> checkBackendHealth() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
      ).timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> getBackendInfo() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/info'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get backend info');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
