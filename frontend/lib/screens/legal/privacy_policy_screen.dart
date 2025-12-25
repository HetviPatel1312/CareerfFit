import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF3B82F6),
              Color(0xFF1E3A8A),
            ],
          ),
        ),
        child: SafeArea(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  const Text(
                    'Privacy Policy',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ).animate().fadeIn(delay: 200.ms, duration: 600.ms),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    'Last updated: ${DateTime.now().toString().split(' ')[0]}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ).animate().fadeIn(delay: 400.ms, duration: 600.ms),
                  
                  const SizedBox(height: 32),
                  
                  // Content
                  _buildSection(
                    '1. Information We Collect',
                    'We collect information you provide directly to us, such as when you create an account, complete a questionnaire, or contact us for support. This may include:\n\n• Personal information (name, email address, phone number)\n• Career-related information (education, experience, interests)\n• Questionnaire responses and career preferences\n• Communication records when you contact us',
                  ).animate().slideX(delay: 600.ms, duration: 600.ms),
                  
                  _buildSection(
                    '2. How We Use Your Information',
                    'We use the information we collect to:\n\n• Provide, maintain, and improve our services\n• Process your career assessments and provide recommendations\n• Send you technical notices, updates, and support messages\n• Respond to your comments and questions\n• Develop new products and services\n• Personalize your experience with our platform',
                  ).animate().slideX(delay: 800.ms, duration: 600.ms),
                  
                  _buildSection(
                    '3. Information Sharing',
                    'We do not sell, trade, or otherwise transfer your personal information to third parties without your consent, except in the following circumstances:\n\n• With your explicit consent\n• To comply with legal obligations\n• To protect our rights and safety\n• In connection with a business transfer or acquisition\n• With service providers who assist us in operating our platform',
                  ).animate().slideX(delay: 1000.ms, duration: 600.ms),
                  
                  _buildSection(
                    '4. Data Security',
                    'We implement appropriate technical and organizational security measures to protect your personal information against unauthorized access, alteration, disclosure, or destruction. These measures include:\n\n• Encryption of data in transit and at rest\n• Regular security assessments and updates\n• Access controls and authentication\n• Secure data centers and infrastructure',
                  ).animate().slideX(delay: 1200.ms, duration: 600.ms),
                  
                  _buildSection(
                    '5. Cookies and Tracking',
                    'We use cookies and similar tracking technologies to enhance your experience on our platform. These technologies help us:\n\n• Remember your preferences and settings\n• Analyze how you use our services\n• Improve our platform functionality\n• Provide personalized content and recommendations',
                  ).animate().slideX(delay: 1400.ms, duration: 600.ms),
                  
                  _buildSection(
                    '6. Your Rights',
                    'You have the right to:\n\n• Access your personal information\n• Correct inaccurate or incomplete data\n• Delete your personal information\n• Object to processing of your data\n• Data portability\n• Withdraw consent at any time\n• Lodge a complaint with supervisory authorities',
                  ).animate().slideX(delay: 1600.ms, duration: 600.ms),
                  
                  _buildSection(
                    '7. Data Retention',
                    'We retain your personal information for as long as necessary to provide our services and fulfill the purposes outlined in this privacy policy. We will delete or anonymize your personal information when:\n\n• You request account deletion\n• The information is no longer necessary for our services\n• Legal retention periods expire',
                  ).animate().slideX(delay: 1800.ms, duration: 600.ms),
                  
                  _buildSection(
                    '8. Children\'s Privacy',
                    'Our services are not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13. If we become aware that we have collected personal information from a child under 13, we will take steps to delete such information.',
                  ).animate().slideX(delay: 2000.ms, duration: 600.ms),
                  
                  _buildSection(
                    '9. International Transfers',
                    'Your information may be transferred to and processed in countries other than your own. We ensure that such transfers comply with applicable data protection laws and implement appropriate safeguards to protect your personal information.',
                  ).animate().slideX(delay: 2200.ms, duration: 600.ms),
                  
                  _buildSection(
                    '10. Changes to This Policy',
                    'We may update this privacy policy from time to time. We will notify you of any changes by posting the new privacy policy on this page and updating the "Last updated" date. We encourage you to review this privacy policy periodically.',
                  ).animate().slideX(delay: 2400.ms, duration: 600.ms),
                  
                  const SizedBox(height: 32),
                  
                  // Data Protection Notice
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFF59E0B), width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.security, color: Color(0xFFF59E0B), size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              'Data Protection Notice',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'We are committed to protecting your privacy and ensuring the security of your personal information. Your data is processed in accordance with applicable data protection laws and our internal security policies.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF92400E),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 2600.ms, duration: 600.ms),
                  
                  const SizedBox(height: 24),
                  
                  // Contact Information
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Contact Information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'If you have any questions about this Privacy Policy or our data practices, please contact us at:',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Email: privacy@careerfit.com\nPhone: +1 (555) 123-4567\nData Protection Officer: dpo@careerfit.com',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF3B82F6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 2800.ms, duration: 600.ms),
                  
                  const SizedBox(height: 24),
                  
                  // Back Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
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
                  ).animate().slideY(delay: 3000.ms, duration: 600.ms),
                ],
              ),
            ),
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
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
