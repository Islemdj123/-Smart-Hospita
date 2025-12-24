import 'package:flutter/material.dart';
import '../models/medical_record.dart';
import '../services/ml_api_service.dart';
import '../services/firestore_service.dart';
import '../widgets/index.dart';

class ClinicalDataScreen extends StatefulWidget {
  const ClinicalDataScreen({Key? key}) : super(key: key);

  @override
  State<ClinicalDataScreen> createState() => _ClinicalDataScreenState();
}

class _ClinicalDataScreenState extends State<ClinicalDataScreen> {
  final MLApiService _mlApiService = MLApiService();
  final FirestoreService _firestoreService = FirestoreService();

  final _formKey = GlobalKey<FormState>();
  
  // Demographics
  final _ageController = TextEditingController();
  int _selectedGender = 0;

  // Vitals
  final _temperatureController = TextEditingController();
  final _bloodPressureController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _bmiController = TextEditingController();

  // Blood Count (CBC)
  final _hemoglobinController = TextEditingController();
  final _plateletsController = TextEditingController();
  final _wbcController = TextEditingController();
  final _rbcController = TextEditingController();
  final _mcvController = TextEditingController();

  // Metabolic Panel
  final _glucoseController = TextEditingController();
  final _cholesterolController = TextEditingController();
  final _triglyceridesController = TextEditingController();
  final _ureaController = TextEditingController();
  final _creatinineController = TextEditingController();
  final _crpController = TextEditingController();

  // Electrolytes
  final _sodiumController = TextEditingController();
  final _potassiumController = TextEditingController();
  final _calciumController = TextEditingController();

  bool _isLoading = false;
  DiagnosisResult? _diagnosisResult;
  String? _errorMessage;

  @override
  void dispose() {
    _ageController.dispose();
    _temperatureController.dispose();
    _bloodPressureController.dispose();
    _heartRateController.dispose();
    _bmiController.dispose();
    _hemoglobinController.dispose();
    _plateletsController.dispose();
    _wbcController.dispose();
    _rbcController.dispose();
    _mcvController.dispose();
    _glucoseController.dispose();
    _cholesterolController.dispose();
    _triglyceridesController.dispose();
    _ureaController.dispose();
    _creatinineController.dispose();
    _crpController.dispose();
    _sodiumController.dispose();
    _potassiumController.dispose();
    _calciumController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _diagnosisResult = null;
    });

    try {
      final clinicalData = ClinicalData(
        age: int.parse(_ageController.text),
        gender: _selectedGender,
        temperature: double.parse(_temperatureController.text),
        
        // Vitals
        bloodPressure: double.parse(_bloodPressureController.text),
        heartRate: double.parse(_heartRateController.text),
        bmi: double.parse(_bmiController.text),
        
        // CBC
        hemoglobin: double.parse(_hemoglobinController.text),
        platelets: double.parse(_plateletsController.text),
        whiteBloodCells: double.parse(_wbcController.text),
        redBloodCells: double.parse(_rbcController.text),
        meanCorpuscularVolume: double.parse(_mcvController.text),
        
        // Metabolic
        glucose: double.parse(_glucoseController.text),
        cholesterol: double.parse(_cholesterolController.text),
        triglycerides: double.parse(_triglyceridesController.text),
        urea: double.parse(_ureaController.text),
        creatinine: double.parse(_creatinineController.text),
        cReactiveProtein: double.parse(_crpController.text),
        
        // Electrolytes
        sodium: double.parse(_sodiumController.text),
        potassium: double.parse(_potassiumController.text),
        calcium: double.parse(_calciumController.text),
      );

      final result = await _mlApiService.getPreliminaryDiagnosis(clinicalData);

      await _firestoreService.saveMedicalRecord(clinicalData, result);

      setState(() {
        _diagnosisResult = result;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diagnosis saved successfully')),
      );
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint, {
    TextInputType inputType = TextInputType.number,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        keyboardType: inputType,
        validator: (value) {
          if (value?.isEmpty ?? true) return 'Required';
          if (inputType == TextInputType.number) {
            if (double.tryParse(value!) == null) return 'Invalid number';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clinical Data Entry'),
        elevation: 0,
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: 'Analyzing clinical data...',
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FormSection(
                    title: 'Patient Demographics',
                    children: [
                      ResponsiveRow(
                        children: [
                          FormFieldWrapper(
                            label: 'Age',
                            hint: 'Years',
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.cake_outlined,
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'Required';
                              if (int.tryParse(value!) == null) return 'Invalid';
                              return null;
                            },
                          ),
                          DropdownButtonFormField<int>(
                            value: _selectedGender,
                            decoration: InputDecoration(
                              labelText: 'Gender',
                              prefixIcon: const Icon(Icons.wc_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(value: 0, child: Text('Male')),
                              DropdownMenuItem(value: 1, child: Text('Female')),
                            ],
                            onChanged: (value) {
                              if (value != null) setState(() => _selectedGender = value);
                            },
                          ),
                        ],
                        spacing: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FormSection(
                    title: 'Vital Signs',
                    children: [
                      ResponsiveRow(
                        children: [
                          FormFieldWrapper(
                            label: 'Temperature',
                            hint: '37.0',
                            controller: _temperatureController,
                            keyboardType: TextInputType.number,
                            suffix: '°C',
                            prefixIcon: Icons.thermostat_outlined,
                          ),
                          FormFieldWrapper(
                            label: 'Heart Rate',
                            hint: '70-100',
                            controller: _heartRateController,
                            keyboardType: TextInputType.number,
                            suffix: 'bpm',
                            prefixIcon: Icons.favorite_outlined,
                          ),
                        ],
                        spacing: 16,
                      ),
                      FormFieldWrapper(
                        label: 'Blood Pressure',
                        hint: '120/80',
                        controller: _bloodPressureController,
                        keyboardType: TextInputType.number,
                        suffix: 'mmHg',
                        prefixIcon: Icons.bloodtype_outlined,
                      ),
                      FormFieldWrapper(
                        label: 'BMI',
                        hint: '18.5-24.9',
                        controller: _bmiController,
                        keyboardType: TextInputType.number,
                        suffix: 'kg/m²',
                        prefixIcon: Icons.person_outline,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FormSection(
                    title: 'Blood Count (CBC)',
                    children: [
                      ResponsiveRow(
                        children: [
                          FormFieldWrapper(
                            label: 'Hemoglobin',
                            hint: '12-16',
                            controller: _hemoglobinController,
                            keyboardType: TextInputType.number,
                            suffix: 'g/dL',
                          ),
                          FormFieldWrapper(
                            label: 'RBC',
                            hint: '4.5-5.9',
                            controller: _rbcController,
                            keyboardType: TextInputType.number,
                            suffix: 'M/uL',
                          ),
                        ],
                        spacing: 16,
                      ),
                      ResponsiveRow(
                        children: [
                          FormFieldWrapper(
                            label: 'WBC',
                            hint: '4.5-11',
                            controller: _wbcController,
                            keyboardType: TextInputType.number,
                            suffix: 'K/uL',
                          ),
                          FormFieldWrapper(
                            label: 'Platelets',
                            hint: '150-400',
                            controller: _plateletsController,
                            keyboardType: TextInputType.number,
                            suffix: 'K/uL',
                          ),
                        ],
                        spacing: 16,
                      ),
                      FormFieldWrapper(
                        label: 'MCV',
                        hint: '80-100',
                        controller: _mcvController,
                        keyboardType: TextInputType.number,
                        suffix: 'fL',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FormSection(
                    title: 'Metabolic Panel',
                    children: [
                      ResponsiveRow(
                        children: [
                          FormFieldWrapper(
                            label: 'Glucose',
                            hint: '70-100',
                            controller: _glucoseController,
                            keyboardType: TextInputType.number,
                            suffix: 'mg/dL',
                          ),
                          FormFieldWrapper(
                            label: 'Cholesterol',
                            hint: '<200',
                            controller: _cholesterolController,
                            keyboardType: TextInputType.number,
                            suffix: 'mg/dL',
                          ),
                        ],
                        spacing: 16,
                      ),
                      ResponsiveRow(
                        children: [
                          FormFieldWrapper(
                            label: 'Triglycerides',
                            hint: '<150',
                            controller: _triglyceridesController,
                            keyboardType: TextInputType.number,
                            suffix: 'mg/dL',
                          ),
                          FormFieldWrapper(
                            label: 'Urea',
                            hint: '7-20',
                            controller: _ureaController,
                            keyboardType: TextInputType.number,
                            suffix: 'mg/dL',
                          ),
                        ],
                        spacing: 16,
                      ),
                      FormFieldWrapper(
                        label: 'Creatinine',
                        hint: '0.6-1.2',
                        controller: _creatinineController,
                        keyboardType: TextInputType.number,
                        suffix: 'mg/dL',
                      ),
                      FormFieldWrapper(
                        label: 'CRP',
                        hint: '<3',
                        controller: _crpController,
                        keyboardType: TextInputType.number,
                        suffix: 'mg/L',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FormSection(
                    title: 'Electrolytes',
                    children: [
                      ResponsiveRow(
                        children: [
                          FormFieldWrapper(
                            label: 'Sodium',
                            hint: '136-145',
                            controller: _sodiumController,
                            keyboardType: TextInputType.number,
                            suffix: 'mEq/L',
                          ),
                          FormFieldWrapper(
                            label: 'Potassium',
                            hint: '3.5-5',
                            controller: _potassiumController,
                            keyboardType: TextInputType.number,
                            suffix: 'mEq/L',
                          ),
                        ],
                        spacing: 16,
                      ),
                      FormFieldWrapper(
                        label: 'Calcium',
                        hint: '8.5-10.2',
                        controller: _calciumController,
                        keyboardType: TextInputType.number,
                        suffix: 'mg/dL',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (_errorMessage != null) ...[
                    AlertBox(
                      message: _errorMessage!,
                      type: AlertType.error,
                    ),
                    const SizedBox(height: 16),
                  ],
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _submitForm,
                    icon: _isLoading ? null : const Icon(Icons.psychology),
                    label: Text(_isLoading
                        ? 'Analyzing...'
                        : 'Get Preliminary Diagnosis'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_diagnosisResult != null)
                    DiagnosisResultCard(
                      diagnosis: _diagnosisResult!.diagnosis,
                      confidence: _diagnosisResult!.confidence,
                      advice: _diagnosisResult!.advice,
                      note: _diagnosisResult!.note,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
