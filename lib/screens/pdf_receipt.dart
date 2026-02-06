import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> generatePdfReceipt(Map<String, dynamic> data) async {
  final pdf = pw.Document();
  final date = (data['payment_date'] as Timestamp).toDate();

  pdf.addPage(
    pw.Page(
      build: (pw.Context context) {
        return pw.Padding(
          padding: const pw.EdgeInsets.all(16),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Haritha Veedhi - Payment Receipt",
                  style: pw.TextStyle(fontSize: 22)),
              pw.SizedBox(height: 20),
              pw.Text("Amount Paid: ₹ ${data['amount']}"),
              pw.Text(
                  "Payment Date: ${DateFormat('dd MMM yyyy, hh:mm a').format(date)}"),
              pw.Text("Status: ${data['status']}"),
              pw.SizedBox(height: 30),
              pw.Text("Thank you for keeping your ward clean!"),
            ],
          ),
        );
      },
    ),
  );

  // Share or download PDF
  await Printing.sharePdf(
    bytes: await pdf.save(),
    filename: "receipt.pdf",
  );
}
