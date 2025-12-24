import 'dart:convert';

class QRCodeData {
  final String userId;
  final String fullName;
  final String bloodGroup;
  final String emergencyContact;
  final DateTime generatedAt;

  QRCodeData({
    required this.userId,
    required this.fullName,
    required this.bloodGroup,
    required this.emergencyContact,
    required this.generatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'fullName': fullName,
      'bloodGroup': bloodGroup,
      'emergencyContact': emergencyContact,
      'generatedAt': generatedAt.toIso8601String(),
    };
  }

  factory QRCodeData.fromJson(Map<String, dynamic> json) {
    return QRCodeData(
      userId: json['userId'] ?? '',
      fullName: json['fullName'] ?? '',
      bloodGroup: json['bloodGroup'] ?? '',
      emergencyContact: json['emergencyContact'] ?? '',
      generatedAt: json['generatedAt'] != null
          ? DateTime.parse(json['generatedAt'])
          : DateTime.now(),
    );
  }

  String toJsonString() {
    return jsonEncode(toJson());
  }

  @override
  String toString() {
    return 'MEDICAL_ID|$userId|$fullName|$bloodGroup|$emergencyContact';
  }
}

class QRCodeService {
  static QRCodeData generateQRCodeData({
    required String userId,
    required String fullName,
    required String bloodGroup,
    required String emergencyContact,
  }) {
    return QRCodeData(
      userId: userId,
      fullName: fullName,
      bloodGroup: bloodGroup,
      emergencyContact: emergencyContact,
      generatedAt: DateTime.now(),
    );
  }

  static String getQRCodeString(QRCodeData data) {
    return data.toString();
  }

  static String getQRCodeJsonString(QRCodeData data) {
    return data.toJsonString();
  }

  static Future<String> encodeQRData(QRCodeData data) async {
    try {
      return data.toJsonString();
    } catch (e) {
      throw Exception('Failed to encode QR data: $e');
    }
  }

  static Future<QRCodeData?> decodeQRData(String jsonString) async {
    try {
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      return QRCodeData.fromJson(decoded);
    } catch (e) {
      throw Exception('Failed to decode QR data: $e');
    }
  }

  static String formatQRDataForDisplay(QRCodeData data) {
    return '''Medical Identification Card
User ID: ${data.userId}
Name: ${data.fullName}
Blood Group: ${data.bloodGroup}
Emergency: ${data.emergencyContact}
Generated: ${data.generatedAt.toString().split('.')[0]}''';
  }
}
