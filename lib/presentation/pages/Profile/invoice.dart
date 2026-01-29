import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:Z99/theams/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart'; // If you have download icon as SVG

class InvoiceView extends StatelessWidget {
  const InvoiceView({super.key});

  @override
  Widget build(BuildContext context) {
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
          'Invoice',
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
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Table Header
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Qty.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Plan',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Status',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Amount',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                // Divider under header
                Divider(color: Colors.white, thickness: 0.5),

                SizedBox(height: 12.h),

                // Table Rows
                _buildInvoiceRow(
                  qty: '01.',
                  plan: 'Weekly',
                  status: 'Paid',
                  amount: '\$9.99',
                  statusColor: Colors.green,
                ),
                Divider(color: Colors.white70, thickness: 0.5),
                _buildInvoiceRow(
                  qty: '02.',
                  plan: 'Monthly',
                  status: 'Unpaid',
                  amount: '\$49.99',
                  statusColor: Colors.redAccent,
                ),
                Divider(color: Colors.white70, thickness: 0.5),
                _buildInvoiceRow(
                  qty: '03.',
                  plan: 'Yearly',
                  status: 'Paid',
                  amount: '\$94.99',
                  statusColor: Colors.green,
                ),
                Divider(color: Colors.white70, thickness: 0.5),
                SizedBox(height: 10.h),
                Divider(
                  color: AppColor.whiteColor,
                  thickness: 1.5,
                  indent: 240,
                ),
                // Total Summary
                Container(
                  padding: EdgeInsets.all(10.w),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildTotalRow(label: 'Total Paid', amount: '104.98'),
                      _buildTotalRow(label: 'Total Unpaid', amount: '49.99'),
                      SizedBox(height: 16.h),
                      Container(
                        height: 53.h,
                        width: 180.w,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12.r),
                            bottomLeft: Radius.circular(12.r),
                          ),
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(12.0),
                              child: Text(
                                'Total',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.arrow_forward,
                                  color: Colors.white,
                                  size: 20.w,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  '154.97',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 40.h),

                // Invoice Details Section
                Text(
                  'Weekly',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 20.h),

                _buildDetailRow(label: 'Invoice Number', value: '# SB-001598'),
                _buildDetailRow(label: 'Date', value: 'October 07th 2022'),
                _buildDetailRow(label: 'Due Date', value: 'October 05th 2022'),
                _buildDetailRow(
                  label: 'Billed to',
                  value: 'Joe Biden',
                  value2:
                      'The White House\n600 Pennsylvania\n Avenue NW Washington, D.C.',
                ),

                SizedBox(height: 60.h),

                // Download Button
                Center(
                  child: Container(
                    width: double.infinity,
                    height: 56.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0XFFB451C6),
                          Color(0XFF8B61F2),
                          Color(0XFF8AB9CE),

                          // blue
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            'assets/icon/download.svg',
                            width: 24.w,
                            height: 24.w,
                            colorFilter: const ColorFilter.mode(
                              AppColor.whiteColor,
                              BlendMode.srcIn,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            'Download',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInvoiceRow({
    required String qty,
    required String plan,
    required String status,
    required String amount,
    required Color statusColor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Text(
              qty,
              style: TextStyle(color: Colors.white, fontSize: 15.sp),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              plan,
              style: TextStyle(color: Colors.white, fontSize: 15.sp),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                amount,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow({required String label, required String amount}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.white70, fontSize: 16.sp),
          ),
          SizedBox(width: 20.w),
          Text(
            '\$$amount',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    String? value2,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.white70, fontSize: 18.sp),
              ),
              SizedBox(width: 24.w),
              Text(
                value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.right,
              ),
            ],
          ),
          if (value2 != null) ...[
            SizedBox(height: 10.h),
            Text(
              value2,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ],
      ),
    );
  }
}
