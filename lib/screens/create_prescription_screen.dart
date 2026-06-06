import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/drug_data.dart';
import '../models/custom_drug.dart';
import '../models/drug_model.dart';
import '../models/prescription_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../models/medication_reminder.dart';

/// Screen for creating a new prescription
class CreatePrescriptionScreen extends StatefulWidget {
  const CreatePrescriptionScreen({super.key});

  @override
  State<CreatePrescriptionScreen> createState() => _CreatePrescriptionScreenState();
}

class _CreatePrescriptionScreenState extends State<CreatePrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _dosageController = TextEditingController();
  final _instructionsController = TextEditingController();
  
  List<UserModel> _patients = [];
  List<dynamic> _allDrugs = []; // Can be DrugModel or CustomDrug
  
  UserModel? _selectedPatient;
  dynamic _selectedDrug;
  String? _selectedBrand;
  String _selectedDuration = '7 days';
  String? _selectedDosage;
  
  bool _isLoading = true;
  bool _isSaving = false;

  bool _timeMorning = false;
  bool _timeAfternoon = false;
  bool _timeEvening = false;
  bool _timeNight = false;

  final List<String> _durationOptions = [
    '3 days',
    '5 days',
    '7 days',
    '10 days',
    '14 days',
    '21 days',
    '30 days',
    '60 days',
    '90 days',
    'Ongoing',
  ];

  final List<String> _dosageOptions = [
    '250 mg',
    '500 mg',
    '650 mg',
    '1000 mg',
    'Custom',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _dosageController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    // Load patients
    final allUsers = await _authService.getAllUsers();
    final patients = allUsers.where((u) => u.role == 'patient').toList();
    
    // Load drugs (static + custom)
    final customDrugs = await _authService.getCustomDrugs();
    final allDrugs = [...DrugData.drugs, ...customDrugs];
    allDrugs.sort((a, b) {
      final nameA = a is DrugModel ? a.genericName : (a as CustomDrug).genericName;
      final nameB = b is DrugModel ? b.genericName : (b as CustomDrug).genericName;
      return nameA.compareTo(nameB);
    });
    
    if (mounted) {
      setState(() {
        _patients = patients;
        _allDrugs = allDrugs;
        _isLoading = false;
      });
    }
  }

  String _getDrugGenericName(dynamic drug) {
    if (drug is DrugModel) return drug.genericName;
    if (drug is CustomDrug) return drug.genericName;
    return '';
  }

  List<String> _getDrugBrandNames(dynamic drug) {
    if (drug is DrugModel) return drug.brandNames;
    if (drug is CustomDrug) return drug.brandNames;
    return [];
  }

  String _getDrugId(dynamic drug) {
    if (drug is DrugModel) return drug.id;
    if (drug is CustomDrug) return drug.id;
    return '';
  }

  Future<void> _savePrescription() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPatient == null || _selectedDrug == null || _selectedBrand == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSaving = true);

    final pharmacist = context.read<AuthProvider>().user;
    final prescriptionId = '${pharmacist?.id}_${DateTime.now().millisecondsSinceEpoch}';

    final prescription = Prescription(
      id: prescriptionId,
      patientId: _selectedPatient!.id,
      patientName: _selectedPatient!.displayName,
      pharmacistId: pharmacist?.id ?? '',
      pharmacistName: pharmacist?.displayName ?? 'Pharmacist',
      drugId: _getDrugId(_selectedDrug),
      genericName: _getDrugGenericName(_selectedDrug),
      brandName: _selectedBrand!,
      dosage: _dosageController.text.trim(),
      instructions: _instructionsController.text.trim(),
      duration: _selectedDuration,
      createdAt: DateTime.now(),
      isActive: true,
    );

    List<TimeOfDay> scheduledTimes = [];
    if (_timeMorning) scheduledTimes.add(const TimeOfDay(hour: 8, minute: 0));
    if (_timeAfternoon) scheduledTimes.add(const TimeOfDay(hour: 12, minute: 0));
    if (_timeEvening) scheduledTimes.add(const TimeOfDay(hour: 16, minute: 0));
    if (_timeNight) scheduledTimes.add(const TimeOfDay(hour: 21, minute: 0));

    final success = await _authService.createPrescription(prescription);

    if (success && scheduledTimes.isNotEmpty) {
      final reminder = MedicationReminder(
        id: 'reminder_${_getDrugId(_selectedDrug)}',
        drugId: _getDrugId(_selectedDrug),
        brandName: _selectedBrand!,
        scheduledTimes: scheduledTimes,
        dosage: _dosageController.text.trim(),
      );
      await _authService.addPatientMedicationReminder(_selectedPatient!.id, reminder);
      await _authService.addPatientMedication(_selectedPatient!.id, _getDrugId(_selectedDrug), _selectedBrand!);
    }

    if (mounted) {
      setState(() => _isSaving = false);
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Prescription created successfully!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create prescription'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Prescription'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Patient Selection
                    const Text(
                      'Patient *',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<UserModel>(
                      value: _selectedPatient,
                      decoration: InputDecoration(
                        hintText: 'Select a patient',
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      isExpanded: true,
                      selectedItemBuilder: (BuildContext context) {
                        return _patients.map<Widget>((patient) {
                          return Text(
                            patient.displayName,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList();
                      },
                      items: _patients.map((patient) {
                        return DropdownMenuItem(
                          value: patient,
                          child: Text(
                            patient.displayName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedPatient = value),
                      validator: (value) => value == null ? 'Please select a patient' : null,
                    ),
                    const SizedBox(height: 20),

                    // Drug Selection
                    const Text(
                      'Medication *',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<dynamic>(
                      value: _selectedDrug,
                      decoration: InputDecoration(
                        hintText: 'Select a medication',
                        prefixIcon: const Icon(Icons.medication),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      isExpanded: true,
                      selectedItemBuilder: (BuildContext context) {
                        return _allDrugs.map<Widget>((drug) {
                          return Text(
                            _getDrugGenericName(drug),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList();
                      },
                      items: _allDrugs.map((drug) {
                        return DropdownMenuItem(
                          value: drug,
                          child: Text(
                            _getDrugGenericName(drug),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedDrug = value;
                          _selectedBrand = null;
                        });
                      },
                      validator: (value) => value == null ? 'Please select a medication' : null,
                    ),
                    const SizedBox(height: 20),

                    // Brand Selection
                    if (_selectedDrug != null) ...[
                      const Text(
                        'Brand *',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedBrand,
                        decoration: InputDecoration(
                          hintText: 'Select a brand',
                          prefixIcon: const Icon(Icons.local_pharmacy),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        isExpanded: true,
                        selectedItemBuilder: (BuildContext context) {
                          return _getDrugBrandNames(_selectedDrug).map<Widget>((brand) {
                            return Text(
                              brand,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              softWrap: false,
                            );
                          }).toList();
                        },
                        items: _getDrugBrandNames(_selectedDrug).map((brand) {
                          return DropdownMenuItem(
                            value: brand,
                            child: Text(
                              brand,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => _selectedBrand = value),
                        validator: (value) => value == null ? 'Please select a brand' : null,
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Timings (Table Format)
                    const Text(
                      'Timings / நேரம் *',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          CheckboxListTile(
                            title: const Text('Morning (8 to 9 AM) / காலை (8 - 9 மணி)'),
                            value: _timeMorning,
                            onChanged: (val) => setState(() => _timeMorning = val ?? false),
                          ),
                          const Divider(height: 1),
                          CheckboxListTile(
                            title: const Text('Afternoon (12 to 1 PM) / மதியம் (12 - 1 மணி)'),
                            value: _timeAfternoon,
                            onChanged: (val) => setState(() => _timeAfternoon = val ?? false),
                          ),
                          const Divider(height: 1),
                          CheckboxListTile(
                            title: const Text('Evening (4 to 5 PM) / மாலை (4 - 5 மணி)'),
                            value: _timeEvening,
                            onChanged: (val) => setState(() => _timeEvening = val ?? false),
                          ),
                          const Divider(height: 1),
                          CheckboxListTile(
                            title: const Text('Night (9 to 10 PM) / இரவு (9 - 10 மணி)'),
                            value: _timeNight,
                            onChanged: (val) => setState(() => _timeNight = val ?? false),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Dosage
                    const Text(
                      'Dosage *',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedDosage,
                      decoration: InputDecoration(
                        hintText: 'Select dosage',
                        prefixIcon: const Icon(Icons.scale),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      isExpanded: true,
                      items: _dosageOptions.map((dosage) {
                        return DropdownMenuItem(
                          value: dosage,
                          child: Text(dosage),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedDosage = value;
                          if (value != 'Custom' && value != null) {
                            _dosageController.text = value;
                          } else {
                            _dosageController.clear();
                          }
                        });
                      },
                      validator: (value) => value == null ? 'Please select dosage' : null,
                    ),
                    if (_selectedDosage == 'Custom') ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _dosageController,
                        decoration: InputDecoration(
                          hintText: 'e.g., 10 ml',
                          prefixIcon: const Icon(Icons.edit),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty ? 'Please enter custom dosage' : null,
                      ),
                    ],
                    const SizedBox(height: 20),

                    // Duration
                    const Text(
                      'Duration *',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedDuration,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.timelapse),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      isExpanded: true,
                      selectedItemBuilder: (BuildContext context) {
                        return _durationOptions.map<Widget>((duration) {
                          return Text(
                            duration,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList();
                      },
                      items: _durationOptions.map((duration) {
                        return DropdownMenuItem(
                          value: duration,
                          child: Text(
                            duration,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedDuration = value ?? '7 days'),
                    ),
                    const SizedBox(height: 20),

                    // Instructions (Optional)
                    const Text(
                      'Additional Instructions',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _instructionsController,
                      decoration: InputDecoration(
                        hintText: 'e.g., Take with food. Avoid alcohol.',
                        prefixIcon: const Icon(Icons.info_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 32),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _savePrescription,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text(
                                'Create Prescription',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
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
}
