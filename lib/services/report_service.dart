import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/bill_model.dart';
import '../models/mess_model.dart';
import '../models/attendance_record_model.dart';
import '../core/utils/date_utils.dart';

class ReportService {
  Future<void> generateAndShareReport({
    required MessModel mess,
    required String memberName,
    required String memberPlan,
    required String month,
    required List<AttendanceRecordModel> attendance,
    required BillModel? bill,
  }) async {
    final pdf = pw.Document();

    final days = AppDateUtils.getDaysInMonth(month);
    final attendanceMap = {for (var r in attendance) r.date: r};

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            // Header Section
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'GharKa Mess Statement',
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue900,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Mess: ${mess.name}',
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.grey700,
                      ),
                    ),
                    if (mess.upiId.isNotEmpty) ...[
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'UPI ID: ${mess.upiId}',
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                      ),
                    ],
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Month: $month',
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blueGrey800,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Generated: ${DateFormat('dd-MM-yyyy').format(DateTime.now())}',
                      style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                    ),
                  ],
                ),
              ],
            ),
            pw.Divider(thickness: 2, color: PdfColors.blue900),
            pw.SizedBox(height: 16),

            // Resident & Bill details row
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  flex: 1,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'RESIDENT DETAILS', 
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold, 
                          color: PdfColors.blue700, 
                          fontSize: 10,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        'Name: $memberName', 
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Plan: ${memberPlan.toUpperCase()}', 
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800),
                      ),
                    ],
                  ),
                ),
                pw.Expanded(
                  flex: 1,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'BILLING SUMMARY', 
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold, 
                          color: PdfColors.blue700, 
                          fontSize: 10,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      if (bill != null) ...[
                        pw.Text(
                          'Status: ${bill.status.replaceAll('_', ' ').toUpperCase()}', 
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold, 
                            color: bill.status == 'paid' 
                                ? PdfColors.green700 
                                : (bill.status == 'pending_verification' ? PdfColors.orange700 : PdfColors.red700),
                            fontSize: 11,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Plan Cost: INR ${bill.planCost.toStringAsFixed(2)}', 
                          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
                        ),
                        pw.Text(
                          'Leaves Savings: - INR ${bill.leaveSavings.toStringAsFixed(2)}', 
                          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
                        ),
                        pw.Text(
                          'Maintenance: + INR ${bill.maintenanceCharge.toStringAsFixed(2)}', 
                          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Total Amount: INR ${bill.totalAmount.toStringAsFixed(2)}', 
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11, color: PdfColors.blueGrey900),
                        ),
                      ] else ...[
                        pw.Text(
                          'Bill status: NOT GENERATED YET', 
                          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 24),

            // Attendance Section Title
            pw.Text(
              'Attendance Logs',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
            pw.SizedBox(height: 8),

            // Attendance Table
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Morning Status', 'Evening Status', 'Marked By'],
              data: List<List<String>>.generate(
                days.length,
                (index) {
                  final day = days[index];
                  final dateStr = AppDateUtils.formatDateForDb(day);
                  final record = attendanceMap[dateStr];

                  final displayDate = DateFormat('dd MMM yyyy (E)').format(day);

                  if (record != null) {
                    return [
                      displayDate,
                      record.morningStatus.toUpperCase(),
                      record.eveningStatus.toUpperCase(),
                      record.markedBy.isEmpty ? 'System/Auto' : record.markedBy,
                    ];
                  } else {
                    return [
                      displayDate,
                      'PENDING',
                      'PENDING',
                      '--',
                    ];
                  }
                },
              ),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
              rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200))),
              cellAlignment: pw.Alignment.centerLeft,
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            ),
            
            pw.SizedBox(height: 30),
            pw.Divider(thickness: 1, color: PdfColors.grey200),
            pw.Align(
              alignment: pw.Alignment.center,
              child: pw.Text(
                'This is an automatically generated receipt. For queries, contact your mess manager.',
                style: pw.TextStyle(fontSize: 8, color: PdfColors.grey500, fontStyle: pw.FontStyle.italic),
              ),
            ),
          ];
        },
      ),
    );

    final Uint8List pdfBytes = await pdf.save();
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'GharKa_Statement_${memberName.replaceAll(' ', '_')}_$month.pdf',
    );
  }
}
