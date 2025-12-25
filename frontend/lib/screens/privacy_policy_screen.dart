// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: const Color(0xFF1E293B),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E293B),
              Color(0xFF111827),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last updated: ${DateTime.now().toString().split(' ')[0]}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSection(
                      '1. Information We Collect',
                      'We collect information that you provide directly to us, including:\n\n'
                          '• Personal information (name, email address)\n'
                          '• Professional information (skills, experience)\n'
                          '• Career preferences and goals\n'
                          '• Usage data and interaction with our platform',
                    ),
                    _buildSection(
                      '2. How We Use Your Information',
                      'We use the collected information to:\n\n'
                          '• Provide personalized career recommendations\n'
                          '• Analyze and improve our services\n'
                          '• Communicate with you about our services\n'
                          '• Ensure the security of your account',
                    ),
                    _buildSection(
                      '3. Data Security',
                      // go_router not needed here; using Navigator.pop for back navigation
                      // import 'package:go_router/go_router.dart';
                    ),
                    _buildSection(
                      '4. Information Sharing',
                      'We do not sell or share your personal information with third parties except:\n\n'
                          '• With your consent\n'
                          '• To comply with legal obligations\n'
                          '• To protect our rights and safety',
                    ),
                    _buildSection(
                      '5. Your Rights',
                      'You have the right to:\n\n'
                          '• Access your personal information\n'
                          '• Correct inaccurate information\n'
                          '• Request deletion of your information\n'
                          '• Opt-out of certain data processing activities',
                    ),
                    const SizedBox(height: 100), // Space for button
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF0F172A).withOpacity(0),
                        const Color(0xFF0F172A),
                      ],
                    ),
                  ),
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'I Understand',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
