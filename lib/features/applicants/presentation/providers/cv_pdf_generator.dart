import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../../domain/models/applicant_model.dart';
import '../../../settings/domain/models/settings_model.dart';

class CvPdfGenerator {
  static Future<Uint8List> generate(Applicant applicant, AgencySettings settings) async {
    final pdf = pw.Document();
    
    // Load Cairo Font from assets to support English and Arabic glyphs
    final fontData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
    final cairoRegular = pw.Font.ttf(fontData);

    final boldFontData = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');
    final cairoBold = pw.Font.ttf(boldFontData);

    final pdfTheme = pw.ThemeData.withFont(
      base: cairoRegular,
      bold: cairoBold,
    );

    // Resolve images
    pw.ImageProvider? fullBodyImage;
    if (applicant.fullBodyPhotoPath.isNotEmpty && File(applicant.fullBodyPhotoPath).existsSync()) {
      fullBodyImage = pw.MemoryImage(File(applicant.fullBodyPhotoPath).readAsBytesSync());
    }

    pw.ImageProvider? passportImage;
    if (applicant.passportPhotoPath.isNotEmpty && File(applicant.passportPhotoPath).existsSync()) {
      passportImage = pw.MemoryImage(File(applicant.passportPhotoPath).readAsBytesSync());
    }

    pw.ImageProvider? agencyLogo;
    if (settings.agencyLogoPath.isNotEmpty && File(settings.agencyLogoPath).existsSync()) {
      agencyLogo = pw.MemoryImage(File(settings.agencyLogoPath).readAsBytesSync());
    }

    // Page 1: CV Information
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pdfTheme,
        margin: const pw.EdgeInsets.all(15),
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black, width: 2),
            ),
            padding: const pw.EdgeInsets.all(10),
            child: pw.Column(
              children: [
                // Header (Logo & Agency Info Row)
                pw.Container(
                  height: 60,
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      if (agencyLogo != null)
                        pw.Image(agencyLogo, height: 50, fit: pw.BoxFit.contain)
                      else
                        pw.Text(
                          settings.agencyName.toUpperCase(),
                          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#2b68a6')),
                        ),
                      pw.Column(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            settings.agencyName,
                            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#2b68a6')),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            settings.phone,
                            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.Divider(thickness: 2, color: PdfColors.black),
                pw.SizedBox(height: 10),

                // Main Two-Column Layout
                pw.Expanded(
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // LEFT COLUMN: Photo, Name, Address, Passport Details
                      pw.Container(
                        width: 220,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            // Full Body Photo
                            pw.Container(
                              constraints: const pw.BoxConstraints(maxHeight: 285),
                              width: 220,
                              decoration: pw.BoxDecoration(
                                border: pw.Border.all(color: PdfColors.grey, width: 0.5),
                              ),
                              child: fullBodyImage != null
                                  ? pw.Image(fullBodyImage, fit: pw.BoxFit.contain)
                                  : pw.Center(
                                      child: pw.Text(
                                        'Full Body Photo',
                                        style: const pw.TextStyle(color: PdfColors.grey, fontSize: 12),
                                      ),
                                    ),
                            ),
                            pw.SizedBox(height: 8),

                            // Full Name Bar & Value
                            _buildTrapezoidHeader('FULL NAME', 220, 24),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              applicant.fullName.toUpperCase(),
                              style: pw.TextStyle(
                                color: PdfColor.fromHex('#e53935'), // Red
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            pw.SizedBox(height: 8),

                            // Address Bar & Value
                            _buildTrapezoidHeader('ADDRESS', 220, 24),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              applicant.address.toUpperCase(),
                              style: pw.TextStyle(
                                color: PdfColor.fromHex('#e53935'), // Red
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            pw.SizedBox(height: 8),

                            // Passport Header
                            _buildTrapezoidHeader('PASSPORT', 220, 24),
                            pw.SizedBox(height: 4),

                            // Passport Table
                            pw.Table(
                              border: pw.TableBorder.all(color: PdfColors.grey, width: 0.5),
                              columnWidths: {
                                0: const pw.FlexColumnWidth(2),
                                1: const pw.FlexColumnWidth(3),
                              },
                              children: [
                                _buildPassportRow('PASSPORT#', applicant.passportNumber.toUpperCase()),
                                _buildPassportRow('ISSUE', DateFormat('dd MMM yy').format(applicant.passportIssueDate).toUpperCase()),
                                _buildPassportRow('EXPIRY', DateFormat('dd MMM yy').format(applicant.passportExpiryDate).toUpperCase()),
                                _buildPassportRow('PLACE', applicant.passportPlaceOfIssue.toUpperCase()),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Spacer
                      pw.SizedBox(width: 15),

                      // RIGHT COLUMN: Personal Info, Contract, Salary, Language, Education, Skills
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            // Personal Information Header & Table
                            _buildTrapezoidHeader('PERSONAL INFORMATION', 310, 24),
                            pw.SizedBox(height: 4),
                            pw.Table(
                              border: pw.TableBorder.all(color: PdfColors.grey, width: 0.5),
                              columnWidths: {
                                0: const pw.FlexColumnWidth(3.5),
                                1: const pw.FlexColumnWidth(3.5),
                                2: const pw.FlexColumnWidth(3.0),
                              },
                              children: [
                                _buildInfoRow('Nationality', applicant.nationality.toUpperCase(), 'الجنسية'),
                                _buildInfoRow('Religion', applicant.religion.toUpperCase(), 'الديانة'),
                                _buildInfoRow('Gender', applicant.gender, 'الجنس'),
                                _buildInfoRow('Age', '${applicant.age}', 'العمر'),
                                _buildInfoRow('Date of Birth', DateFormat('dd MMM yy').format(applicant.dateOfBirth).toUpperCase(), 'تاريخ الولادة'),
                                _buildInfoRow('Marital status', applicant.maritalStatus.toUpperCase(), 'الحالة الاجتماعية'),
                                _buildInfoRow('No.of Children', '${applicant.numberOfChildren}', 'عدد الاطفال'),
                                _buildInfoRow('Height', '${applicant.height.round()} CM', 'الطول'),
                                _buildInfoRow('Weight', '${applicant.weight.round()} KG', 'الوزن'),
                              ],
                            ),
                            pw.SizedBox(height: 8),

                            // Contract Period
                            _buildTrapezoidHeader('CONTRACT PERIOD', 310, 22),
                            pw.SizedBox(height: 2),
                            pw.Align(
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                applicant.contractPeriod.toUpperCase(),
                                style: pw.TextStyle(
                                  color: PdfColor.fromHex('#2b68a6'),
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            pw.SizedBox(height: 6),

                            // Salary and Position Row
                            pw.Row(
                              children: [
                                pw.Expanded(
                                  child: pw.Column(
                                    children: [
                                      _buildTrapezoidHeader('MONTHLY SALARY', 145, 22),
                                      pw.SizedBox(height: 4),
                                      pw.Container(
                                        decoration: pw.BoxDecoration(
                                          border: pw.Border.all(color: PdfColors.black, width: 1),
                                        ),
                                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                        width: double.infinity,
                                        alignment: pw.Alignment.centerRight,
                                        child: pw.Text(
                                          applicant.monthlySalary,
                                          textDirection: pw.TextDirection.ltr,
                                          style: pw.TextStyle(
                                            fontWeight: pw.FontWeight.bold, 
                                            fontSize: 11,
                                            color: PdfColor.fromHex('#d32f2f'),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                pw.SizedBox(width: 10),
                                pw.Expanded(
                                  child: pw.Column(
                                    children: [
                                      _buildTrapezoidHeader('POSITION', 145, 22),
                                      pw.SizedBox(height: 4),
                                      pw.Text(
                                        applicant.position.toUpperCase(),
                                        style: pw.TextStyle(
                                          fontWeight: pw.FontWeight.bold, 
                                          fontSize: 11,
                                          color: PdfColor.fromHex('#d32f2f'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            pw.SizedBox(height: 4),

                            // Status Bar (خارج الدولة)
                            pw.Container(
                              width: double.infinity,
                              padding: const pw.EdgeInsets.symmetric(vertical: 4),
                              decoration: pw.BoxDecoration(
                                color: PdfColor.fromHex('#e3f2fd'),
                                border: pw.Border.all(color: PdfColor.fromHex('#2b68a6'), width: 1),
                                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                              ),
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                applicant.prevCountry.isNotEmpty ? 'خارج الدولة' : 'داخل الدولة',
                                textDirection: pw.TextDirection.rtl,
                                style: pw.TextStyle(
                                  color: PdfColor.fromHex('#2b68a6'),
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            pw.SizedBox(height: 6),

                            // Language & Education
                            _buildTrapezoidHeader('LANGUAGE & EDUCATION', 310, 22),
                            pw.SizedBox(height: 4),
                            pw.Table(
                              border: pw.TableBorder.all(color: PdfColors.grey, width: 0.5),
                              columnWidths: {
                                0: const pw.FlexColumnWidth(3.5),
                                1: const pw.FlexColumnWidth(3.5),
                                2: const pw.FlexColumnWidth(3.0),
                              },
                              children: [
                                _buildInfoRow('English', applicant.englishLevel.toUpperCase(), 'الانجليزية', textColor: PdfColors.black),
                                _buildInfoRow('Arabic', applicant.arabicLevel.toUpperCase(), 'العربية', textColor: PdfColor.fromHex('#d32f2f')),
                                _buildInfoRow('Education', applicant.educationLevel.toUpperCase(), 'المستوى التعليمي', textColor: PdfColors.black),
                              ],
                            ),
                            pw.SizedBox(height: 6),

                            // Combined Previous Employment & Skills Table
                            pw.Table(
                              border: pw.TableBorder.all(color: PdfColors.grey, width: 0.5),
                              columnWidths: {
                                0: const pw.FlexColumnWidth(3.5),
                                1: const pw.FlexColumnWidth(3.5),
                                2: const pw.FlexColumnWidth(3.0),
                              },
                              children: [
                                pw.TableRow(
                                  decoration: pw.BoxDecoration(color: PdfColor.fromHex('#2b68a6')),
                                  children: [
                                    pw.Padding(
                                      padding: const pw.EdgeInsets.all(3),
                                      child: pw.Text('Previous Employment', style: pw.TextStyle(color: PdfColors.white, fontSize: 8, fontWeight: pw.FontWeight.bold)),
                                    ),
                                    pw.Padding(
                                      padding: const pw.EdgeInsets.all(3),
                                      child: pw.Text('abroad', textAlign: pw.TextAlign.center, style: pw.TextStyle(color: PdfColors.white, fontSize: 8, fontWeight: pw.FontWeight.bold)),
                                    ),
                                    pw.Padding(
                                      padding: const pw.EdgeInsets.all(3),
                                      child: pw.Text('خبرة خارج البلد', textAlign: pw.TextAlign.right, textDirection: pw.TextDirection.rtl, style: pw.TextStyle(color: PdfColors.white, fontSize: 8, fontWeight: pw.FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                _buildInfoRow('Period', applicant.prevPeriod, 'المدة', textColor: PdfColor.fromHex('#d32f2f')),
                                _buildInfoRow('Country', applicant.prevCountry.toUpperCase(), 'البلد', textColor: PdfColor.fromHex('#d32f2f')),
                                _buildInfoRow('Washing', applicant.washing ? 'Yes' : 'No', 'غسيل'),
                                _buildInfoRow('Cleaning', applicant.cleaning ? 'Yes' : 'No', 'تنظيف'),
                                _buildInfoRow('Cooking', applicant.cooking ? 'Yes' : 'No', 'الطبخ'),
                                _buildInfoRow('Baby sitting', applicant.babySitting ? 'Yes' : 'No', 'عناية الرضع'),
                                _buildInfoRow('Children Care', applicant.childrenCare ? 'Yes' : 'No', 'عناية الطفل'),
                                _buildInfoRow('Ironing', applicant.ironing ? 'Yes' : 'No', 'الكوي'),
                                _buildInfoRow('Sewing', applicant.sewing ? 'Yes' : 'No', 'الخياطة'),
                                _buildInfoRow('Remark', applicant.prevRemarks, 'ملاحظة'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    // Page 2: Passport Image (if provided)
    if (passportImage != null) {
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          theme: pdfTheme,
          margin: const pw.EdgeInsets.all(30),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'PASSPORT',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Expanded(
                  child: pw.Container(
                    width: double.infinity,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey, width: 1),
                    ),
                    child: pw.Image(passportImage!, fit: pw.BoxFit.contain),
                  ),
                ),
              ],
            );
          },
        ),
      );
    }

    return await pdf.save();
  }

  // Draw a custom blue slanted header bar
  static pw.Widget _buildTrapezoidHeader(String title, double width, double height) {
    return pw.Stack(
      alignment: pw.Alignment.center,
      children: [
        pw.CustomPaint(
          size: PdfPoint(width, height),
          painter: (PdfGraphics canvas, PdfPoint size) {
            canvas
              ..moveTo(0, 0)
              ..lineTo(size.x, 0)
              ..lineTo(size.x - 12, size.y)
              ..lineTo(0, size.y)
              ..closePath()
              ..setFillColor(PdfColor.fromHex('#2b68a6'))
              ..fillPath();
          },
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.only(right: 12),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 9.5,
            ),
          ),
        ),
      ],
    );
  }

  static pw.TableRow _buildPassportRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Container(
          color: PdfColor.fromHex('#eeeeee'),
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 8.5, 
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#d32f2f'), // Red values
            ),
          ),
        ),
      ],
    );
  }

  static pw.TableRow _buildInfoRow(String labelEn, String value, String labelAr, {PdfColor? textColor}) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: pw.Text(
            labelEn, 
            style: pw.TextStyle(fontSize: 8.0, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: pw.Text(
            value,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 8.0, 
              fontWeight: pw.FontWeight.bold,
              color: textColor ?? (value.toLowerCase() == 'yes' 
                  ? PdfColors.black 
                  : (value.toLowerCase() == 'no' 
                      ? PdfColors.black 
                      : PdfColor.fromHex('#d32f2f'))),
            ),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: pw.Text(
            labelAr,
            textAlign: pw.TextAlign.right,
            textDirection: pw.TextDirection.rtl,
            style: pw.TextStyle(fontSize: 8.0, fontWeight: pw.FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
