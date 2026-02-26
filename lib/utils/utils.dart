import 'dart:html' as html;
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:haider_store/dialogs.dart';
import 'package:haider_store/model/product.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class BulkPrintProduct {
  const BulkPrintProduct({required this.product, required this.copies});

  final Product product;
  final int copies;
}

Future<void> generateAndPrint(
  Product product,
  Uint8List? logoBytes,
  BuildContext context,
) async {
  final pdf = pw.Document();

  int? copyCount = await AppDialogs.askCopyCount(context);
  if (copyCount == null) return;

  final customPage = PdfPageFormat(
    3 * PdfPageFormat.inch,
    3 * PdfPageFormat.inch,
    marginAll: 0,
  );

  _appendProductPages(pdf: pdf, product: product, copyCount: copyCount, page: customPage);

  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
  );
}

Future<void> generateAndPrintBulk(List<BulkPrintProduct> products) async {
  if (products.isEmpty) {
    return;
  }

  final pdf = pw.Document();
  final customPage = PdfPageFormat(
    3 * PdfPageFormat.inch,
    3 * PdfPageFormat.inch,
    marginAll: 0,
  );

  for (final entry in products) {
    _appendProductPages(
      pdf: pdf,
      product: entry.product,
      copyCount: entry.copies,
      page: customPage,
    );
  }

  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
  );
}

Future<void> generatePdfWeb(List<Product> products) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        return [
          pw.Text(
            'APPLE WORD PRODUCTS RECORD',
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 20),
          ...products.map((product) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  children: [
                    pw.Text(
                      'CATEGORY NAME: ',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(product.storeName),
                  ],
                ),
                pw.Row(
                  children: [
                    pw.Text(
                      'PRODUCT NAME: ',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(product.productName),
                  ],
                ),
                pw.Row(
                  children: [
                    pw.Text(
                      'BARCODE: ',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(product.barcode),
                  ],
                ),
                pw.Row(
                  children: [
                    pw.Text(
                      'PRICE: ',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(product.price),
                  ],
                ),
                pw.Divider(),
              ],
            );
          }).toList(),
        ];
      },
    ),
  );

  Uint8List pdfBytes = await pdf.save();

  final blob = html.Blob([pdfBytes]);
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..download = 'products_report.pdf'
    ..click();
  html.Url.revokeObjectUrl(url);
}

void _appendProductPages({
  required pw.Document pdf,
  required Product product,
  required int copyCount,
  required PdfPageFormat page,
}) {
  for (int i = 0; i < copyCount; i++) {
    pdf.addPage(
      pw.Page(
        pageFormat: page,
        build: (pw.Context ctx) {
          final pageWidth = ctx.page.pageFormat.width;
          final pageHeight = ctx.page.pageFormat.height;

          return pw.Container(
            width: pageWidth,
            height: pageHeight,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.blue),
              color: PdfColors.white,
            ),
            child: pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text(
                    product.storeName.toUpperCase(),
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      fontStyle: pw.FontStyle.italic,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    product.productName,
                    style: pw.TextStyle(
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                      decoration: pw.TextDecoration.underline,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                  pw.SizedBox(height: 5),
                  pw.BarcodeWidget(
                    barcode: Barcode.code128(),
                    data: product.barcode,
                    width: pageWidth,
                    height: pageHeight / 2,
                    drawText: false,
                  ),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text(
                        product.barcode,
                        style: pw.TextStyle(
                          fontSize: 15,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Text(
                            'Rs:',
                            style: pw.TextStyle(
                              fontSize: 13,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            '${product.price}/-',
                            style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
