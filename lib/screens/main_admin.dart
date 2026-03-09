// ignore_for_file: use_super_parameters, deprecated_member_use, duplicate_ignore

import 'package:flutter/material.dart';

class MainAdminScreen extends StatelessWidget {
  const MainAdminScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E3A5F),
              Color(0xFF2E5984),
              Colors.grey.shade200,
            ],
            stops: [0.0, 0.3, 0.3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header Section
              _buildHeader(),

              // Main Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                    children: [
                      _buildMenuButton(
                        context,
                        icon: Icons.people,
                        title: 'View All\nStudents',
                        color: Color(0xFF4A90E2),
                        onTap: () {
                          // Navigate to students list
                        },
                      ),
                      _buildMenuButton(
                        context,
                        icon: Icons.school,
                        title: 'View All\nFaculties',
                        color: Color(0xFF50C878),
                        onTap: () {
                          // Navigate to faculties list
                        },
                      ),
                      _buildMenuButton(
                        context,
                        icon: Icons.person_add,
                        title: 'Add\nFaculties',
                        color: Color(0xFFFF6B6B),
                        onTap: () {
                          // Navigate to add faculty
                        },
                      ),
                      _buildMenuButton(
                        context,
                        icon: Icons.account_circle,
                        title: 'My\nProfile',
                        color: Color(0xFFFFB347),
                        onTap: () {
                          // Navigate to admin profile
                        },
                      ),
                      _buildMenuButton(
                        context,
                        icon: Icons.feedback,
                        title: 'Students\nFeedback',
                        color: Color(0xFF9B59B6),
                        onTap: () {
                          // Navigate to feedback
                        },
                      ),
                      _buildMenuButton(
                        context,
                        icon: Icons.emoji_events,
                        title: 'Our College\nAchievements',
                        color: Color(0xFFFFD700),
                        onTap: () {
                          // Navigate to achievements
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF1E3A5F), Color(0xFF2E5984)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset('assets/logo.png', fit: BoxFit.cover),
            ),
          ),
          SizedBox(width: 16),
          // Title and Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AskSir',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'RVIT Students Query Portal',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: color),
            ),
            SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E3A5F),
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
