import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: const Color(0xFF1F2937),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              if (context.mounted) {
                context.go('/splash');
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1F2937),
              Color(0xFF374151),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, Admin',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ).animate().fadeIn(delay: 200.ms, duration: 600.ms),
                    const SizedBox(height: 8),
                    Text(
                      'Manage your CareerFit platform',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ).animate().fadeIn(delay: 400.ms, duration: 600.ms),
                  ],
                ),
                
                const SizedBox(height: 40),
                
                // Management Cards Grid
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      // User Management
                      _buildManagementCard(
                        context,
                        icon: Icons.people_outline,
                        title: 'User Management',
                        subtitle: 'Manage users, view profiles',
                        color: const Color(0xFF3B82F6),
                        onTap: () => _showUserManagement(context),
                      ).animate().slideY(delay: 600.ms, duration: 600.ms),
                      
                      // Career Management
                      _buildManagementCard(
                        context,
                        icon: Icons.work_outline,
                        title: 'Career Management',
                        subtitle: 'Add, edit career roles',
                        color: const Color(0xFF10B981),
                        onTap: () => _showCareerManagement(context),
                      ).animate().slideY(delay: 800.ms, duration: 600.ms),
                      
                      // Roadmap Management
                      _buildManagementCard(
                        context,
                        icon: Icons.route_outlined,
                        title: 'Roadmap Management',
                        subtitle: 'Manage learning paths',
                        color: const Color(0xFFF59E0B),
                        onTap: () => _showRoadmapManagement(context),
                      ).animate().slideY(delay: 1000.ms, duration: 600.ms),
                      
                      // Resources Management
                      _buildManagementCard(
                        context,
                        icon: Icons.library_books_outlined,
                        title: 'Resources Management',
                        subtitle: 'Learning resources & salary data',
                        color: const Color(0xFFEF4444),
                        onTap: () => _showResourcesManagement(context),
                      ).animate().slideY(delay: 1200.ms, duration: 600.ms),
                      
                      // Analytics
                      _buildManagementCard(
                        context,
                        icon: Icons.analytics_outlined,
                        title: 'Analytics',
                        subtitle: 'Platform insights & reports',
                        color: const Color(0xFF8B5CF6),
                        onTap: () => _showAnalytics(context),
                      ).animate().slideY(delay: 1400.ms, duration: 600.ms),
                      
                      // Settings
                      _buildManagementCard(
                        context,
                        icon: Icons.settings_outlined,
                        title: 'Settings',
                        subtitle: 'Platform configuration',
                        color: const Color(0xFF6B7280),
                        onTap: () => _showSettings(context),
                      ).animate().slideY(delay: 1600.ms, duration: 600.ms),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildManagementCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                size: 30,
                color: color,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showUserManagement(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2937),
        title: const Text('User Management', style: TextStyle(color: Colors.white)),
        content: const Text(
          'User management features:\n\n• View all users\n• Edit user profiles\n• Remove users\n• View user activity\n• Manage user roles',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showCareerManagement(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2937),
        title: const Text('Career Management', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Career management features:\n\n• Add new career roles\n• Edit existing careers\n• Update career information\n• Manage career categories\n• Set salary ranges',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showRoadmapManagement(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2937),
        title: const Text('Roadmap Management', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Roadmap management features:\n\n• Create learning paths\n• Add roadmap steps\n• Set difficulty levels\n• Update time estimates\n• Manage prerequisites',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showResourcesManagement(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2937),
        title: const Text('Resources Management', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Resources management features:\n\n• Add learning resources\n• Update salary data\n• Manage resource categories\n• Link resources to careers\n• Monitor resource usage',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAnalytics(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2937),
        title: const Text('Analytics', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Analytics features:\n\n• User engagement metrics\n• Popular career paths\n• Questionnaire insights\n• Platform usage statistics\n• Growth reports',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2937),
        title: const Text('Settings', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Platform settings:\n\n• General configuration\n• Email templates\n• Notification settings\n• Security settings\n• Backup & restore',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
