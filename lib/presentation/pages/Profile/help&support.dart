import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HelpSupportGeneralView extends StatelessWidget {
  const HelpSupportGeneralView({super.key});

  // List of sections with unique titles and descriptions
  // Easy to edit/add/remove in the future
  static final List<Map<String, String>> _sections = [
    {
      'title': 'Discover new features',
      'description':
          'AI Assistant is the go-to place for awesome coffee blends and cool brews, making your day a little brighter!',
    },
    {
      'title': 'Access support',
      'description':
          'Get instant help from our support team. Available 24/7 via chat, email, or phone for any issues you encounter.',
    },
    {
      'title': 'View tutorials',
      'description':
          'Step-by-step video and text guides to help you master all features of ChatNova AI quickly and easily.',
    },
    {
      'title': 'Check updates',
      'description':
          'Stay up to date with the latest app improvements, bug fixes, and exciting new AI capabilities.',
    },
    {
      'title': 'Contact us',
      'description':
          'Reach out directly to our team. Send feedback, suggestions, or report any concerns — we’d love to hear from you!',
    },
    {
      'title': 'Read reviews',
      'description':
          'See what other users are saying about ChatNova AI. Real experiences and ratings from the community.',
    },
    {
      'title': 'Explore community discussions',
      'description':
          'Join conversations with other users. Share tips, ask questions, and connect with the ChatNova AI community.',
    },
  ];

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
          'Help & Support',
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
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            itemCount: _sections.length,
            itemBuilder: (context, index) {
              final section = _sections[index];
              return Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: _buildExpandableSection(
                  title: section['title']!,
                  description: section['description']!,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required String description,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 0.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: ExpansionTile(
        backgroundColor: Colors.white.withOpacity(0.12),
        // When expanded
        collapsedBackgroundColor: Colors.white.withOpacity(0.05),
        // When collapsed
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(
          Icons.keyboard_arrow_down,
          color: Colors.white70,
          size: 24,
        ),
        children: [
          // Divider line when expanded
          Divider(
            height: 1,
            thickness: 0.5,
            color: Colors.white.withOpacity(0.3),
            indent: 20.w,
            endIndent: 20.w,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
            child: Text(
              description,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14.sp,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
