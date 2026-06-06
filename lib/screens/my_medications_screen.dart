import 'package:flutter/material.dart';

import '../data/drug_data.dart';
import '../models/drug_model.dart';
import '../data/curated_medicine_data.dart';
import '../models/medication_reminder.dart';
import '../services/auth_service.dart';
import 'drug_detail_screen.dart';
import 'medication_reminder_screen.dart';

/// Screen showing the user's selected medications
class MyMedicationsScreen extends StatefulWidget {
  const MyMedicationsScreen({super.key});

  static const route = '/my-medications';

  @override
  State<MyMedicationsScreen> createState() => _MyMedicationsScreenState();
}

class _MyMedicationsScreenState extends State<MyMedicationsScreen> {
  final _authService = AuthService();
  List<_MedicationWithBrand> _medications = [];
  Map<String, MedicationReminder?> _reminders = {}; // drugId -> reminder
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  Future<void> _loadMedications() async {
    setState(() => _isLoading = true);
    
    final medicationMaps = await _authService.getCurrentUserMedications();
    final allReminders = await _authService.getMedicationReminders();
    final drugs = <_MedicationWithBrand>[];
    final remindersMap = <String, MedicationReminder?>{};
    
    for (final med in medicationMaps) {
      final drugId = med['drugId'] ?? '';
      final drug = DrugData.getDrugById(drugId);
      
      if (drug != null) {
        drugs.add(_MedicationWithBrand(
          drug: drug,
          brandName: med['brandName'] ?? '',
        ));
      } else {
        // Try looking up in curated medicines
        final curatedDrug = CuratedMedicineData.getMedicineById(drugId);
        if (curatedDrug != null) {
          drugs.add(_MedicationWithBrand(
            drug: curatedDrug,
            brandName: med['brandName'] ?? '',
          ));
        } else {
          // Fallback for unknown drugs - create a temporary DrugModel
          drugs.add(_MedicationWithBrand(
            drug: DrugModel(
              id: drugId,
              genericName: med['brandName']?.isNotEmpty == true ? med['brandName']! : 'Unknown Medication',
              brandNames: [],
              diseases: [],
              doseForm: 'Unknown',
              category: 'general',
              description: 'Custom or external medication',
              dosage: '',
              sideEffects: [],
              precautions: [],
            ),
            brandName: med['brandName'] ?? '',
          ));
        }
      }
      
      // Find reminder for this drug
      remindersMap[drugId] = allReminders.cast<MedicationReminder?>().firstWhere(
        (r) => r?.drugId == drugId,
        orElse: () => null,
      );
    }
    
    if (mounted) {
      setState(() {
        _medications = drugs;
        _reminders = remindersMap;
        _isLoading = false;
      });
    }
  }

  Future<void> _removeMedication(_MedicationWithBrand med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final genericName = med.drug is DrugModel ? (med.drug as DrugModel).genericName : (med.drug as CuratedMedicine).genericName;
        return AlertDialog(
          title: const Text('Remove Medication'),
          content: Text('Are you sure you want to remove $genericName${med.brandName.isNotEmpty ? ' (${med.brandName})' : ''} from your medications?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final id = med.drug is DrugModel ? (med.drug as DrugModel).id : (med.drug as CuratedMedicine).id;
      final genericName = med.drug is DrugModel ? (med.drug as DrugModel).genericName : (med.drug as CuratedMedicine).genericName;

      final success = await _authService.removeMedication(id, med.brandName);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$genericName removed from your medications')),
        );
        _loadMedications();
      }
    }
  }



  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(value),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'bronchodilator':
        return const Color(0xFF2196F3);
      case 'corticosteroid':
        return const Color(0xFFFF9100);
      case 'anticholinergic':
        return const Color(0xFF00BFA6);
      case 'leukotriene_modifier':
        return const Color(0xFF7C4DFF);
      case 'antihistamine':
        return const Color(0xFFE91E63);
      case 'mucolytic':
        return const Color(0xFF00C853);
      case 'combination':
        return const Color(0xFF3D5AFE);
      case 'antibiotic':
        return const Color(0xFFFF5252);
      case 'antifibrotic':
        return const Color(0xFF795548);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Medications'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMedications,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _medications.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.medication_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No medications added yet',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Browse the Drug Directory and add medications you are currently taking.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.search),
                          label: const Text('Browse Drugs'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _medications.length,
                  itemBuilder: (context, index) {
                    final med = _medications[index];
                    final drug = med.drug;
                    final category = drug is DrugModel ? drug.category : (drug as CuratedMedicine).category;
                    final categoryColor = _getCategoryColor(category);
                    final reminder = _reminders[_getId(drug)];
                    final hasReminder = reminder != null;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            if (drug is DrugModel) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DrugDetailScreen(drug: drug),
                                ),
                              ).then((_) => _loadMedications());
                            } else if (drug is CuratedMedicine) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DrugDetailScreen(
                                    drug: DrugModel.fromCurated(drug),
                                  ),
                                ),
                              ).then((_) => _loadMedications());
                            }
                          },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Drug icon
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: categoryColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        _getGenericName(drug)[0],
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: categoryColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Drug info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _getGenericName(drug),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        // Show selected brand
                                        if (med.brandName.isNotEmpty)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            margin: const EdgeInsets.only(bottom: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.green.shade50,
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: Colors.green.shade200),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.check_circle, size: 12, color: Colors.green[700]),
                                                const SizedBox(width: 4),
                                                Flexible(
                                                  child: Text(
                                                    med.brandName,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.green[700],
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        else
                                          Text(
                                            _getBrandNames(drug),
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        // Category chip
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: categoryColor.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            _getCategoryDisplayName(drug),
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                              color: categoryColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Delete button
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                    onPressed: () => _removeMedication(med),
                                    constraints: const BoxConstraints(),
                                    padding: EdgeInsets.zero,
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              // Reminder section
                              Row(
                                children: [
                                  Icon(
                                    hasReminder ? Icons.alarm_on : Icons.alarm_off,
                                    size: 20,
                                    color: hasReminder ? Colors.blue : Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: hasReminder
                                        ? Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                // Table format for timings
                                                Container(
                                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey.shade50,
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(color: Colors.grey.shade200),
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                    children: [
                                                      _buildTimingCell('Morn\n(8-9)', reminder.scheduledTimes.any((t) => t.hour >= 6 && t.hour < 12), _getTimeForSlot(reminder, 6, 12, false)),
                                                      _buildTimingCell('Aft\n(12-1)', reminder.scheduledTimes.any((t) => t.hour >= 12 && t.hour < 16), _getTimeForSlot(reminder, 12, 16, false)),
                                                      _buildTimingCell('Eve\n(4-5)', reminder.scheduledTimes.any((t) => t.hour >= 16 && t.hour < 19), _getTimeForSlot(reminder, 16, 19, false)),
                                                      _buildTimingCell('Night\n(9-10)', reminder.scheduledTimes.any((t) => t.hour >= 19 || t.hour < 4), _getTimeForSlot(reminder, 19, 4, true)),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                              Text(
                                                '${reminder.dosage} • ${reminder.getFormattedDays()}',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          )
                                        : Text(
                                            'No reminder set',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                  ),
                                  if (hasReminder)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.verified, size: 12, color: Colors.blue[700]),
                                          const SizedBox(width: 4),
                                          Text(
                                            'By Pharmacist',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.blue[700],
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
                    );
                  },
                ),
    );
  }

  Widget _buildTimingCell(String label, bool isScheduled, [String? timeStr]) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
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
        if (isScheduled && timeStr != null && timeStr.isNotEmpty)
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
    );
  }

  String _getTimeForSlot(MedicationReminder? reminder, int minHour, int maxHour, bool isNight) {
    if (reminder == null) return '';
    final times = reminder.scheduledTimes.where((t) {
      if (isNight) return t.hour >= 19 || t.hour < 4;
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

/// Helper class to hold medication with its selected brand
class _MedicationWithBrand {
  const _MedicationWithBrand({
    required this.drug,
    required this.brandName,
  });

  final dynamic drug; // Can be DrugModel or CuratedMedicine
  final String brandName;
}

  String _getGenericName(dynamic drug) {
    if (drug is DrugModel) return drug.genericName;
    if (drug is CuratedMedicine) return drug.genericName;
    return '';
  }

  String _getBrandNames(dynamic drug) {
    if (drug is DrugModel) return drug.brandNames.join(', ');
    if (drug is CuratedMedicine) return drug.manufacturer; // Using manufacturer instead as brand is the main title
    return '';
  }

  String _getCategoryDisplayName(dynamic drug) {
    if (drug is DrugModel) return DrugModel.getCategoryDisplayName(drug.category);
    if (drug is CuratedMedicine) return drug.category;
    return '';
  }

  String _getId(dynamic drug) {
    if (drug is DrugModel) return drug.id;
    if (drug is CuratedMedicine) return drug.id;
    return '';
  }

