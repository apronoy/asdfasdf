import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/services/auth_service.dart';

// Transaction Model
class Transaction {
  final String title;
  final double amount;
  final DateTime date;
  final String paymentMethod;

  Transaction({
    required this.title,
    required this.amount,
    required this.date,
    required this.paymentMethod,
  });
}

// Controller
class TransactionHistoryController extends GetxController {
  final RxList<Transaction> transactions = <Transaction>[].obs;
  final AuthService _authService = AuthService();
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadTransactions();
  }

  void _loadTransactions() async {
    isLoading.value = true;
    final result = await _authService.getTransactionHistory();
    isLoading.value = false;

    if (result.success) {
      if (result.data != null) {
        final List<Transaction> mappedData = result.data!.results.map((item) {
          return Transaction(
            title: item.description,
            amount: item.amount,
            date: item.createdAt,
            // Fallback since API doesn't provide payment method yet
            paymentMethod: item.transactionType.capitalizeFirst ?? 'System',
          );
        }).toList();

        transactions.assignAll(mappedData);
      }
    } else {
      Get.snackbar(
        "Error",
        result.message ?? "Failed to load transactions",
        snackPosition: SnackPosition.BOTTOM,
        colorText: Colors.white,
        backgroundColor: Colors.red.withOpacity(0.7),
      );
    }
  }
}

// View
class TransactionHistoryView extends StatelessWidget {
  const TransactionHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(TransactionHistoryController());

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Transaction History',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: GlassBackground(
        child: SafeArea(
          child: GetX<TransactionHistoryController>(
            builder: (controller) {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              }

              if (controller.transactions.isEmpty) {
                return const Center(
                  child: Text(
                    'No transactions yet',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                itemCount: controller.transactions.length,
                itemBuilder: (context, index) {
                  final transaction = controller.transactions[index];
                  final isLast = index == controller.transactions.length - 1;

                  return Column(
                    children: [
                      _buildTransactionTile(transaction),
                      if (!isLast)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          child: Divider(
                            height: 1,
                            thickness: 0.5,
                            color: Colors.white.withOpacity(0.15),
                          ),
                        )
                      else
                        SizedBox(height: 20.h),
                      // Extra bottom space for last item
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionTile(Transaction transaction) {
    final DateFormat dateFormat = DateFormat('MMM d, yyyy');
    final DateFormat timeFormat = DateFormat('h:mm a');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left: Title + Date/Time
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transaction.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${dateFormat.format(transaction.date)}, ${timeFormat.format(transaction.date)}',
                style: TextStyle(color: Colors.white70, fontSize: 13.sp),
              ),
            ],
          ),
        ),
        // Right: Amount + Payment Method
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '- \$${transaction.amount.abs().toStringAsFixed(2)}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              transaction.paymentMethod,
              style: TextStyle(color: Colors.white60, fontSize: 13.sp),
            ),
          ],
        ),
      ],
    );
  }
}
