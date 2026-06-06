import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/drug_data.dart';
import '../data/tamil_translations.dart';

import '../models/user_model.dart';
import '../models/medication_log.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../services/auth_service.dart';
import '../models/medication_reminder.dart';
import '../services/data_export_service.dart';
import 'analytics_screen.dart';
import 'arrival_screen.dart';

import 'drug_inventory_screen.dart';
import 'manage_users_screen.dart';
import 'profile_screen.dart';
import 'prescriptions_screen.dart';
import 'reports_screen.dart';
import 'send_notification_screen.dart';
import 'settings_screen.dart';
import 'missed_alerts_screen.dart';
import 'taken_alerts_screen.dart';
import 'symptom_history_screen.dart';

class PharmacistHomeScreen extends StatefulWidget {
  const PharmacistHomeScreen({super.key});

  static const route = '/pharmacist-home';

  @override
  State<PharmacistHomeScreen> createState() => _PharmacistHomeScreenState();
}

class _PharmacistHomeScreenState extends State<PharmacistHomeScreen> {
  final _authService = AuthService();
  List<UserModel> _users = [];
  bool _isLoading = true;


  @override
  void initState() {
    super.initState();
    _loadUsers();
  }



  Future<void> _loadUsers() async {
    final allUsers = await _authService.getAllUsers();
    final currentUser = _authService.currentUser;
    
    // Filter to show only patients (not the current user, other pharmacists, or admins)
    final patients = allUsers.where((u) => 
        u.role == 'patient' && u.id != currentUser?.uid
    ).toList();
    
    if (mounted) {
      setState(() {
        _users = patients;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final theme = Theme.of(context);
    final langProvider = context.watch<LanguageProvider>();
    final isTamil = langProvider.isTamil;
    
    // Translation helper
    String t(String english) => isTamil ? TamilTranslations.getLabel(english) : english;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('Admin Dashboard')),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [

          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: t('Logout'),
            onPressed: () async {
              await context.read<AuthProvider>().signOut();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                ArrivalScreen.route,
                (_) => false,
              );
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context, user, theme, t),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Welcome Card
            Card(
              color: const Color(0xFFE0F2F1), // Light vibrant teal
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFB2DFDB), // Vibrant teal 100
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_pharmacy,
                        size: 32,
                        color: Color(0xFF00796B), // Vibrant teal 700
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('Welcome, Admin'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            user?.displayName ?? 'User',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.teal,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              t('ADMIN'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Recent Chats Section


            // Quick Actions
            Text(
              t('Quick Actions'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _buildActionCard(
                  icon: Icons.notifications_active,
                  title: t('Send Notification'),
                  color: const Color(0xFFE91E63), // Vibrant Pink
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SendNotificationScreen(),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  icon: Icons.warning_amber_rounded,
                  title: t('Missed Alerts'),
                  color: Colors.orange, // Vibrant Orange
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MissedAlertsScreen(),
                      ),
                    );
                  },
                  iconOverride: Icons.warning_amber_rounded,
                ),
                _buildActionCard(
                  icon: Icons.check_circle_outline,
                  title: t('Taken Alerts'),
                  color: Colors.green, // Vibrant Green
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TakenAlertsScreen(),
                      ),
                    );
                  },
                  iconOverride: Icons.check_circle_outline,
                ),
                _buildActionCard(
                  icon: Icons.inventory_2_outlined,
                  title: t('Drug Inventory'),
                  color: const Color(0xFF2196F3), // Vibrant Blue
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DrugInventoryScreen(),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  icon: Icons.receipt_long_outlined,
                  title: t('Prescriptions'),
                  color: const Color(0xFF00C853), // Vibrant Green
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PrescriptionsScreen()),
                    );
                  },
                ),
                _buildActionCard(
                  icon: Icons.analytics_outlined,
                  title: t('Reports'),
                  color: const Color(0xFF7C4DFF), // Vibrant Purple
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ReportsScreen()),
                    );
                  },
                ),

              ],
            ),
            const SizedBox(height: 24),

            // Patients List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t('Patients'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    setState(() => _isLoading = true);
                    _loadUsers();
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_users.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.people_outline, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          t('No users found'),
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _users.length,
                itemBuilder: (context, index) {
                  final u = _users[index];
                  return _UserMedicationCard(
                    user: u,
                    roleColor: _getRoleColor(u.role),
                    roleIcon: _getRoleIcon(u.role),
                    onDelete: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete User'),
                          content: Text('Are you sure you want to delete ${u.displayName}? This action cannot be undone.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: TextButton.styleFrom(foregroundColor: Colors.red),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      
                      if (confirmed == true) {
                        final authService = AuthService();
                        final error = await authService.deleteUser(u.id);
                        if (mounted) {
                          if (error == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${u.displayName} has been deleted'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            _loadUsers(); // Refresh the list
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(error),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      }
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // Widget to display missed medication alerts
  Widget _buildMissedMedicationAlerts(ThemeData theme) {
    return FutureBuilder<List<dynamic>>( // Using dynamic to avoid circular import if UserNotification isn't imported
      future: _authService.getMyNotifications(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        // Filter for alert type notifications (missed meds)
        final alerts = snapshot.data!.where((n) {
          // Check if it's an alert type (assuming UserNotification model)
          try {
             return n.type.toString().contains('alert');
          } catch (e) {
            return false;
          }
        }).toList();

        if (alerts.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orange[700], size: 20),
                const SizedBox(width: 8),
                Text(
                  'Missed Medication Alerts',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: alerts.length > 3 ? 3 : alerts.length, // Show max 3
              itemBuilder: (context, index) {
                final alert = alerts[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: Colors.orange.shade50,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.orange.shade200),
                  ),
                  child: InkWell(
                    onTap: () async {
                      // Navigate to profile details relative to this alert
                      final userProfile = await _authService.getUserProfile(alert.senderId);
                      if (userProfile != null && mounted) {
                        _showPatientDetails(userProfile);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.medication_liquid, color: Colors.orange[700], size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  alert.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange[900],
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  alert.message,
                                  style: TextStyle(
                                    color: Colors.orange[800],
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(Icons.access_time, size: 12, color: Colors.orange[600]),
                                    const SizedBox(width: 4),
                                    Text(
                                      alert.timeAgo, // Assuming timeAgo getter exists
                                      style: TextStyle(
                                        color: Colors.orange[600],
                                        fontSize: 11,
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(Icons.chevron_right, size: 16, color: Colors.orange[700]),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showPatientDetails(UserModel user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // User Avatar and Name
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: _getRoleColor(user.role).withOpacity(0.2),
                      backgroundImage: user.photoUrl != null
                          ? NetworkImage(user.photoUrl!)
                          : null,
                      child: user.photoUrl == null
                          ? Icon(
                              _getRoleIcon(user.role),
                              size: 40,
                              color: _getRoleColor(user.role),
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.displayName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getRoleColor(user.role).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _getRoleColor(user.role)),
                      ),
                      child: Text(
                        user.role.toUpperCase(),
                        style: TextStyle(
                          color: _getRoleColor(user.role),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              // User Details
              _buildDetailRow(Icons.email_outlined, 'Email', user.email),
              if (user.phoneNumber != null)
                _buildDetailRow(Icons.phone_outlined, 'Phone', user.phoneNumber!),
              if (user.opNumber != null)
                _buildDetailRow(Icons.badge_outlined, 'OP Number', user.opNumber!),
              if (user.age != null)
                _buildDetailRow(Icons.cake_outlined, 'Age', '${user.age} years'),
              if (user.gender != null)
                _buildDetailRow(Icons.person_outline, 'Gender',
                    user.gender!.substring(0, 1).toUpperCase() + user.gender!.substring(1)),
              const SizedBox(height: 16),
              // Medications Section
              if (user.medications.isNotEmpty) ...[
                const Text(
                  'Medications',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: user.medications.map((med) {
                    final drug = DrugData.getDrugById(med.drugId);
                    if (drug == null) return const SizedBox.shrink();
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.medication,
                            size: 14,
                            color: Colors.blue[700],
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              med.brandName.isNotEmpty
                                  ? '${drug.genericName} (${med.brandName})'
                                  : drug.genericName,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[700],
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SymptomHistoryScreen(userId: user.id),
                          ),
                        );
                      },
                      icon: const Icon(Icons.monitor_heart_outlined),
                      label: const Text('View Symptoms'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  value,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    IconData? iconOverride,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(iconOverride ?? icon, color: color, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon!')),
    );
  }

  Widget _buildDrawer(BuildContext context, dynamic user, ThemeData theme, String Function(String) t) {
    return Drawer(
      child: Column(
        children: [
          // Drawer Header with user info
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24,
              bottom: 24,
              left: 20,
              right: 20,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
              colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white,
                  backgroundImage: user?.photoUrl != null
                      ? NetworkImage(user!.photoUrl!)
                      : null,
                  child: user?.photoUrl == null
                      ? Text(
                          user?.displayName.isNotEmpty == true
                              ? user!.displayName[0].toUpperCase()
                              : 'A',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  user?.displayName ?? 'Admin',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  t('ADMIN'),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          
          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  icon: Icons.person_outline,
                  title: t('Profile'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, ProfileScreen.route);
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.people_outline,
                  title: t('Manage Users'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, ManageUsersScreen.route);
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.analytics_outlined,
                  title: t('Analytics'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
                    );
                  },
                ),

                const Divider(),
                _buildDrawerItem(
                  icon: Icons.settings_outlined,
                  title: t('Settings'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, SettingsScreen.route);
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.info_outline,
                  title: t('About'),
                  onTap: () {
                    Navigator.pop(context);
                    showAboutDialog(
                      context: context,
                      applicationName: 'Rxmentor',
                      applicationVersion: '1.0.0',
                      applicationIcon: const Icon(Icons.medical_services, size: 48),
                      children: [
                        const Text('A comprehensive medication management app for respiratory care.'),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          
          // Logout at bottom
          const Divider(height: 1),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.logout, color: Colors.red),
            ),
            title: Text(t('Logout'), style: const TextStyle(color: Colors.red)),
            trailing: const Icon(Icons.chevron_right, color: Colors.red),
            onTap: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().signOut();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                ArrivalScreen.route,
                (_) => false,
              );
            },
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF6366F1).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF6366F1)),
      ),
      title: Text(title),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'pharmacist':
        return const Color(0xFF2962FF); // Vibrant Blue
      default:
        return const Color(0xFF2196F3); // Vibrant Blue
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'pharmacist':
        return Icons.local_pharmacy;
      default:
        return Icons.person;
    }
  }
}

/// Card widget showing a user with their medications
class _UserMedicationCard extends StatefulWidget {
  const _UserMedicationCard({
    required this.user,
    required this.roleColor,
    required this.roleIcon,
    required this.onDelete,
  });

  final UserModel user;
  final Color roleColor;
  final IconData roleIcon;
  final VoidCallback onDelete;

  @override
  State<_UserMedicationCard> createState() => _UserMedicationCardState();
}

class _UserMedicationCardState extends State<_UserMedicationCard> {
  bool _isExpanded = false;
  Map<String, int>? _todaysSummary;
  List<MedicationLog>? _todaysLogs;
  bool _isLoadingSummary = false;
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _loadTodaysSummary();
  }

  Future<void> _loadTodaysSummary() async {
    setState(() => _isLoadingSummary = true);
    final summary = await _authService.getTodaysSummaryForUser(widget.user.id);
    final logs = await _authService.getTodaysMedicationLogsForUser(widget.user.id);
    if (mounted) {
      setState(() {
        _todaysSummary = summary;
        _todaysLogs = logs;
        _isLoadingSummary = false;
      });
    }
  }

  void _showSetReminderDialog(String drugId, String brandName, String displayName) {
    bool morning = false;
    bool afternoon = false;
    bool evening = false;
    bool night = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.alarm_add, color: Colors.blue[700]),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Set Reminder / நினைவூட்டலை அமை',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              if (brandName.isNotEmpty && brandName != displayName)
                Text(
                  'Brand / பிராண்ட்: $brandName',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              const SizedBox(height: 16),
              const Text(
                'Select Timings / நேரத்தைத் தேர்ந்தெடுக்கவும்:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              // Table-style checkboxes
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildTimingRow('🌅 Morning (8 to 9 AM) / காலை (8 - 9 மணி)', morning, (v) {
                      setDialogState(() => morning = v ?? false);
                    }),
                    Divider(height: 1, color: Colors.grey.shade300),
                    _buildTimingRow('☀️ Afternoon (12 to 1 PM) / மதியம் (12 - 1 மணி)', afternoon, (v) {
                      setDialogState(() => afternoon = v ?? false);
                    }),
                    Divider(height: 1, color: Colors.grey.shade300),
                    _buildTimingRow('🌇 Evening (4 to 5 PM) / மாலை (4 - 5 மணி)', evening, (v) {
                      setDialogState(() => evening = v ?? false);
                    }),
                    Divider(height: 1, color: Colors.grey.shade300),
                    _buildTimingRow('🌙 Night (9 to 10 PM) / இரவு (9 - 10 மணி)', night, (v) {
                      setDialogState(() => night = v ?? false);
                    }),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel / ரத்துசெய்'),
            ),
            FilledButton.icon(
              onPressed: (morning || afternoon || evening || night)
                  ? () async {
                      Navigator.pop(ctx);
                      await _saveReminder(drugId, brandName, morning, afternoon, evening, night);
                    }
                  : null,
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Set Reminder / நினைவூட்டல் அமை'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimingRow(String label, bool value, ValueChanged<bool?> onChanged) {
    return CheckboxListTile(
      title: Text(label, style: const TextStyle(fontSize: 13)),
      value: value,
      onChanged: onChanged,
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  Future<void> _saveReminder(String drugId, String brandName, bool morning, bool afternoon, bool evening, bool night) async {
    final List<TimeOfDay> times = [];
    if (morning) times.add(const TimeOfDay(hour: 8, minute: 0));
    if (afternoon) times.add(const TimeOfDay(hour: 12, minute: 0));
    if (evening) times.add(const TimeOfDay(hour: 16, minute: 0));
    if (night) times.add(const TimeOfDay(hour: 21, minute: 0));

    final reminder = MedicationReminder(
      id: 'reminder_$drugId',
      drugId: drugId,
      brandName: brandName,
      scheduledTimes: times,
      daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
      isEnabled: true,
      dosage: '1 tablet',
    );

    final success = await _authService.addPatientMedicationReminder(widget.user.id, reminder);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? 'Reminder set for ${widget.user.displayName}'
              : 'Failed to set reminder'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final medications = widget.user.medications;
    final hasMedications = medications.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: widget.roleColor.withOpacity(0.2),
              child: Icon(
                widget.roleIcon,
                color: widget.roleColor,
              ),
            ),
            title: Text(
              widget.user.displayName,
              style: const TextStyle(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // OP Number and Mobile Number for patient identification
                if (widget.user.opNumber != null || widget.user.phoneNumber != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        // OP Number Badge
                        if (widget.user.opNumber != null && widget.user.opNumber!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF009688).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFF009688),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.badge_outlined, size: 12, color: Color(0xFF009688)),
                                const SizedBox(width: 4),
                                Text(
                                  'OP: ${widget.user.opNumber}',
                                  style: const TextStyle(
                                    color: Color(0xFF009688),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        // Mobile Number
                        if (widget.user.phoneNumber != null && widget.user.phoneNumber!.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.phone_outlined, size: 13, color: Colors.grey[700]),
                              const SizedBox(width: 4),
                              Text(
                                widget.user.phoneNumber!,
                                style: TextStyle(
                                  fontSize: 11, 
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                // Role badge and Age/Gender info
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      // Role Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: widget.roleColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: widget.roleColor,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          widget.user.role.toUpperCase(),
                          style: TextStyle(
                            color: widget.roleColor,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (widget.user.age != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.cake_outlined, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.user.age} yrs',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      if (widget.user.gender != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_outline, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              widget.user.gender!.capitalize(),
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                if (hasMedications)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${medications.length} medication${medications.length == 1 ? '' : 's'}',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Delete Button
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                  tooltip: 'Delete User',
                  onPressed: widget.onDelete,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
                if (hasMedications)
                  IconButton(
                    icon: Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                    ),
                    onPressed: () {
                      setState(() => _isExpanded = !_isExpanded);
                    },
                  ),
              ],
            ),
            onTap: hasMedications
                ? () => setState(() => _isExpanded = !_isExpanded)
                : null,
          ),
          if (_isExpanded && hasMedications)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const Text(
                    'Current Medications / தற்போதைய மருந்துகள்:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: medications.map((med) {
                      final drug = DrugData.getDrugById(med.drugId);
                      // Fallback to brand name if drug not found
                      final displayName = drug?.genericName ?? med.brandName;
                      
                      return InkWell(
                        onTap: () => _showSetReminderDialog(med.drugId, med.brandName, displayName),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 270),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.medication,
                                  size: 14,
                                  color: Colors.blue[700],
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    med.brandName.isNotEmpty && drug != null && med.brandName != drug.genericName
                                        ? '${drug.genericName} (${med.brandName})'
                                        : displayName,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(Icons.alarm_add, size: 14, color: Colors.blue[700]),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  // Today's Summary Section
                  if (_todaysSummary != null && (_todaysSummary!['taken']! > 0 || _todaysSummary!['pending']! > 0 || _todaysSummary!['missed']! > 0)) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.calendar_today, size: 16, color: Colors.grey[700]),
                              const SizedBox(width: 8),
                              Text(
                                "Today's Summary / இன்றைய சுருக்கம்",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Colors.grey[800],
                                ),
                              ),
                              const Spacer(),
                              if (_isLoadingSummary)
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              else
                                InkWell(
                                  onTap: _loadTodaysSummary,
                                  child: Icon(Icons.refresh, size: 16, color: Colors.grey[600]),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildSummaryItem(
                                icon: Icons.check_circle,
                                value: _todaysSummary!['taken']!,
                                label: 'Taken / எடுத்தது',
                                color: const Color(0xFF00C853),
                                logs: _todaysLogs?.where((l) => l.status == MedicationStatus.taken).toList() ?? [],
                              ),
                              _buildSummaryItem(
                                icon: Icons.schedule,
                                value: _todaysSummary!['pending']!,
                                label: 'Pending / நிலுவை',
                                color: const Color(0xFFFF9100),
                                logs: _todaysLogs?.where((l) => l.status == MedicationStatus.pending).toList() ?? [],
                              ),
                              _buildSummaryItem(
                                icon: Icons.cancel,
                                value: _todaysSummary!['missed']!,
                                label: 'Missed / தவறவிட்டது',
                                color: const Color(0xFFFF5252),
                                logs: _todaysLogs?.where((l) => l.status == MedicationStatus.missed).toList() ?? [],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Action Buttons Row
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      // View Symptoms Button
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SymptomHistoryScreen(userId: widget.user.id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.monitor_heart_outlined, size: 16),
                        label: const Text('View Symptoms'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                      // Send Notification Button
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SendNotificationScreen(recipient: widget.user),
                            ),
                          );
                        },
                        icon: const Icon(Icons.notifications, size: 16),
                        label: const Text('Send Notification'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          textStyle: const TextStyle(fontSize: 12),
                          backgroundColor: const Color(0xFFE91E63),
                          foregroundColor: Colors.white,
                        ),
                      ),
                      // Download Report Button
                      ElevatedButton.icon(
                        onPressed: () => _downloadPatientReport(context, widget.user),
                        icon: const Icon(Icons.download, size: 16),
                        label: const Text('Download Report'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          textStyle: const TextStyle(fontSize: 12),
                          backgroundColor: const Color(0xFF7C4DFF),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required int value,
    required String label,
    required Color color,
    required List<MedicationLog> logs,
  }) {
    return InkWell(
      onTap: logs.isNotEmpty ? () => _showMedicationDetails(label, logs, color, icon) : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 2),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMedicationDetails(String title, List<MedicationLog> logs, Color color, IconData icon) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$title Medications / மருந்துகள்',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          widget.user.displayName,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${logs.length}',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final log = logs[index];
                  final hour = log.scheduledTime.hour > 12 
                      ? log.scheduledTime.hour - 12 
                      : (log.scheduledTime.hour == 0 ? 12 : log.scheduledTime.hour);
                  final minute = log.scheduledTime.minute.toString().padLeft(2, '0');
                  final period = log.scheduledTime.hour >= 12 ? 'PM' : 'AM';
                  final timeStr = '$hour:$minute $period';
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.medication, color: color),
                      ),
                      title: Text(
                        log.brandName.isNotEmpty ? log.brandName : log.drugId,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        log.status == MedicationStatus.taken && log.actualTime != null
                            ? 'Taken at / எடுத்த நேரம்: $timeStr'
                            : log.status == MedicationStatus.missed
                                ? 'Missed at / தவறவிட்ட நேரம்: $timeStr'
                                : 'Scheduled / திட்டமிடப்பட்டது: $timeStr',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      trailing: Icon(icon, color: color, size: 20),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Download patient health report as PDF
  Future<void> _downloadPatientReport(BuildContext context, UserModel patient) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Generating Report...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final exportService = DataExportService();
      final filePath = await exportService.exportUserDataAsPdf(patient);
      
      if (!context.mounted) return;
      Navigator.pop(context); // Close loading dialog
      
      if (filePath != null) {
        // Share the PDF file
        await Share.shareXFiles(
          [XFile(filePath)],
          subject: 'Health Report - ${patient.displayName}',
          text: 'Patient Health Report for ${patient.displayName}',
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to generate report'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

/// Extension to capitalize first letter of string
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}


