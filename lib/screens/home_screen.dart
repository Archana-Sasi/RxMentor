import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../data/tamil_translations.dart';
import '../models/medication_log.dart';
import '../models/prescription_model.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import 'arrival_screen.dart';
import '../data/drug_data.dart';
import '../data/curated_medicine_data.dart';
import '../models/drug_model.dart';
import '../models/medication_reminder.dart';
import 'drug_detail_screen.dart';import 'drug_directory_screen.dart';
import 'my_medications_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'symptom_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const route = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _motivationalQuotes = [
    "Great job taking your medicine—every dose is a step toward better health.",
    "Consistency in medication today brings a healthier tomorrow.",
    "You’re taking control of your health—keep going!",
    "Every dose matters. Keep up the good work.",
    "Small steps like this lead to big recovery.",
    "Healing begins with the right steps—taking your medicine is one of them.",
    "Your discipline today is your strength tomorrow.",
    "Stay consistent, stay strong, and recovery will follow.",
    "Good habits build better health—well done!",
    "Nice work! Don’t forget your next dose 😊",
    "You’re doing great—keep following your routine!",
    "One more step closer to feeling better!"
  ];

  String _getRandomQuote() {
    return _motivationalQuotes[math.Random().nextInt(_motivationalQuotes.length)];
  }

  final _authService = AuthService();
  Map<String, int> _summary = {'taken': 0, 'pending': 0, 'missed': 0};
  List<MedicationLog> _allPendingLogs = [];
  List<MedicationLog> _pendingLogs = [];
  List<MedicationLog> _overdueLogs = [];
  List<MedicationLog> _takenLogs = [];
  List<MedicationLog> _missedLogs = [];
  List<Prescription> _prescriptions = [];
  bool _isLoadingSummary = true;
  bool _isLoadingPrescriptions = true;
  bool _isLoadingMyMedications = true;
  int _unreadNotifications = 0;
  List<Map<String, dynamic>> _myMedicationsRaw = [];
  List<MedicationReminder> _myReminders = [];
  
  @override
  void initState() {
    super.initState();
    _loadSummary();
    _loadNotificationCount();
    _loadPrescriptions();
    _loadMyMedications();
  }

  Future<void> _loadMyMedications() async {
    setState(() => _isLoadingMyMedications = true);
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      final meds = await _authService.getCurrentUserMedications();
      final reminders = await _authService.getMedicationReminders();
      if (mounted) {
        setState(() {
          _myMedicationsRaw = meds;
          _myReminders = reminders;
          _isLoadingMyMedications = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoadingMyMedications = false);
    }
  }

  Future<void> _loadPrescriptions() async {
    setState(() => _isLoadingPrescriptions = true);
    
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      final prescriptions = await _authService.getPrescriptionsForPatient(user.id);
      if (mounted) {
        setState(() {
          _prescriptions = prescriptions.where((p) => p.isActive).toList();
          _isLoadingPrescriptions = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoadingPrescriptions = false);
    }
  }

  Future<void> _loadNotificationCount() async {
    final count = await _authService.getUnreadNotificationCount();
    if (mounted) {
      setState(() => _unreadNotifications = count);
    }
  }

  Future<void> _loadSummary() async {
    setState(() => _isLoadingSummary = true);
    
    // Generate today's logs based on reminders
    await _authService.generateTodaysLogs();
    
    // Get summary and pending logs
    final summary = await _authService.getTodaysSummary();
    final logs = await _authService.getTodaysMedicationLogs();
    
    final now = DateTime.now();
    
    // Auto-schedule reminders dynamically
    final reminders = await _authService.getMedicationReminders();
    for (var r in reminders) {
      if (r.isEnabled) {
        NotificationService().scheduleReminder(r);
      }
    }

    bool isWithinWindow(DateTime scheduledTime) {
      final sHour = scheduledTime.hour;
      final cHour = now.hour;
      if (sHour == 8) return cHour >= 6 && cHour < 10;
      if (sHour == 12) return cHour >= 12 && cHour < 14;
      if (sHour == 16) return cHour >= 16 && cHour < 18;
      if (sHour == 20) return cHour >= 20 && cHour < 22;
      return cHour >= (sHour - 2) && cHour < (sHour + 2);
    }
    
    // Split into upcoming (future) and overdue (past but still pending)
    final pendingLogs = logs.where((log) => 
      log.status == MedicationStatus.pending && 
      !now.isAfter(log.scheduledTime) &&
      isWithinWindow(log.scheduledTime)
    ).toList();
    
    final allOverdueLogs = logs.where((log) => 
      log.status == MedicationStatus.pending && 
      now.isAfter(log.scheduledTime)
    ).toList();
    
    final visibleOverdueLogs = allOverdueLogs.where((log) => 
      isWithinWindow(log.scheduledTime)
    ).toList();
    
    // Get taken and missed logs
    final takenLogs = logs.where((log) => 
      log.status == MedicationStatus.taken
    ).toList();
    
    final missedLogs = logs.where((log) => 
      log.status == MedicationStatus.missed
    ).toList();
    
    final allPendingLogsRaw = logs.where((log) => 
      log.status == MedicationStatus.pending
    ).toList();
    allPendingLogsRaw.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));

    // Sort pending by scheduled time (soonest first)
    pendingLogs.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
    // Sort overdue by scheduled time (most recent first)
    visibleOverdueLogs.sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));
    // Sort taken/missed by actual/scheduled time (most recent first)
    takenLogs.sort((a, b) => (b.actualTime ?? b.scheduledTime).compareTo(a.actualTime ?? a.scheduledTime));
    missedLogs.sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));
    
    if (mounted) {
      setState(() {
        _summary = summary;
        _allPendingLogs = allPendingLogsRaw;
        _pendingLogs = pendingLogs;
        _overdueLogs = visibleOverdueLogs;
        _takenLogs = takenLogs;
        _missedLogs = missedLogs;
        _isLoadingSummary = false;
      });
      
      // Check for auto-miss after loading (using ALL overdue logs)
      _checkAutoMiss(allOverdueLogs);
    }
  }

  Future<void> _checkAutoMiss(List<MedicationLog> overdueLogs) async {
    final now = DateTime.now();
    for (final log in overdueLogs) {
      final scheduledTime = log.scheduledTime;
      final diff = now.difference(scheduledTime);
      
      // If overdue by more than 10 minutes, auto-mark as missed
      if (diff.inMinutes >= 10) {
        debugPrint('Auto-marking ${log.brandName} as missed (overdue by ${diff.inMinutes}m)');
        // Fire and forget, but ensure it runs
        _authService.updateMedicationLogStatus(
          log.id, 
          MedicationStatus.missed,
        ).then((success) {
          if (success) {
             if (mounted) _loadSummary(); // Reload to reflect
          }
        });
      }
    }
  }

  String _t(String english) {
    if (!mounted) return english;
    return context.read<LanguageProvider>().isTamil 
        ? TamilTranslations.getLabel(english) 
        : english;
  }

  Future<void> _markAsTaken(MedicationLog log) async {
    final success = await _authService.updateMedicationLogStatus(
      log.id, 
      MedicationStatus.taken,
    );
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${log.brandName} ${_t('marked as taken!')}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(_t(_getRandomQuote()), style: const TextStyle(fontSize: 13)),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
        ),
      );
      _loadSummary();
    }
  }

  Future<void> _markAsMissed(MedicationLog log) async {
    // Confirm before marking as missed
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Missed?'),
        content: Text(
          'Mark ${log.brandName} as missed? This will notify your pharmacist.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Mark as Missed'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await _authService.updateMedicationLogStatus(
      log.id, 
      MedicationStatus.missed,
    );
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${log.brandName} marked as missed. Pharmacist notified.'),
          backgroundColor: Colors.orange,
        ),
      );
      _loadSummary();
    }
  }

  Future<void> _markAdHocAsTaken(String drugId, String brandName, String reminderId) async {
    final now = DateTime.now();
    final log = MedicationLog(
      id: 'manual_${now.millisecondsSinceEpoch}',
      reminderId: reminderId.isNotEmpty ? reminderId : 'manual',
      drugId: drugId,
      brandName: brandName,
      scheduledTime: now,
      date: DateTime(now.year, now.month, now.day),
      actualTime: now,
      status: MedicationStatus.taken,
    );
    final success = await _authService.logMedicationTaken(log);
    if (success && mounted) {
      final name = brandName.isNotEmpty ? brandName : drugId;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$name ${_t('marked as taken!')}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(_t(_getRandomQuote()), style: const TextStyle(fontSize: 13)),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
        ),
      );
      _loadSummary();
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
        title: Text(t('Rxmentor')),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          // Notification Bell
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                tooltip: t('Notifications'),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                  _loadNotificationCount();
                },
              ),
              if (_unreadNotifications > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      _unreadNotifications > 9 ? '9+' : '$_unreadNotifications',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      drawer: _buildDrawer(context, user, theme),
      body: RefreshIndicator(
        onRefresh: _loadSummary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        backgroundImage: user?.photoUrl != null
                            ? NetworkImage(user!.photoUrl!)
                            : null,
                        child: user?.photoUrl == null
                            ? Icon(
                                Icons.person,
                                size: 30,
                                color: theme.colorScheme.onPrimaryContainer,
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('Welcome back,'),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              user?.displayName ?? t('Patient'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            // OP Number Badge for patient identification
                            if (user?.opNumber != null && user!.opNumber!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF009688).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFF009688),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.badge_outlined, 
                                        size: 14, 
                                        color: Color(0xFF009688),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          'OP: ${user.opNumber}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF009688),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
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

              // Today's Summary Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t("Today's Summary"),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (_isLoadingSummary)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            IconButton(
                              icon: const Icon(Icons.refresh, size: 20),
                              onPressed: _loadSummary,
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _SummaryItem(
                            icon: Icons.check_circle,
                            value: _summary['taken'].toString(),
                            label: t('Taken'),
                            color: const Color(0xFF00C853),
                            onTap: () => _showMedicationList(
                              title: t('Taken Medications'),
                              logs: _takenLogs,
                              color: const Color(0xFF00C853),
                              icon: Icons.check_circle,
                            ),
                          ),
                          _SummaryItem(
                            icon: Icons.schedule,
                            value: _summary['pending'].toString(),
                            label: t('Pending'),
                            color: const Color(0xFFFF9100),
                            onTap: () => _showMedicationList(
                              title: t('Pending Medications'),
                              logs: _allPendingLogs,
                              color: const Color(0xFFFF9100),
                              icon: Icons.schedule,
                            ),
                          ),
                          _SummaryItem(
                            icon: Icons.cancel,
                            value: _summary['missed'].toString(),
                            label: t('Missed'),
                            color: const Color(0xFFFF5252),
                            onTap: () => _showMedicationList(
                              title: t('Missed Medications'),
                              logs: _missedLogs,
                              color: const Color(0xFFFF5252),
                              icon: Icons.cancel,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Overdue Medications (past scheduled time but still pending)
              if (_overdueLogs.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.red[400], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t('Overdue Medications'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.red[700],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  color: Colors.red.shade50,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    children: _overdueLogs.take(5).toList().asMap().entries.map((entry) {
                      final idx = entry.key;
                      final log = entry.value;
                      return Column(
                        children: [
                          if (idx > 0) Divider(height: 1, color: Colors.red.shade100),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    log.brandName.isNotEmpty ? log.brandName : log.drugId,
                                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.red[900]),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    _formatTime(log.scheduledTime),
                                    style: TextStyle(color: Colors.red[700], fontSize: 12),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      GestureDetector(
                                        onTap: () => _markAsTaken(log),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                          decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
                                          child: const Text('👍', style: TextStyle(fontSize: 16)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Upcoming Medications
              if (_pendingLogs.isNotEmpty) ...[
                Text(
                  t('Upcoming Medications'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    children: _pendingLogs.take(3).toList().asMap().entries.map((entry) {
                      final idx = entry.key;
                      final log = entry.value;
                      final drug = DrugData.getDrugById(log.drugId);
                      final genericName = drug?.genericName ?? log.drugId;
                      final title = log.brandName.isNotEmpty ? log.brandName : genericName;
                      return Column(
                        children: [
                          if (idx > 0) const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    title,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    _formatTime(log.scheduledTime),
                                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      GestureDetector(
                                        onTap: () => _markAsTaken(log),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                          decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
                                          child: const Text('👍', style: TextStyle(fontSize: 16)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],



                // My Prescriptions Section
              if (_prescriptions.isNotEmpty || _isLoadingPrescriptions) ...[
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        t('My Prescriptions'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_isLoadingPrescriptions)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.refresh, size: 20),
                        onPressed: _loadPrescriptions,
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_prescriptions.isEmpty && !_isLoadingPrescriptions)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          'No active prescriptions',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ),
                  )
                else
                  ...(_prescriptions.take(5).map((prescription) {
                    final drugId = prescription.drugId;
                    final drug = DrugData.getDrugById(drugId);
                    final curatedDrug = CuratedMedicineData.getMedicineById(drugId);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          final targetDrug = drug ?? (curatedDrug != null
                            ? DrugModel.fromCurated(curatedDrug)
                            : DrugModel(
                                id: drugId,
                                genericName: prescription.brandName.isNotEmpty ? prescription.brandName : prescription.genericName,
                                brandNames: prescription.brandName.isNotEmpty ? [prescription.brandName] : [],
                                diseases: [],
                                doseForm: 'Unknown',
                                category: 'general',
                                description: 'Custom or external medication',
                                dosage: prescription.dosage,
                                sideEffects: [],
                                precautions: [],
                              ));
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DrugDetailScreen(drug: targetDrug),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF00C853).withAlpha(30),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.receipt_long, color: Color(0xFF00C853)),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${prescription.genericName} (${prescription.brandName})',
                                          style: const TextStyle(fontWeight: FontWeight.w600),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          prescription.dosage,
                                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.timelapse, size: 14, color: Colors.grey[500]),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      'Duration: ${prescription.duration}',
                                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(Icons.person, size: 14, color: Colors.grey[500]),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      'By ${prescription.pharmacistName}',
                                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              if (prescription.instructions.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.info_outline, size: 14, color: Colors.blue[700]),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          prescription.instructions,
                                          style: TextStyle(fontSize: 11, color: Colors.blue[700]),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  })),
              ],
              
              const SizedBox(height: 24),
              // Added Medications directly on Home Page
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      t('My Added Medications'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (_isLoadingMyMedications)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.refresh, size: 20),
                      onPressed: _loadMyMedications,
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (_myMedicationsRaw.isEmpty && !_isLoadingMyMedications)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        t('No medications added yet'),
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ),
                )
              else
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Prescription-style table
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: MediaQuery.of(context).size.width - 56,
                            ),
                            child: Table(
                              border: TableBorder.all(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              defaultColumnWidth: const IntrinsicColumnWidth(),
                              columnWidths: const {
                                0: FixedColumnWidth(90),
                                1: FixedColumnWidth(52),
                                2: FixedColumnWidth(52),
                                3: FixedColumnWidth(52),
                                4: FixedColumnWidth(56),
                                5: FixedColumnWidth(52),
                              },
                              children: [
                                // Table Header
                                TableRow(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6366F1).withAlpha(25),
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(8),
                                      topRight: Radius.circular(8),
                                    ),
                                  ),
                                  children: [
                                    _buildBilingualTableHeader('Drug Name', t('Drug Name'), isTamil),
                                    _buildBilingualTableHeader('Morn\n(8-9)', t('Morn(8-9)'), isTamil),
                                    _buildBilingualTableHeader('Aft\n(12-1)', t('Aft(12-1)'), isTamil),
                                    _buildBilingualTableHeader('Eve\n(4-5)', t('Eve(4-5)'), isTamil),
                                    _buildBilingualTableHeader('Night\n(9-10)', t('Night(9-10)'), isTamil),
                                    _buildBilingualTableHeader('Action', t('Action'), isTamil),
                                  ],
                                ),
                                // Drug rows
                                ..._myMedicationsRaw.map((medMap) {
                                  final drugId = medMap['drugId'] ?? '';
                                  final brandName = medMap['brandName'] ?? '';
                                  final drug = DrugData.getDrugById(drugId);
                                  final curatedDrug = CuratedMedicineData.getMedicineById(drugId);

                                  final genericName = drug?.genericName ?? curatedDrug?.genericName ?? 'Unknown';
                                  final title = brandName.isNotEmpty ? brandName : genericName;
                                  final matchingReminders = _myReminders.where((r) => r.drugId == drugId).toList();
                                  
                                  MedicationReminder? reminder;
                                  if (matchingReminders.isNotEmpty) {
                                    // Try to find the new standard format, otherwise fallback to the most recent timestamped one
                                    reminder = matchingReminders.cast<MedicationReminder?>().firstWhere(
                                      (r) => r?.id == 'reminder_$drugId',
                                      orElse: () => matchingReminders.last,
                                    );
                                  }

                                  final hasMorning = reminder?.scheduledTimes.any((t) => t.hour >= 6 && t.hour < 12) ?? false;
                                  final hasAfternoon = reminder?.scheduledTimes.any((t) => t.hour >= 12 && t.hour < 16) ?? false;
                                  final hasEvening = reminder?.scheduledTimes.any((t) => t.hour >= 16 && t.hour < 21) ?? false;
                                  final hasNight = reminder?.scheduledTimes.any((t) => t.hour >= 21 || t.hour < 4) ?? false;

                                  final activeLog = [..._overdueLogs, ..._pendingLogs].cast<MedicationLog?>().firstWhere(
                                    (l) => l?.drugId == drugId,
                                    orElse: () => null,
                                  );

                                  return TableRow(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          final targetDrug = drug ?? (curatedDrug != null
                                            ? DrugModel.fromCurated(curatedDrug)
                                            : DrugModel(
                                                id: drugId,
                                                genericName: brandName.isNotEmpty ? brandName : 'Unknown Medication',
                                                brandNames: brandName.isNotEmpty ? [brandName] : [],
                                                diseases: [],
                                                doseForm: 'Unknown',
                                                category: 'general',
                                                description: 'Custom or external medication',
                                                dosage: '',
                                                sideEffects: [],
                                                precautions: [],
                                              ));
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => DrugDetailScreen(drug: targetDrug),
                                            ),
                                          ).then((_) {
                                            _loadMyMedications();
                                            _loadSummary();
                                          });
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(6),
                                          child: Text(
                                            title,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 11,
                                              color: theme.colorScheme.primary,
                                              decoration: TextDecoration.underline,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      _buildTickCell(hasMorning, _getTimeForSlot(reminder, 6, 12, false)),
                                      _buildTickCell(hasAfternoon, _getTimeForSlot(reminder, 12, 16, false)),
                                      _buildTickCell(hasEvening, _getTimeForSlot(reminder, 16, 21, false)),
                                      _buildTickCell(hasNight, _getTimeForSlot(reminder, 21, 4, true)),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 2),
                                        child: Center(
                                          child: GestureDetector(
                                            onTap: () => activeLog != null 
                                              ? _markAsTaken(activeLog)
                                              : _markAdHocAsTaken(drugId, title, reminder?.id ?? ''),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                              decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
                                              child: const Text('👍', style: TextStyle(fontSize: 13)),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.verified, size: 14, color: Colors.blue[700]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (isTamil)
                                    Text(
                                      t('Prescribed by Pharmacist'),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.blue[700],
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  Text(
                                    'Prescribed by Pharmacist',
                                    style: TextStyle(
                                      fontSize: isTamil ? 9 : 11,
                                      color: isTamil ? Colors.blue[400] : Colors.blue[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              
            const SizedBox(height: 32),

              const SizedBox(height: 24),
              // Help Center Card for easy access
              Card(
                elevation: 2,
                color: Colors.indigo.shade50,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _launchHelpPhone,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.headset_mic, color: Colors.indigo, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t('Call Pharmacist'),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigo.shade900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '9361761935',
                                style: TextStyle(
                                  color: Colors.indigo.shade700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.indigo.shade300),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  /// Show a bottom sheet with the list of medications for a specific status
  void _showMedicationList({
    required String title,
    required List<MedicationLog> logs,
    required Color color,
    required IconData icon,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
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
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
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
            // List of medications
            Expanded(
              child: logs.isEmpty
                  ? Center(child: Text('No medications', style: TextStyle(color: Colors.grey[600])))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: logs.length,
                      itemBuilder: (context, index) {
                        final log = logs[index];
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
                                  ? 'Taken at ${_formatTime(log.actualTime!)}'
                                  : log.status == MedicationStatus.missed
                                      ? 'Missed at ${_formatTime(log.scheduledTime)}'
                                      : 'Scheduled: ${_formatTime(log.scheduledTime)}',
                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            ),
                            trailing: Icon(
                              log.status == MedicationStatus.taken
                                  ? Icons.check_circle
                                  : log.status == MedicationStatus.missed
                                      ? Icons.cancel
                                      : Icons.schedule,
                              color: color,
                              size: 20,
                            ),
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

  Widget _buildDrawer(BuildContext context, dynamic user, ThemeData theme) {
    final langProvider = context.watch<LanguageProvider>();
    final isTamil = langProvider.isTamil;
    
    // Translation helper
    String t(String english) => isTamil ? TamilTranslations.getLabel(english) : english;
    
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
                              : 'U',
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
                  user?.displayName ?? 'User',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user?.role ?? 'patient',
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
                  icon: Icons.medication_outlined,
                  title: t('Drug Directory'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DrugDirectoryScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.alarm,
                  title: t('My Medications'),
                  onTap: () async {
                    Navigator.pop(context);
                    await Navigator.pushNamed(context, MyMedicationsScreen.route);
                    _loadSummary(); // Refresh after returning
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.note_add_outlined,
                  title: t('Log Symptoms'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, SymptomHistoryScreen.route);
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.notifications_outlined,
                  title: t('Notifications'),
                  trailing: _unreadNotifications > 0
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$_unreadNotifications',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        )
                      : null,
                  onTap: () async {
                    Navigator.pop(context);
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                    );
                    _loadNotificationCount();
                  },
                ),
                const Divider(),
                
                // Language Toggle
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.language, color: Color(0xFF3B82F6)),
                  ),
                  title: const Text('Language / மொழி'),
                  subtitle: Text(
                    langProvider.isEnglish ? 'English' : 'தமிழ்',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  trailing: Transform.scale(
                    scale: 0.7,
                    child: Switch(
                      value: langProvider.isTamil,
                      onChanged: (_) => langProvider.toggleLanguage(),
                      activeColor: Colors.white,
                      activeTrackColor: Colors.blue,
                    ),
                  ),
                  onTap: () => langProvider.toggleLanguage(),
                ),
                
                _buildDrawerItem(
                  icon: Icons.settings_outlined,
                  title: t('Settings'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, SettingsScreen.route);
                  },
                ),
                const Divider(),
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

  void _launchHelpPhone() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: '9361761935');
    try {
      await launchUrl(phoneUri);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open phone dialer'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildTimingCell(String label, bool isScheduled) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isScheduled ? Colors.black87 : Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Icon(
          isScheduled ? Icons.check_circle : Icons.cancel,
          size: 16,
          color: isScheduled ? Colors.green : Colors.grey.shade400,
        ),
      ],
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Color(0xFF6366F1),
        ),
      ),
    );
  }

  Widget _buildBilingualTableHeader(String english, String tamil, bool isTamil) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isTamil)
            Text(
              tamil,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 7,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6366F1),
                height: 1.2,
              ),
            ),
          if (isTamil) const SizedBox(height: 1),
          Text(
            english,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isTamil ? 6 : 8,
              fontWeight: FontWeight.bold,
              color: isTamil ? const Color(0xFF9CA3F5) : const Color(0xFF6366F1),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTickCell(bool isActive, [String? timeStr]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isActive ? Icons.check_circle : Icons.remove_circle_outline,
            size: 18,
            color: isActive ? Colors.green : Colors.grey.shade300,
          ),
          if (isActive && timeStr != null && timeStr.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                timeStr,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getTimeForSlot(MedicationReminder? reminder, int minHour, int maxHour, bool isNight) {
    if (reminder == null) return '';
    final times = reminder.scheduledTimes.where((t) {
      if (isNight) return t.hour >= minHour || t.hour < maxHour;
      return t.hour >= minHour && t.hour < maxHour;
    });
    if (times.isEmpty) return '';
    final t = times.first;
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final min = t.minute.toString().padLeft(2, '0');
    final ampm = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$min $ampm';
  }
}



class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );

    return Expanded(
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: content,
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(8),
              child: content,
            ),
    );
  }
}

