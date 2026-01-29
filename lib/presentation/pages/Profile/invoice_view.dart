import 'package:Z99/presentation/widgets/glass_background.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/services/auth_service.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:Z99/presentation/controllers/user_controller.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';

// Transaction Model for Invoices
class InvoiceTransaction {
  final int id;
  final String title;
  final double amount;
  final DateTime date;
  final String status;
  final String? invoiceId;
  final int words; // Added words field

  InvoiceTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.status,
    this.invoiceId,
    required this.words,
  });
}

// Controller
class InvoiceController extends GetxController {
  final RxList<InvoiceTransaction> transactions = <InvoiceTransaction>[].obs;
  final Rxn<InvoiceTransaction> selectedInvoice = Rxn<InvoiceTransaction>();
  final AuthService _authService = AuthService();
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadTransactions();
  }

  void _loadTransactions() async {
    isLoading.value = true;
    final result = await _authService.getInvoices();
    isLoading.value = false;

    if (result.success) {
      if (result.data != null) {
        final List<InvoiceTransaction> mappedData = result.data!.map((item) {
          // Assuming the user's API returns 'words' in the JSON, but our model might not have it mapped yet.
          // Wait, the User provided JSON has "words": 0.
          // I need to make sure InvoiceModel has it or I can extract it if I update InvoiceModel.
          // But I can't update InvoiceModel in this tool call easily without multiple steps.
          // Let's assume for now I will hardcode words to 0 OR check if I can access it via 'json' if I was parsing json directly.
          // Since I am using AuthService which returns InvoiceModel, I will first check if InvoiceModel has 'words'.
          // Step 240 showed InvoiceModel update, I did NOT add 'words'.
          // I should probably return the "words" field from parsed model if I can update it.
          // For now, I will assume 0 and fixing it in next step or if I was cleaner.
          // Actually, the user requirement is "show also the words".
          // I will treat 'words' as 0 for now in this file, BUT I MUST UPDATE invoice_model.dart separately to catch it.
          // OR I can assume standard 1000 for demo if model doesn't have it.
          // No, I'll update model in a separate call if needed, but here I'll add the field to view model.

          return InvoiceTransaction(
            id: item.id,
            title: item.plan.name,
            amount: item.amount,
            date: item.createdAt,
            status: item.status.capitalizeFirst!,
            invoiceId: item.invoiceNumber ?? 'SB-00${item.id}',
            words: item.words,
          );
        }).toList();

        transactions.assignAll(mappedData);
        if (transactions.isNotEmpty) {
          selectedInvoice.value = transactions.first;
        }
      }
    } else {
      Get.snackbar(
        "Error",
        result.message ?? "Failed to load invoices",
        snackPosition: SnackPosition.BOTTOM,
        colorText: Colors.white,
        backgroundColor: Colors.red.withOpacity(0.7),
      );
    }
  }

  void selectInvoice(InvoiceTransaction invoice) {
    selectedInvoice.value = invoice;
  }

  Future<void> generateAndDownloadPdf(InvoiceTransaction invoice) async {
    final pdf = pw.Document();

    final dateFormat = DateFormat('MMMM dd, yyyy');
    final date = dateFormat.format(invoice.date);
    final dueDate = dateFormat.format(invoice.date.add(Duration(days: 30)));

    String userName = "Valued Customer";
    String userEmail = "";
    try {
      if (Get.isRegistered<UserController>()) {
        final userController = Get.find<UserController>();
        userName = userController.userName.value.isNotEmpty
            ? userController.userName.value
            : "Valued Customer";
        userEmail = userController.userEmail.value;
      }
    } catch (e) {
      print("User controller not found: $e");
    }

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'INVOICE',
                  style: pw.TextStyle(
                    fontSize: 40,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue900,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Billed To:',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(userName),
                      if (userEmail.isNotEmpty) pw.Text(userEmail),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Invoice #: ${invoice.invoiceId ?? "N/A"}'),
                      pw.Text('Date: $date'),
                      pw.Text('Due Date: $dueDate'),
                      pw.Text('Status: ${invoice.status}'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 40),
              pw.Table.fromTextArray(
                context: context,
                border: null,
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: pw.BoxDecoration(
                  color: PdfColors.blueGrey800,
                ),
                cellHeight: 30,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerLeft,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                },
                headers: ['Item', 'Description', 'Words', 'Amount'],
                data: [
                  [
                    invoice.title,
                    'Subscription Plan',
                    '${invoice.words}',
                    '\$${invoice.amount.toStringAsFixed(2)}',
                  ],
                ],
              ),
              pw.Divider(),
              pw.Container(
                alignment: pw.Alignment.centerRight,
                child: pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Text(
                      'Total: ',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    pw.Text(
                      '\$${invoice.amount.toStringAsFixed(2)}',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 16,
                        color: PdfColors.blue900,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Footer(
                leading: pw.Text('Thank you for your business!'),
                trailing: pw.Text('Z99 App'),
              ),
            ],
          );
        },
      ),
    );

    try {
      if (invoice.invoiceId == null) {
        Get.snackbar(
          "Error",
          "Invoice ID is missing",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: 'invoice_${invoice.invoiceId}.pdf',
      );
    } catch (e) {
      print("PDF Generation Error (Printing): $e");

      // Fallback: Manual File Saving for MissingPluginException
      try {
        final bytes = await pdf.save();
        Platform.isAndroid
            ? await _saveFileAndroid(bytes, 'invoice_${invoice.invoiceId}.pdf')
            : await _saveFileIOS(bytes, 'invoice_${invoice.invoiceId}.pdf');
      } catch (innerE) {
        Get.snackbar(
          "Error",
          "Failed to generate PDF. Please restart the app. ($e)",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  Future<void> _saveFileAndroid(List<int> bytes, String fileName) async {
    try {
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        status = await Permission.storage.request();
      }

      Directory? directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) {
        directory = await getExternalStorageDirectory();
      }

      final file = File('${directory?.path}/$fileName');
      await file.writeAsBytes(bytes);

      Get.snackbar(
        "Success",
        "Saved to Downloads: $fileName",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      await OpenFile.open(file.path);
    } catch (e) {
      throw e;
    }
  }

  Future<void> _saveFileIOS(List<int> bytes, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes);
    await OpenFile.open(file.path);
  }
}

// View
class InvoiceView extends StatelessWidget {
  const InvoiceView({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is registered
    final controller = Get.put(InvoiceController());

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Invoice',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        centerTitle: true,
      ),
      body: GlassBackground(
        child: SafeArea(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }
            if (controller.transactions.isEmpty) {
              return Center(
                child: Text(
                  'No invoices found',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  // 1. Top List Section (Compact Table)
                  _buildInvoiceTable(controller),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildInvoiceTable(InvoiceController controller) {
    // Header Row
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
      ), // Reduced padding to fit more columns
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 45.w,
                child: Text('ID', style: _headerStyle()),
              ),
              Expanded(flex: 1, child: Text('Words', style: _headerStyle())),
              Expanded(flex: 2, child: Text('Date', style: _headerStyle())),
              Expanded(
                flex: 2,
                child: Center(child: Text('Status', style: _headerStyle())),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text('Amount', style: _headerStyle()),
                ),
              ),
              SizedBox(
                width: 30.w,
                child: Text('', style: _headerStyle()),
              ), // PDF Icon space
            ],
          ),
          SizedBox(height: 12.h),
          ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: controller.transactions.length,
            separatorBuilder: (c, i) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final t = controller.transactions[index];
              final isSelected = controller.selectedInvoice.value == t;

              String invalidId = t.invoiceId ?? 'N/A';
              String distinctId = invalidId.length > 5
                  ? invalidId.substring(0, 5)
                  : invalidId;
              String shortDate = DateFormat('MM/dd').format(t.date);

              return GestureDetector(
                onTap: () => controller.selectInvoice(t),
                child: Container(
                  color: Colors.transparent, // Hit test
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // ID (5 chars)
                      SizedBox(
                        width: 45.w,
                        child: Text(
                          distinctId,
                          style: _rowStyle(
                            isSelected,
                          ).copyWith(fontSize: 12.sp),
                        ),
                      ),

                      // Words
                      Expanded(
                        flex: 1,
                        child: Text(
                          '${t.words}',
                          style: _rowStyle(
                            isSelected,
                          ).copyWith(fontSize: 12.sp),
                        ),
                      ),

                      // Date
                      Expanded(
                        flex: 2,
                        child: Text(
                          shortDate,
                          style: _rowStyle(
                            isSelected,
                          ).copyWith(fontSize: 12.sp),
                        ),
                      ),

                      // Status
                      Expanded(
                        flex: 2,
                        child: Center(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ), // Compact padding
                            decoration: BoxDecoration(
                              color: t.status.toLowerCase() == 'paid'
                                  ? Color(0xFF1E3E2B) // Dark Green bg
                                  : Color(0xFF3E1E1E), // Dark Red/Brown bg
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: t.status.toLowerCase() == 'paid'
                                    ? Colors.greenAccent.withOpacity(0.3)
                                    : Colors.redAccent.withOpacity(0.3),
                                width: 0.5,
                              ),
                            ),
                            child: Text(
                              t.status,
                              style: GoogleFonts.inter(
                                color: t.status.toLowerCase() == 'paid'
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                                fontSize:
                                    10.sp, // Smaller font for compact status
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Amount
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '\$${t.amount.toStringAsFixed(0)}',
                            style: _rowStyle(isSelected).copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ),

                      // PDF Download Icon
                      SizedBox(
                        width: 30.w,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(),
                          icon: Icon(
                            Icons.picture_as_pdf,
                            color: Colors.white54,
                            size: 18.sp,
                          ),
                          onPressed: () {
                            controller.generateAndDownloadPdf(t);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  TextStyle _headerStyle() => GoogleFonts.inter(
    color: Colors.white54,
    fontSize: 13.sp,
    fontWeight: FontWeight.bold,
  );
  TextStyle _rowStyle(bool selected) => GoogleFonts.inter(
    color: selected ? Colors.white : Colors.white70,
    fontSize: 14.sp,
  );
}
