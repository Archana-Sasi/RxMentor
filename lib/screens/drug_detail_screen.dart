import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/medication_videos.dart';
import '../data/tamil_translations.dart';
import '../models/drug_model.dart';
import '../providers/language_provider.dart';
import '../services/auth_service.dart';

/// Screen showing detailed information about a specific drug
class DrugDetailScreen extends StatefulWidget {
  const DrugDetailScreen({super.key, required this.drug});

  final DrugModel drug;

  @override
  State<DrugDetailScreen> createState() => _DrugDetailScreenState();
}

class _DrugDetailScreenState extends State<DrugDetailScreen> {
  final _authService = AuthService();
  bool _isInMyMedications = false;
  bool _isLoading = true;
  String? _selectedBrand;

  @override
  void initState() {
    super.initState();
    _checkIfInMedications();
  }

  Future<void> _checkIfInMedications() async {
    final isInMedications = await _authService.isUserTakingMedication(widget.drug.id);
    String? brand;
    if (isInMedications) {
      brand = await _authService.getUserMedicationBrand(widget.drug.id);
    }
    if (mounted) {
      setState(() {
        _isInMyMedications = isInMedications;
        _selectedBrand = brand;
        _isLoading = false;
      });
    }
  }

  Future<void> _showBrandSelectionDialog() async {
    final brands = widget.drug.brandNames;
    final langProvider = context.read<LanguageProvider>();
    final isTamil = langProvider.isTamil;
    String t(String english) => isTamil ? TamilTranslations.getLabel(english) : english;
    
    final selectedBrand = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('Select Brand')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isTamil 
                  ? '${widget.drug.genericName} ${t('are you using?')}'
                  : 'Which brand of ${widget.drug.genericName} are you using?',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ...brands.map((brand) => ListTile(
              title: Text(brand),
              leading: const Icon(Icons.medication),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              onTap: () => Navigator.pop(context, brand),
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('Cancel')),
          ),
        ],
      ),
    );

    if (selectedBrand != null) {
      await _addMedicationWithBrand(selectedBrand);
    }
  }

  Future<void> _addMedicationWithBrand(String brandName) async {
    setState(() => _isLoading = true);
    final langProvider = context.read<LanguageProvider>();
    final isTamil = langProvider.isTamil;
    String t(String english) => isTamil ? TamilTranslations.getLabel(english) : english;
    
    final success = await _authService.addMedication(widget.drug.id, brandName);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.drug.genericName} ($brandName) ${t('added to your medications')}')),
      );
      setState(() {
        _isInMyMedications = true;
        _selectedBrand = brandName;
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('Failed to add medication. Please try again.'))),
      );
    }
  }

  Future<void> _removeMedication() async {
    setState(() => _isLoading = true);
    final langProvider = context.read<LanguageProvider>();
    final isTamil = langProvider.isTamil;
    String t(String english) => isTamil ? TamilTranslations.getLabel(english) : english;
    
    final success = await _authService.removeMedication(widget.drug.id, _selectedBrand ?? '');
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.drug.genericName} ${t('removed from your medications')}')),
      );
      setState(() {
        _isInMyMedications = false;
        _selectedBrand = null;
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('Failed to remove medication. Please try again.'))),
      );
    }
  }

  Future<void> _toggleMedication() async {
    if (_isInMyMedications) {
      await _removeMedication();
    } else {
      final brands = widget.drug.brandNames;
      if (brands.isEmpty) {
        await _addMedicationWithBrand('');
      } else if (brands.length == 1) {
        await _addMedicationWithBrand(brands.first);
      } else {
        await _showBrandSelectionDialog();
      }
    }
  }

  Future<void> _launchYouTube(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Could not open video'),
            backgroundColor: Colors.red.shade400,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final drug = widget.drug;
    final langProvider = context.watch<LanguageProvider>();
    final isTamil = langProvider.isTamil;
    
    // Helper function for label translations
    String t(String english) => isTamil ? TamilTranslations.getLabel(english) : english;
    // Helper function for category translations
    String cat(String english) => isTamil ? TamilTranslations.getCategory(english) : english;
    // Helper function for disease translations
    String dis(String english) => isTamil ? TamilTranslations.getDisease(english) : english;

    return Scaffold(
      appBar: AppBar(
        title: Text(drug.genericName),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Text(
                              drug.genericName[0],
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                drug.genericName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${t('Brand Names')}: ${drug.brandNames.join(', ')}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _InfoChip(
                          icon: Icons.category,
                          label: cat(DrugModel.getCategoryDisplayName(drug.category)),
                          color: theme.colorScheme.primary,
                        ),
                        if (drug.doseForm.isNotEmpty)
                          _InfoChip(
                            icon: Icons.medication,
                            label: t(drug.doseForm),
                            color: const Color(0xFF00C853),
                          ),
                        if (drug.price != null && drug.price!.isNotEmpty)
                          _InfoChip(
                            icon: Icons.currency_rupee, // Assuming Rupee as per dataset
                            label: drug.price!,
                            color: Colors.orange,
                          ),
                      ],
                    ),
                    if (drug.manufacturer != null && drug.manufacturer!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.business, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              drug.manufacturer!,
                              style: TextStyle(
                                color: Colors.grey[800],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (drug.diseases.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: drug.diseases.map((disease) {
                          return _InfoChip(
                            icon: Icons.medical_services_outlined,
                            label: dis(DrugModel.getDiseaseDisplayName(disease)),
                            color: const Color(0xFF7C4DFF),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Description Section
            if (drug.description.isNotEmpty) ...[
              _SectionCard(
                title: t('Overview'),
                icon: Icons.info_outline,
                iconColor: const Color(0xFF2962FF),
                child: Text(
                  isTamil 
                      ? TamilTranslations.getDrugDescription(drug.id, drug.description)
                      : drug.description,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Dosage Section
            if (drug.dosage.isNotEmpty) ...[
              _SectionCard(
                title: t('Dosage'),
                icon: Icons.schedule,
                iconColor: const Color(0xFF00C853),
                child: Text(
                  isTamil 
                      ? TamilTranslations.getDrugDosage(drug.id, drug.dosage)
                      : drug.dosage,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Side Effects Section
            if (drug.sideEffects.isNotEmpty) ...[
              _SectionCard(
                title: t('Side Effects'),
                icon: Icons.warning_amber,
                iconColor: const Color(0xFFFF9100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: (isTamil 
                      ? TamilTranslations.translateSideEffectsList(drug.sideEffects)
                      : drug.sideEffects
                  ).map((effect) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                          Expanded(child: Text(effect)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Precautions Section
            if (drug.precautions.isNotEmpty) ...[
              _SectionCard(
                title: t('Precautions'),
                icon: Icons.shield_outlined,
                iconColor: const Color(0xFFFF5252),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: (isTamil 
                      ? TamilTranslations.translatePrecautionsList(drug.precautions)
                      : drug.precautions
                  ).map((precaution) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle, size: 16, color: Color(0xFFFF5252)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(precaution)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // How to Use Videos Section
            Builder(
              builder: (context) {
                final videos = MedicationVideos.getVideosForDoseForm(drug.doseForm);
                if (videos.isEmpty) return const SizedBox.shrink();
                
                return _SectionCard(
                  title: t('How to Use'),
                  icon: Icons.play_circle_outline,
                  iconColor: const Color(0xFFE91E63),
                  child: Column(
                    children: videos.map((video) {
                      return _VideoCard(
                        title: isTamil ? video['titleTamil']! : video['title']!,
                        description: isTamil ? video['descriptionTamil']! : video['description']!,
                        thumbnailUrl: video['thumbnailUrl']!,
                        onTap: () => _launchYouTube(video['youtubeUrl']!),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Add/Remove Medication Button
            SizedBox(
              width: double.infinity,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _toggleMedication,
                      icon: Icon(
                        _isInMyMedications ? Icons.remove_circle_outline : Icons.add_circle_outline,
                      ),
                      label: Text(
                        _isInMyMedications 
                            ? t('Remove from My Medications') 
                            : t('Add to My Medications'),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: _isInMyMedications 
                            ? Colors.red.shade50 
                            : theme.colorScheme.primaryContainer,
                        foregroundColor: _isInMyMedications 
                            ? Colors.red 
                            : theme.colorScheme.primary,
                      ),
                    ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width - 80,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: color,
              ),
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// Video card widget for displaying YouTube tutorial videos
class _VideoCard extends StatelessWidget {
  const _VideoCard({
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.onTap,
  });

  final String title;
  final String description;
  final String thumbnailUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            // Thumbnail with play button overlay
            Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(11),
                    bottomLeft: Radius.circular(11),
                  ),
                  child: Container(
                    width: 100,
                    height: 70,
                    color: Colors.grey.shade300,
                    child: Image.network(
                      thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.video_library, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
            // Title and description
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            // Arrow icon
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
