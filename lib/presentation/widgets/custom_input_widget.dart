import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theams/app_color.dart';

class CustomInputWidget extends StatefulWidget {
  const CustomInputWidget({
    super.key,

    // Controllers
    this.controller,
    this.textEditingController,

    // Callbacks
    required this.onChanged,

    // UI
    this.hintText = '',
    this.hintTextColor,
    this.fontSize = 14,
    this.glassEffect = false,
    this.borderRadius = 4,
    this.height = 46,
    this.borderWidth = .5,
    this.borderColor,
    this.backgroundColor,
    this.horizontal = 14,
    this.vertical = 12,
    this.trailing,
    this.leading = false,

    // Password
    this.obscureText = false,
    this.suffixIcon,

    // Keyboard
    this.keyboardType = TextInputType.text,      // ← NEW
    this.textInputAction = TextInputAction.done, // optional bonus
  });

  /// Controllers
  final TextEditingController? controller;
  final TextEditingController? textEditingController;

  /// Callbacks
  final ValueChanged<String> onChanged;

  /// UI
  final String hintText;
  final Color? hintTextColor;
  final double fontSize;
  final bool glassEffect;
  final double borderRadius;
  final double height;
  final double borderWidth;
  final Color? borderColor;
  final Color? backgroundColor;
  final double horizontal;
  final double vertical;
  final Widget? trailing;
  final bool leading;

  /// Password
  final bool obscureText;
  final Widget? suffixIcon;

  /// Keyboard ← NEW
  final TextInputType keyboardType;
  final TextInputAction textInputAction;

  @override
  State<CustomInputWidget> createState() => _CustomInputWidgetState();
}

class _CustomInputWidgetState extends State<CustomInputWidget> {
  late bool _obscure;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;

    // Use whichever controller is provided
    _controller = widget.controller ??
        widget.textEditingController ??
        TextEditingController();
  }

  @override
  void dispose() {
    if (widget.controller == null && widget.textEditingController == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius.r),
      child: BackdropFilter(
        filter: widget.glassEffect
            ? ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10)
            : ui.ImageFilter.blur(sigmaX: 0, sigmaY: 0),
        child: Container(
          height: widget.height.h,
          padding: EdgeInsets.symmetric(
            horizontal: widget.horizontal.w,
            vertical: widget.vertical.h,
          ),
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? Colors.transparent,
            borderRadius: BorderRadius.circular(widget.borderRadius.r),
            border: Border.all(
              color: widget.borderColor ?? AppColor.blueLiteColor,
              width: widget.borderWidth,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  cursorColor: AppColor.whiteColor,
                  controller: _controller,
                  obscureText: _obscure,
                  onChanged: widget.onChanged,

                  // →→→ Added keyboard settings
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,

                  style: GoogleFonts.inter(
                    fontSize: widget.fontSize.sp,
                    color: AppColor.getTextColor(context),
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle: GoogleFonts.inter(
                      fontSize: widget.fontSize.sp,
                      color: widget.hintTextColor ??
                          AppColor.getHintTextColor(context),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),

              /// Eye toggle OR custom suffix
              if (widget.obscureText)
                GestureDetector(
                  onTap: () => setState(() => _obscure = !_obscure),
                  child: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                    size: 18.sp,
                    color: AppColor.getSecondaryTextColor(context),
                  ),
                )
              else if (widget.suffixIcon != null)
                widget.suffixIcon!,
            ],
          ),
        ),
      ),
    );
  }
}