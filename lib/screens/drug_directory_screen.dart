import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/drug_model.dart';
import '../data/drug_data.dart';
import '../data/tamil_translations.dart';
import '../providers/language_provider.dart';
import '../utils/app_colors.dart';
import 'drug_detail_screen.dart';

/// Screen showing all drugs alphabetically - user can search and select any drug
class DrugDirectoryScreen extends StatefulWidget {
  const DrugDirectoryScreen({super.key});

  static const route = '/drug-directory';

  @override
  State<DrugDirectoryScreen> createState() => _DrugDirectoryScreenState();
}

class _DrugDirectoryScreenState extends State<DrugDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<DrugModel> _allDrugs = [];
  List<DrugModel> _filteredDrugs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDrugs();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadDrugs() {
    setState(() => _isLoading = true);
    
    // Get all drugs from the data
    final drugs = List<DrugModel>.from(DrugData.drugs);
    
    // Sort alphabetically by generic name
    drugs.sort((a, b) => a.genericName.compareTo(b.genericName));
    
    _allDrugs = drugs;
    _filteredDrugs = drugs;
    
    setState(() => _isLoading = false);
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() => _filteredDrugs = _allDrugs.where((drug) {
      final generic = drug.genericName.toLowerCase();
      final brand = drug.brandNames.join(' ').toLowerCase();
      return generic.contains(query) || brand.contains(query);
    }).toList());
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<LanguageProvider>();
    final isTamil = langProvider.isTamil;
    
    String t(String english) {
      if (!isTamil) return english;
      try {
        return TamilTranslations.getLabel(english);
      } catch (e) {
        return english;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isTamil ? 'மருந்தகப் பட்டியல்' : 'Drug Directory'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: isTamil ? 'மருந்தைத் தேடுங்கள்...' : 'Search for a medicine...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          // Drug List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredDrugs.isEmpty
                    ? Center(
                        child: Text(
                          isTamil ? 'மருந்துகள் எதுவும் காணப்படவில்லை' : 'No medicines found',
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredDrugs.length,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemBuilder: (context, index) {
                          final drug = _filteredDrugs[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              title: Text(
                                drug.genericName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    drug.brandNames.join(', '),
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 14,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      drug.doseForm,
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DrugDetailScreen(drug: drug),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
