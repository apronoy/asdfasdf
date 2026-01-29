import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Assuming you have this

class AboutUsView extends StatelessWidget {
  const AboutUsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'About Us',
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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 20.h),
                Image.asset('assets/image/robot.png'),
                // AI Assistant Avatar
                SizedBox(height: 16.h),

                // Title
                const Text(
                  'AI Assistant',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 8.h),

                // Subtitle
                const Text(
                  'Welcome to ChatNova AI!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 8.h),

                // Description
                Text(
                  'Your smart AI assistant for seamless conversations!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16.sp),
                ),

                SizedBox(height: 32.h),

                // Our Mission Section
                _buildSection(
                  title: 'Our Mission',
                  content:
                      'At ChatNova AI, we believe in making AI-powered communication effortless, intelligent, and accessible to everyone. Our chatbot helps users get quick responses, automate tasks, and enhance productivity—anytime, anywhere.',
                ),
                SizedBox(height: 20.h),
                _divider(),
                SizedBox(height: 20.h),

                // Meet the Team Section
                _buildSection(
                  title: 'Meet the Team',
                  content:
                      'Founded by a passionate team of AI engineers, linguists, and developers, ChatNova AI is constantly evolving to deliver the best chatbot experience.',
                ),
                SizedBox(height: 20.h),
                _divider(),
                SizedBox(height: 20.h),

                // Meet the Team Section
                _buildSection(
                  title: 'Contact Us',
                  content:
                      'Email: support@chatnovaai.com\nWebsite: www.chatnovaai.com',
                ),
                SizedBox(height: 20.h),

                // Contact Us Section
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String content,
    bool isContact = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          content,
          style: TextStyle(
            color: isContact ? Colors.white70 : Colors.white70,
            fontSize: 16.sp,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

Widget _divider() {
  return Divider(
    height: 1,
    thickness: 0.5,
    color: Colors.white,
    indent: 1.w,
    endIndent: 1.w,
  );
}
