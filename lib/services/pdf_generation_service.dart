import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/medical_profile_model.dart';

class PDFGenerationService {
  static Future<Uint8List> generateMedicalProfilePDF({
    required MedicalProfile profile,
    required String userId,
    Uint8List? qrImageBytes,
    Uint8List? profilePhotoBytes,
  }) async {
    final pdf = pw.Document();
    final dateFormatter = DateFormat('dd/MM/yyyy');
    final timeStamp = DateTime.now();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Row(
                      children: [
                        if (profilePhotoBytes != null)
                          pw.Container(
                            width: 60,
                            height: 60,
                            margin: const pw.EdgeInsets.only(right: 15),
                            child: pw.ClipOval(
                              child: pw.Image(
                                pw.MemoryImage(profilePhotoBytes),
                                fit: pw.BoxFit.cover,
                              ),
                            ),
                          ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'MEDICAL IDENTIFICATION CARD',
                              style: pw.TextStyle(
                                fontSize: 18,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              'Patient Medical Profile',
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 15),
              pw.Text(
                'PATIENT INFORMATION',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              _buildInfoRow('Full Name:', profile.fullName),
              _buildInfoRow('Date of Birth:', dateFormatter.format(profile.birthDate)),
              _buildInfoRow('Age:', '${profile.ageInYears} years'),
              _buildInfoRow('Gender:', profile.gender),
              _buildInfoRow('Patient ID:', userId),
              pw.SizedBox(height: 15),
              pw.Divider(),
              pw.SizedBox(height: 15),
              pw.Text(
                'VITAL INFORMATION',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              _buildInfoRow('Blood Group:', profile.bloodGroup),
              _buildInfoRow('Height:', '${profile.height.toStringAsFixed(1)} cm'),
              _buildInfoRow('Weight:', '${profile.weight.toStringAsFixed(1)} kg'),
              _buildInfoRow('BMI:', '${profile.bmi.toStringAsFixed(1)} (${profile.bmiCategory})'),
              pw.SizedBox(height: 15),
              pw.Divider(),
              pw.SizedBox(height: 15),
              pw.Text(
                'MEDICAL HISTORY',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              if (profile.diseases.isNotEmpty)
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Known Diseases:',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      profile.diseases.join(', '),
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.SizedBox(height: 8),
                  ],
                )
              else
                pw.Text(
                  'Known Diseases: None reported',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              if (profile.allergies.isNotEmpty)
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Allergies:',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      profile.allergies.join(', '),
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.SizedBox(height: 8),
                  ],
                )
              else
                pw.Text(
                  'Allergies: None reported',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              pw.SizedBox(height: 15),
              pw.Divider(),
              pw.SizedBox(height: 15),
              pw.Text(
                'EMERGENCY CONTACT',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              _buildInfoRow('Contact Number:', profile.emergencyContact),
              pw.Spacer(),
              if (qrImageBytes != null)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 80,
                          height: 80,
                          child: pw.Image(
                            pw.MemoryImage(qrImageBytes),
                            fit: pw.BoxFit.contain,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Scan for Full Profile',
                          style: const pw.TextStyle(fontSize: 7),
                        ),
                      ],
                    ),
                  ],
                ),
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Generated on: ${dateFormatter.format(timeStamp)}',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    'Page 1 of 1',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
  }

  static Future<Uint8List> generateSimpleMedicalCardPDF({
    required MedicalProfile profile,
    required String userId,
  }) async {
    final pdf = pw.Document();
    final dateFormatter = DateFormat('dd/MM/yyyy');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'MEDICAL ID CARD',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Divider(),
              pw.SizedBox(height: 10),
              _buildSimpleInfoRow('NAME:', profile.fullName),
              _buildSimpleInfoRow('DOB:', dateFormatter.format(profile.birthDate)),
              _buildSimpleInfoRow('ID:', userId),
              _buildSimpleInfoRow('BLOOD:', profile.bloodGroup),
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Text(
                'EMERGENCY: ${profile.emergencyContact}',
                style: const pw.TextStyle(fontSize: 9),
              ),
              if (profile.allergies.isNotEmpty) ...[
                pw.SizedBox(height: 6),
                pw.Text(
                  'ALLERGIES: ${profile.allergies.join(", ")}',
                  style: const pw.TextStyle(fontSize: 8),
                ),
              ],
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildSimpleInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Flexible(
            child: pw.Text(
              value,
              style: const pw.TextStyle(fontSize: 9),
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
