import '../models/drug_model.dart';

/// Repository of medications organized by disease/condition
class DrugData {
  /// All diseases/conditions covered in the app
  static const List<Map<String, dynamic>> diseases = [
    // Respiratory
    {'id': 'asthma', 'name': 'Asthma', 'icon': 'air', 'description': 'Chronic inflammatory disease of the airways'},
    {'id': 'copd', 'name': 'COPD', 'icon': 'smoke_free', 'description': 'Chronic Obstructive Pulmonary Disease'},
    {'id': 'bronchitis', 'name': 'Bronchitis', 'icon': 'healing', 'description': 'Inflammation of the bronchial tubes'},
    {'id': 'allergic_rhinitis', 'name': 'Allergic Rhinitis', 'icon': 'grass', 'description': 'Allergic inflammation of nasal airways'},
    {'id': 'ild', 'name': 'Interstitial Lung Disease', 'icon': 'blur_on', 'description': 'Lung tissue scarring disorders'},
    {'id': 'pneumonia', 'name': 'Pneumonia', 'icon': 'coronavirus', 'description': 'Lung infection'},
  ];

  /// Get drugs filtered by disease
  static List<DrugModel> getDrugsByDisease(String diseaseId) {
    return drugs.where((drug) => drug.diseases.contains(diseaseId)).toList()
      ..sort((a, b) => a.genericName.compareTo(b.genericName));
  }

  /// Search drugs by name
  static List<DrugModel> searchDrugs(String query, {String? diseaseId}) {
    final lowerQuery = query.toLowerCase();
    var results = drugs.where((drug) {
      final matchesName = drug.genericName.toLowerCase().contains(lowerQuery) ||
          drug.brandNames.any((b) => b.toLowerCase().contains(lowerQuery));
      if (diseaseId != null) {
        return matchesName && drug.diseases.contains(diseaseId);
      }
      return matchesName;
    }).toList();
    results.sort((a, b) => a.genericName.compareTo(b.genericName));
    return results;
  }

  /// Get a drug by its ID
  static DrugModel? getDrugById(String id) {
    try {
      return drugs.firstWhere((drug) => drug.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Complete list of medications (generic + brand names)
  static const List<DrugModel> drugs = [
    // === BRONCHODILATORS ===
    DrugModel(
      id: 'salbutamol',
      genericName: 'Salbutamol',
      brandNames: ['Asthalin', 'Ventolin', 'Proventil', 'Salbutamol Inhaler', 'Salbair', 'Derihaler'],
      diseases: ['asthma', 'copd', 'bronchitis'],
      doseForm: 'Inhaler / Nebulizer / Tablet',
      category: 'bronchodilator',
      description:
          'A short-acting beta-2 agonist (SABA) that relaxes airway muscles for quick relief of breathing difficulties.',
      dosage:
          'Inhaler: 1-2 puffs every 4-6 hours as needed. Nebulizer: 2.5mg every 4-6 hours. Tablet: 2-4mg 3-4 times daily.',
      sideEffects: [
        'Tremor',
        'Headache',
        'Palpitations',
        'Muscle cramps',
        'Nervousness'
      ],
      precautions: [
        'Use with caution in heart disease',
        'Monitor potassium levels',
        'Avoid overuse - seek medical help if needing more than 8 puffs/day'
      ],
    ),
    DrugModel(
      id: 'formoterol',
      genericName: 'Formoterol',
      brandNames: ['Foradil', 'Oxis', 'Perforomist', 'Formoterol Inhaler', 'Formonide'],
      diseases: ['asthma', 'copd'],
      doseForm: 'Inhaler / Nebulizer',
      category: 'bronchodilator',
      description:
          'A long-acting beta-2 agonist (LABA) providing 12-hour bronchodilation for maintenance therapy.',
      dosage:
          'Inhaler: 12mcg twice daily. Should not be used for acute symptoms.',
      sideEffects: [
        'Tremor',
        'Headache',
        'Palpitations',
        'Throat irritation'
      ],
      precautions: [
        'Never use as monotherapy in asthma',
        'Always use with inhaled corticosteroid',
        'Not for acute bronchospasm'
      ],
    ),
    DrugModel(
      id: 'salmeterol',
      genericName: 'Salmeterol',
      brandNames: ['Serevent', 'Salmeter', 'Salmeterol Inhaler'],
      diseases: ['asthma', 'copd'],
      doseForm: 'Inhaler',
      category: 'bronchodilator',
      description:
          'A long-acting beta-2 agonist (LABA) for twice-daily maintenance treatment.',
      dosage: '50mcg twice daily, approximately 12 hours apart.',
      sideEffects: ['Headache', 'Tremor', 'Palpitations', 'Muscle cramps'],
      precautions: [
        'Must be used with inhaled corticosteroid in asthma',
        'Not for acute relief',
        'May mask worsening asthma'
      ],
    ),
    DrugModel(
      id: 'theophylline',
      genericName: 'Theophylline',
      brandNames: ['Theo-Dur', 'Uniphyl', 'Deriphyllin', 'Theobid', 'Unicontin'],
      diseases: ['asthma', 'copd'],
      doseForm: 'Tablet / Syrup',
      category: 'bronchodilator',
      description:
          'A methylxanthine bronchodilator that relaxes airway muscles and has mild anti-inflammatory effects.',
      dosage:
          'Initial: 300mg/day in divided doses. Maintenance: 400-600mg/day based on blood levels.',
      sideEffects: [
        'Nausea',
        'Headache',
        'Insomnia',
        'Tremor',
        'Seizures (at high levels)'
      ],
      precautions: [
        'Narrow therapeutic window - requires blood level monitoring',
        'Many drug interactions',
        'Avoid in liver disease'
      ],
    ),

    // === ANTICHOLINERGICS ===
    DrugModel(
      id: 'ipratropium',
      genericName: 'Ipratropium Bromide',
      brandNames: ['Atrovent', 'Ipravent', 'Iprasal', 'Tropium'],
      diseases: ['copd', 'asthma', 'bronchitis'],
      doseForm: 'Inhaler / Nebulizer',
      category: 'anticholinergic',
      description:
          'A short-acting anticholinergic that blocks muscarinic receptors to relax airway muscles.',
      dosage:
          'Inhaler: 2 puffs 4 times daily. Nebulizer: 500mcg 3-4 times daily.',
      sideEffects: [
        'Dry mouth',
        'Bitter taste',
        'Headache',
        'Urinary retention'
      ],
      precautions: [
        'Use with caution in glaucoma',
        'Avoid contact with eyes',
        'Caution in prostate enlargement'
      ],
    ),
    DrugModel(
      id: 'tiotropium',
      genericName: 'Tiotropium',
      brandNames: ['Spiriva', 'Tiova', 'Tiotropium Inhaler', 'Breva'],
      diseases: ['copd', 'asthma'],
      doseForm: 'Inhaler',
      category: 'anticholinergic',
      description:
          'A long-acting anticholinergic bronchodilator providing 24-hour effect with once-daily dosing.',
      dosage: '18mcg once daily via HandiHaler or 2.5mcg via Respimat.',
      sideEffects: [
        'Dry mouth',
        'Constipation',
        'Urinary retention',
        'Blurred vision'
      ],
      precautions: [
        'Contraindicated in narrow-angle glaucoma',
        'Caution in prostatic hyperplasia',
        'Not for acute bronchospasm'
      ],
    ),

    // === CORTICOSTEROIDS ===
    DrugModel(
      id: 'budesonide',
      genericName: 'Budesonide',
      brandNames: ['Pulmicort', 'Budecort', 'Rhinocort', 'Budesal', 'Vent Bude'],
      diseases: ['asthma', 'copd', 'allergic_rhinitis'],
      doseForm: 'Inhaler / Nebulizer / Nasal Spray',
      category: 'corticosteroid',
      description:
          'An inhaled corticosteroid that reduces airway inflammation for long-term asthma control.',
      dosage:
          'Inhaler: 200-400mcg twice daily. Nebulizer: 0.5-1mg twice daily. Adjust based on severity.',
      sideEffects: [
        'Oral thrush',
        'Hoarseness',
        'Cough',
        'Growth suppression in children'
      ],
      precautions: [
        'Rinse mouth after use to prevent thrush',
        'Not for acute bronchospasm',
        'May suppress HPA axis at high doses'
      ],
    ),
    DrugModel(
      id: 'fluticasone',
      genericName: 'Fluticasone',
      brandNames: ['Flovent', 'Flonase', 'Flixotide', 'Flohale', 'Fluticone', 'Fluticasone Nasal Spray'],
      diseases: ['asthma', 'copd', 'allergic_rhinitis'],
      doseForm: 'Inhaler / Nasal Spray',
      category: 'corticosteroid',
      description:
          'A potent inhaled corticosteroid for airway inflammation and allergic rhinitis.',
      dosage:
          'Inhaler: 100-500mcg twice daily based on severity. Nasal: 1-2 sprays per nostril daily.',
      sideEffects: [
        'Oral candidiasis',
        'Dysphonia',
        'Pharyngitis',
        'Nasal irritation'
      ],
      precautions: [
        'Rinse mouth after inhalation',
        'Monitor growth in children',
        'Increased risk of pneumonia in COPD'
      ],
    ),
    DrugModel(
      id: 'beclomethasone',
      genericName: 'Beclomethasone',
      brandNames: ['Qvar', 'Beconase', 'Beclate', 'Aerocort', 'Beclomed'],
      diseases: ['asthma', 'allergic_rhinitis'],
      doseForm: 'Inhaler / Nasal Spray',
      category: 'corticosteroid',
      description:
          'An inhaled corticosteroid that provides anti-inflammatory effects in the airways.',
      dosage:
          'Inhaler: 100-400mcg twice daily. Nasal: 1-2 sprays per nostril twice daily.',
      sideEffects: ['Throat irritation', 'Oral thrush', 'Hoarseness', 'Cough'],
      precautions: [
        'Use spacer device when possible',
        'Rinse mouth after use',
        'Regular use required for effect'
      ],
    ),
    DrugModel(
      id: 'prednisone',
      genericName: 'Prednisone',
      brandNames: ['Deltasone', 'Omnacortil', 'Rayos', 'Wysolone', 'Predone'],
      diseases: ['asthma', 'copd', 'ild'],
      doseForm: 'Tablet',
      category: 'corticosteroid',
      description:
          'An oral corticosteroid for acute exacerbations and severe inflammatory conditions.',
      dosage:
          'Acute: 40-60mg daily for 5-7 days. Chronic: Lowest effective dose with tapering.',
      sideEffects: [
        'Weight gain',
        'Mood changes',
        'Hyperglycemia',
        'Osteoporosis',
        'Immunosuppression'
      ],
      precautions: [
        'Taper gradually - do not stop abruptly',
        'Monitor blood sugar',
        'Consider bone protection for long-term use'
      ],
    ),

    // === LEUKOTRIENE MODIFIERS ===
    DrugModel(
      id: 'montelukast',
      genericName: 'Montelukast',
      brandNames: ['Singulair', 'Montair', 'Montek', 'Montelast', 'Romilast', 'Odimont'],
      diseases: ['asthma', 'allergic_rhinitis'],
      doseForm: 'Tablet / Chewable',
      category: 'leukotriene_modifier',
      description:
          'A leukotriene receptor antagonist that blocks inflammatory mediators in asthma and allergies.',
      dosage:
          'Adults: 10mg once daily at bedtime. Children 6-14: 5mg chewable. Children 2-5: 4mg.',
      sideEffects: ['Headache', 'Abdominal pain', 'Mood changes', 'Fatigue'],
      precautions: [
        'Monitor for neuropsychiatric symptoms',
        'Not for acute asthma attacks',
        'Continue during acute episodes'
      ],
    ),
    DrugModel(
      id: 'zafirlukast',
      genericName: 'Zafirlukast',
      brandNames: ['Accolate'],
      diseases: ['asthma'],
      doseForm: 'Tablet',
      category: 'leukotriene_modifier',
      description:
          'A leukotriene receptor antagonist for chronic asthma management.',
      dosage: '20mg twice daily, at least 1 hour before or 2 hours after meals.',
      sideEffects: ['Headache', 'Nausea', 'Liver enzyme elevation', 'Infection'],
      precautions: [
        'Take on empty stomach',
        'Monitor liver function',
        'Drug interactions with warfarin'
      ],
    ),

    // === ANTIHISTAMINES ===
    DrugModel(
      id: 'cetirizine',
      genericName: 'Cetirizine',
      brandNames: ['Zyrtec', 'Cetzine', 'Alerid', 'Okacet', 'CTZ', 'Incid'],
      diseases: ['allergic_rhinitis', 'asthma'],
      doseForm: 'Tablet / Syrup',
      category: 'antihistamine',
      description:
          'A second-generation antihistamine that blocks histamine H1 receptors with minimal sedation.',
      dosage: 'Adults: 10mg once daily. Children 2-5: 2.5mg once or twice daily.',
      sideEffects: ['Drowsiness', 'Dry mouth', 'Fatigue', 'Headache'],
      precautions: [
        'May cause drowsiness in some patients',
        'Reduce dose in kidney impairment',
        'Avoid alcohol'
      ],
    ),
    DrugModel(
      id: 'fexofenadine',
      genericName: 'Fexofenadine',
      brandNames: ['Allegra', 'Fexova', 'Telfast', 'Fexofen', 'Altiva'],
      diseases: ['allergic_rhinitis'],
      doseForm: 'Tablet',
      category: 'antihistamine',
      description:
          'A non-sedating second-generation antihistamine for allergic conditions.',
      dosage: 'Adults: 120-180mg once daily. Children 6-11: 30mg twice daily.',
      sideEffects: ['Headache', 'Nausea', 'Dizziness', 'Back pain'],
      precautions: [
        'Avoid fruit juices (reduce absorption)',
        'No significant drowsiness',
        'Safe in elderly'
      ],
    ),
    
    DrugModel(
      id: 'loratadine',
      genericName: 'Loratadine',
      brandNames: ['Claritin', 'Lorfast', 'Alavert', 'Loratin', 'Loridin'],
      diseases: ['allergic_rhinitis'],
      doseForm: 'Tablet / Syrup',
      category: 'antihistamine',
      description:
          'A long-acting non-sedating antihistamine for allergic rhinitis symptoms.',
      dosage: 'Adults and children over 6: 10mg once daily. Children 2-5: 5mg daily.',
      sideEffects: ['Headache', 'Fatigue', 'Dry mouth', 'Nervousness'],
      precautions: [
        'Generally non-sedating',
        'Reduce dose in liver impairment',
        'Once daily dosing'
      ],
    ),

    // === MUCOLYTICS ===
    DrugModel(
      id: 'acetylcysteine',
      genericName: 'Acetylcysteine',
      brandNames: ['Mucomyst', 'Mucobron', 'NAC', 'Mucinac', 'ACC', 'Fluimucil'],
      diseases: ['bronchitis', 'copd', 'pneumonia'],
      doseForm: 'Tablet / Syrup / Nebulizer',
      category: 'mucolytic',
      description:
          'A mucolytic agent that breaks down mucus and has antioxidant properties.',
      dosage:
          'Oral: 200mg 3 times daily or 600mg once daily. Nebulizer: 3-5ml of 20% solution.',
      sideEffects: [
        'Nausea',
        'Vomiting',
        'Diarrhea',
        'Bronchospasm (nebulizer)'
      ],
      precautions: [
        'May cause bronchospasm when nebulized',
        'Use with bronchodilator',
        'Unpleasant sulfur smell'
      ],
    ),
    DrugModel(
      id: 'ambroxol',
      genericName: 'Ambroxol',
      brandNames: ['Mucosolvan', 'Ambrodil', 'Mucorid', 'Ambrolite', 'Mucolite', 'Halixol'],
      diseases: ['bronchitis', 'copd', 'pneumonia'],
      doseForm: 'Tablet / Syrup',
      category: 'mucolytic',
      description:
          'A mucoactive agent that promotes mucus clearance and has anti-inflammatory effects.',
      dosage:
          'Adults: 30mg 2-3 times daily. Children: 15mg 2-3 times daily. Reduce after 14 days.',
      sideEffects: ['Nausea', 'Diarrhea', 'Skin rash', 'Allergic reactions'],
      precautions: [
        'Rare severe skin reactions reported',
        'Take with food to reduce GI upset',
        'Drink plenty of fluids'
      ],
    ),

    // === COMBINATION THERAPIES ===
    DrugModel(
      id: 'fluticasone_salmeterol',
      genericName: 'Fluticasone/Salmeterol',
      brandNames: ['Advair', 'Seretide', 'Seroflo', 'Salmecort'],
      diseases: ['asthma', 'copd'],
      doseForm: 'Inhaler',
      category: 'combination',
      description:
          'A combination of inhaled corticosteroid and LABA for maintenance therapy.',
      dosage:
          'Asthma: 100/50 to 500/50mcg twice daily based on severity. COPD: 250/50mcg twice daily.',
      sideEffects: [
        'Oral thrush',
        'Hoarseness',
        'Headache',
        'Increased pneumonia risk'
      ],
      precautions: [
        'Not for acute bronchospasm',
        'Rinse mouth after use',
        'Step down to lowest effective dose'
      ],
    ),
    DrugModel(
      id: 'budesonide_formoterol',
      genericName: 'Budesonide/Formoterol',
      brandNames: ['Symbicort', 'Budamate', 'Foracort', 'Budafor', 'Combihale FB'],
      diseases: ['asthma', 'copd'],
      doseForm: 'Inhaler',
      category: 'combination',
      description:
          'An ICS-LABA combination that can be used for both maintenance and reliever therapy (MART).',
      dosage:
          'Maintenance: 1-2 puffs twice daily. MART: 1 puff as needed plus maintenance.',
      sideEffects: ['Oral candidiasis', 'Tremor', 'Palpitations', 'Headache'],
      precautions: [
        'Can be used as reliever in MART approach',
        'Maximum 8 puffs per day',
        'Rinse mouth after use'
      ],
    ),

    // === ANTIBIOTICS ===
    DrugModel(
      id: 'azithromycin',
      genericName: 'Azithromycin',
      brandNames: ['Zithromax', 'Azithral', 'Azee', 'Azicip', 'Azifast', 'Azithromycin 500'],
      diseases: ['pneumonia', 'bronchitis', 'copd'],
      doseForm: 'Tablet / Syrup',
      category: 'antibiotic',
      description:
          'A macrolide antibiotic with anti-inflammatory properties, used for respiratory infections.',
      dosage:
          'Standard: 500mg day 1, then 250mg days 2-5. Pneumonia: 500mg daily for 7-10 days.',
      sideEffects: [
        'Nausea',
        'Diarrhea',
        'Abdominal pain',
        'QT prolongation'
      ],
      precautions: [
        'Check for drug interactions',
        'Caution in liver disease',
        'Monitor for QT prolongation'
      ],
    ),
    DrugModel(
      id: 'amoxicillin_clavulanate',
      genericName: 'Amoxicillin-Clavulanate',
      brandNames: ['Augmentin', 'Clavam', 'Moxikind-CV', 'Amoxyclav', 'Megamox'],
      diseases: ['pneumonia', 'bronchitis'],
      doseForm: 'Tablet / Syrup',
      category: 'antibiotic',
      description:
          'A beta-lactam antibiotic combination for bacterial respiratory infections.',
      dosage:
          'Adults: 625mg 3 times daily or 1g twice daily. Duration: 5-10 days based on infection.',
      sideEffects: ['Diarrhea', 'Nausea', 'Skin rash', 'Liver enzyme elevation'],
      precautions: [
        'Take with food to reduce GI upset',
        'Check for penicillin allergy',
        'Monitor for C. difficile'
      ],
    ),
    DrugModel(
      id: 'amoxicillin',
      genericName: 'Amoxicillin',
      brandNames: ['Amoxil', 'Mox', 'Novamox', 'Wymox', 'Amoxil DT', 'Cipmox'],
      diseases: ['pneumonia', 'bacterial_infection'],
      doseForm: 'Capsule / Syrup',
      category: 'antibiotic',
      description: 'A penicillin-type antibiotic for various bacterial infections.',
      dosage: '250-500mg every 8 hours for 7-10 days.',
      sideEffects: ['Diarrhea', 'Nausea', 'Rash', 'Allergic reactions'],
      precautions: ['Check for penicillin allergy', 'Complete the full course'],
    ),
    DrugModel(
      id: 'ciprofloxacin',
      genericName: 'Ciprofloxacin',
      brandNames: ['Cipro', 'Ciplox', 'Cifran', 'Ciprobid', 'Ciprolet'],
      diseases: ['pneumonia', 'bacterial_infection'],
      doseForm: 'Tablet / Eye drops',
      category: 'antibiotic',
      description: 'A fluoroquinolone antibiotic for UTIs and other infections.',
      dosage: '250-750mg twice daily for 7-14 days.',
      sideEffects: ['Nausea', 'Diarrhea', 'Tendon problems', 'Photosensitivity'],
      precautions: ['Avoid in children', 'Risk of tendon rupture', 'Avoid dairy products'],
    ),

    // === ANTIFIBROTICS (for ILD) ===
    DrugModel(
      id: 'pirfenidone',
      genericName: 'Pirfenidone',
      brandNames: ['Esbriet', 'Pirfenex', 'Pirespa'],
      diseases: ['ild'],
      doseForm: 'Tablet',
      category: 'antifibrotic',
      description:
          'An antifibrotic agent that slows progression of idiopathic pulmonary fibrosis (IPF).',
      dosage:
          'Initial: 267mg 3 times daily. Titrate over 2 weeks to 801mg 3 times daily.',
      sideEffects: [
        'Nausea',
        'Rash',
        'Photosensitivity',
        'Fatigue',
        'Liver enzyme elevation'
      ],
      precautions: [
        'Avoid sun exposure',
        'Take with food',
        'Regular liver function monitoring',
        'Dose adjust for side effects'
      ],
    ),
    DrugModel(
      id: 'nintedanib',
      genericName: 'Nintedanib',
      brandNames: ['Ofev', 'Cyendiv', 'Nintedanib Capsule'],
      diseases: ['ild'],
      doseForm: 'Capsule',
      category: 'antifibrotic',
      description:
          'A tyrosine kinase inhibitor that slows the decline of lung function in ILD.',
      dosage: '150mg twice daily with food, approximately 12 hours apart.',
      sideEffects: ['Diarrhea', 'Nausea', 'Liver enzyme elevation', 'Weight loss'],
      precautions: [
        'Manage diarrhea proactively',
        'Monitor liver function',
        'Avoid in pregnancy',
        'Take with food'
      ],
    ),
    


    // === EXPANDED ANTIBIOTICS ===
    DrugModel(
      id: 'levofloxacin',
      genericName: 'Levofloxacin',
      brandNames: ['Levoquin', 'Glevo', 'Levomac', 'Loxof', 'Levoday'],
      diseases: ['pneumonia', 'bronchitis', 'copd'],
      doseForm: 'Tablet / Injection',
      category: 'antibiotic',
      description: 'A fluoroquinolone antibiotic used for bacterial respiratory infections.',
      dosage: '500-750mg once daily for 5-14 days depending on infection.',
      sideEffects: ['Nausea', 'Diarrhea', 'Headache', 'Insomnia', 'Tendonitis'],
      precautions: ['Avoid in children', 'Risk of tendon rupture', 'Monitor blood sugar'],
    ),
    DrugModel(
      id: 'moxifloxacin',
      genericName: 'Moxifloxacin',
      brandNames: ['Avelox', 'Moxif', 'Moxicip', 'Moxiblu', 'Mahaflox'],
      diseases: ['pneumonia', 'bronchitis', 'copd'],
      doseForm: 'Tablet',
      category: 'antibiotic',
      description: 'A fluoroquinolone antibiotic effective against many respiratory pathogens.',
      dosage: '400mg once daily for 5-10 days.',
      sideEffects: ['Nausea', 'Diarrhea', 'Dizziness', 'QT prolongation'],
      precautions: ['Monitor heart rhythm', 'Avoid in liver failure', 'Tendon rupture risk'],
    ),
    DrugModel(
      id: 'doxycycline',
      genericName: 'Doxycycline',
      brandNames: ['Doxy-1', 'Microdox', 'Doxypal', 'Doxybond', 'Cadoxy'],
      diseases: ['pneumonia', 'bronchitis', 'copd'],
      doseForm: 'Tablet / Capsule',
      category: 'antibiotic',
      description: 'A tetracycline antibiotic used for various respiratory infections and exacerbations.',
      dosage: '100mg twice daily on day 1, then 100mg daily.',
      sideEffects: ['Nausea', 'Sensitivity to sunlight', 'Tooth discoloration (children)', 'Esophagitis'],
      precautions: ['Take with plenty of water', 'Stay upright for 30 mins', 'Avoid in pregnancy'],
    ),
    DrugModel(
      id: 'clarithromycin',
      genericName: 'Clarithromycin',
      brandNames: ['Biaxin', 'Claribid', 'Crixan', 'Clarigard', 'Synclar'],
      diseases: ['pneumonia', 'bronchitis'],
      doseForm: 'Tablet',
      category: 'antibiotic',
      description: 'A macrolide antibiotic used for respiratory tract infections.',
      dosage: '250-500mg twice daily for 7-14 days.',
      sideEffects: ['Metallic taste', 'Nausea', 'Diarrhea', 'Abdominal pain'],
      precautions: ['Many drug interactions', 'Monitor liver function', 'Caution in heart disease'],
    ),
    DrugModel(
      id: 'cefuroxime',
      genericName: 'Cefuroxime',
      brandNames: ['Ceftin', 'Cefakind', 'Cetil', 'Altacef', 'Forcef'],
      diseases: ['pneumonia', 'bronchitis'],
      doseForm: 'Tablet',
      category: 'antibiotic',
      description: 'A cephalosporin antibiotic for lower respiratory tract infections.',
      dosage: '250-500mg twice daily for 5-10 days.',
      sideEffects: ['Diarrhea', 'Nausea', 'Rash', 'Yeast infections'],
      precautions: ['Check for penicillin/cephalosporin allergy', 'Take with food'],
    ),
     DrugModel(
      id: 'cefpodoxime',
      genericName: 'Cefpodoxime',
      brandNames: ['Vantin', 'Cepodem', 'Monocef-O', 'Doxcef', 'Macpod'],
      diseases: ['pneumonia', 'bronchitis'],
      doseForm: 'Tablet',
      category: 'antibiotic',
      description: 'An oral cephalosporin antibiotic for respiratory infections.',
      dosage: '200mg twice daily for 10-14 days.',
      sideEffects: ['Diarrhea', 'Nausea', 'Abdominal pain', 'Headache'],
      precautions: ['Check for antibiotic allergy', 'Take with food for better absorption'],
    ),

    // === ORAL CORTICOSTEROIDS (Exacerbations) ===
    DrugModel(
      id: 'methylprednisolone',
      genericName: 'Methylprednisolone',
      brandNames: ['Medrol', 'Zempred', 'Predmet', 'Macpred', 'Ivepred'],
      diseases: ['asthma', 'copd'],
      doseForm: 'Tablet / Injection',
      category: 'corticosteroid',
      description: 'A potent corticosteroid for treating severe inflammation and exacerbations.',
      dosage: '4-48mg daily depending on severity. Taper slowly.',
      sideEffects: ['Insomnia', 'Mood swings', 'Weight gain', 'Stomach upset', 'Fluid retention'],
      precautions: ['Take with food', 'Do not stop abruptly', 'Monitor blood pressure'],
    ),
    DrugModel(
      id: 'dexamethasone',
      genericName: 'Dexamethasone',
      brandNames: ['Decadron', 'Dexona', 'Decdan', 'Dexasone', 'Demisone'],
      diseases: ['asthma', 'copd'],
      doseForm: 'Tablet / Injection',
      category: 'corticosteroid',
      description: 'A long-acting corticosteroid for strong anti-inflammatory effects.',
      dosage: '0.75-9mg daily depending on condition.',
      sideEffects: ['Increased appetite', 'Sleep problems', 'Swelling', 'High blood sugar'],
      precautions: ['Monitor glucose levels', 'Risk of infection', 'Long-term bone loss'],
    ),

    // === PDE4 INHIBITORS ===
    DrugModel(
      id: 'roflumilast',
      genericName: 'Roflumilast',
      brandNames: ['Daliresp', 'Rofluz', 'Roflumac', 'Rofpid'],
      diseases: ['copd'],
      doseForm: 'Tablet',
      category: 'other',
      description: 'A phosphodiesterase-4 inhibitor to reduce COPD exacerbations.',
      dosage: '500mcg once daily.',
      sideEffects: ['Diarrhea', 'Weight loss', 'Nausea', 'Headache', 'Insomnia'],
      precautions: ['Monitor weight', 'Report mood changes', 'Not a bronchodilator'],
    ),
  ];

}
