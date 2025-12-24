class ClinicalData {
  final int age;
  final int gender;
  final double temperature;
  
  // New Features
  final double hemoglobin;
  final double redBloodCells;
  final double whiteBloodCells;
  final double platelets;
  final double meanCorpuscularVolume;
  final double glucose;
  final double cholesterol;
  final double triglycerides;
  final double creatinine;
  final double urea;
  final double cReactiveProtein;
  final double bloodPressure;
  final double heartRate;
  final double bmi;
  final double sodium;
  final double potassium;
  final double calcium;

  ClinicalData({
    required this.age,
    required this.gender,
    required this.temperature,
    required this.hemoglobin,
    required this.redBloodCells,
    required this.whiteBloodCells,
    required this.platelets,
    required this.meanCorpuscularVolume,
    required this.glucose,
    required this.cholesterol,
    required this.triglycerides,
    required this.creatinine,
    required this.urea,
    required this.cReactiveProtein,
    required this.bloodPressure,
    required this.heartRate,
    required this.bmi,
    required this.sodium,
    required this.potassium,
    required this.calcium,
  });

  Map<String, dynamic> toJson() {
    return {
      'age': age,
      'gender': gender,
      'temperature': temperature,
      'hemoglobin': hemoglobin,
      'red_blood_cells': redBloodCells,
      'white_blood_cells': whiteBloodCells,
      'platelets': platelets,
      'mean_corpuscular_volume': meanCorpuscularVolume,
      'glucose': glucose,
      'cholesterol': cholesterol,
      'triglycerides': triglycerides,
      'creatinine': creatinine,
      'urea': urea,
      'c_reactive_protein': cReactiveProtein,
      'blood_pressure': bloodPressure,
      'heart_rate': heartRate,
      'bmi': bmi,
      'sodium': sodium,
      'potassium': potassium,
      'calcium': calcium,
    };
  }
}

class DiagnosisResult {
  final String diagnosis;
  final double confidence;
  final String note;
  final DateTime timestamp;

  DiagnosisResult({
    required this.diagnosis,
    required this.confidence,
    required this.note,
    required this.timestamp,
  });

  factory DiagnosisResult.fromJson(Map<String, dynamic> json) {
    return DiagnosisResult(
      diagnosis: json['diagnosis'] ?? 'Unknown',
      confidence: (json['confidence'] ?? 0).toDouble(),
      note: json['note'] ?? '',
      timestamp: DateTime.now(),
    );
  }

  String get advice {
    switch (diagnosis.toLowerCase()) {
      case 'anemia':
        return 'Please consult a doctor. Consider eating iron-rich foods like spinach and red meat.';
      case 'diabetes':
        return 'Please consult a doctor. Monitor your blood sugar levels and maintain a healthy diet.';
      case 'healthy':
        return 'Keep up the good work! Maintain a healthy lifestyle.';
      case 'thalassemia':
        return 'Please consult a specialist for further testing and management.';
      case 'thrombocytopenia':
        return 'Please consult a doctor immediately. Avoid activities that might cause injury.';
      default:
        return 'Please consult a medical professional for advice.';
    }
  }
}

class MedicalDocument {
  final String id;
  final String fileId;
  final String fileName;
  final String type;
  final String storageUrl;
  final DateTime uploadedAt;
  final String uploadedBy;

  MedicalDocument({
    required this.id,
    required this.fileId,
    required this.fileName,
    required this.type,
    required this.storageUrl,
    required this.uploadedAt,
    required this.uploadedBy,
  });

  factory MedicalDocument.fromJson(Map<String, dynamic> json) {
    return MedicalDocument(
      id: json['id'] ?? '',
      fileId: json['fileId'] ?? '',
      fileName: json['fileName'] ?? '',
      type: json['type'] ?? '',
      storageUrl: json['storageUrl'] ?? '',
      uploadedAt: DateTime.parse(json['uploadedAt'] ?? DateTime.now().toString()),
      uploadedBy: json['uploadedBy'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileId': fileId,
      'fileName': fileName,
      'type': type,
      'storageUrl': storageUrl,
      'uploadedAt': uploadedAt.toIso8601String(),
      'uploadedBy': uploadedBy,
    };
  }
}
