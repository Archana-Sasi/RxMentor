import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/drug_data.dart';
import '../data/tamil_translations.dart';
import '../models/custom_drug.dart';
import '../models/drug_model.dart';
import '../providers/language_provider.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import 'add_drug_screen.dart';
import 'disease_drug_list_screen.dart';
import 'drug_detail_screen.dart';
// import 'medicine_search_screen.dart'; // Unused now

/// Drug Inventory Screen for Pharmacists to view all medications
class DrugInventoryScreen extends StatefulWidget {
  const DrugInventoryScreen({super.key});

  @override
  State<DrugInventoryScreen> createState() => _DrugInventoryScreenState();
}

class _DrugInventoryScreenState extends State<DrugInventoryScreen> {
  // Map strings to IconData
  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'air': return Icons.air;
      case 'smoke_free': return Icons.smoke_free; // COPD
      case 'healing': return Icons.healing; // Bronchitis
      case 'grass': return Icons.grass; // Allergy
      case 'blur_on': return Icons.blur_on; // ILD
      case 'coronavirus': return Icons.coronavirus; // Pneumonia
      default: return Icons.local_hospital;
    }
  }

  // Map disease IDs to colors for a nice UI
  Color _getDiseaseColor(String id) {
    switch (id) {
      case 'asthma': return Colors.blue.shade100;
      case 'copd': return Colors.orange.shade100;
      case 'bronchitis': return Colors.teal.shade100;
      case 'allergic_rhinitis': return Colors.green.shade100;
      case 'ild': return Colors.purple.shade100;
      case 'pneumonia': return Colors.red.shade100;
      default: return Colors.blueGrey.shade100;
    }
  }
  
  Color _getDiseaseIconColor(String id) {
    switch (id) {
      case 'asthma': return Colors.blue.shade700;
      case 'copd': return Colors.orange.shade700;
      case 'bronchitis': return Colors.teal.shade700;
      case 'allergic_rhinitis': return Colors.green.shade700;
      case 'ild': return Colors.purple.shade700;
      case 'pneumonia': return Colors.red.shade700;
      default: return Colors.blueGrey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<LanguageProvider>();
    final isTamil = langProvider.isTamil;
    String t(String english) => isTamil ? TamilTranslations.getLabel(english) : english;
    
    final diseases = DrugData.diseases;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('Drug Inventory')),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              t('Select a condition to view medicines'),
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 columns
                childAspectRatio: 0.9, // Compact cards
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: diseases.length,
              itemBuilder: (context, index) {
                final disease = diseases[index];
                final id = disease['id'] as String;
                final name = disease['name'] as String;
                final desc = disease['description'] as String;
                final iconName = disease['icon'] as String;

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DiseaseDrugListScreen(
                            diseaseId: id,
                            diseaseName: name,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            _getDiseaseColor(id).withOpacity(0.3),
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _getDiseaseColor(id),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _getIcon(iconName),
                              size: 28,
                              color: _getDiseaseIconColor(id),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            desc,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                              height: 1.1,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddDrugScreen()),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        tooltip: 'Add Drug',
        child: const Icon(Icons.add),
      ),
    );
  }
}
