/// Medication tutorial videos - YouTube links organized by dose form and drug
class MedicationVideos {
  MedicationVideos._();

  // ============ Video Model ============
  // Each video has: title, description, YouTube URL, and thumbnail URL

  /// Videos for MDI (Metered Dose Inhaler)
  static const List<Map<String, String>> mdiInhalerVideos = [
    {
      'title': 'How to Use MDI Inhaler',
      'titleTamil': 'MDI இன்ஹேலர் பயன்படுத்தும் முறை',
      'description': 'Learn proper inhaler technique for metered dose inhalers',
      'descriptionTamil': 'மீட்டர் டோஸ் இன்ஹேலர்களுக்கான சரியான நுட்பத்தைக் கற்றுக்கொள்ளுங்கள்',
      'youtubeUrl': 'https://www.youtube.com/watch?v=w01R4jQv2eA',
      'thumbnailUrl': 'https://img.youtube.com/vi/w01R4jQv2eA/hqdefault.jpg',
    },
    {
      'title': 'Inhaler with Spacer Technique',
      'titleTamil': 'ஸ்பேசருடன் இன்ஹேலர் நுட்பம்',
      'description': 'Using an inhaler with a spacer device',
      'descriptionTamil': 'ஸ்பேசர் சாதனத்துடன் இன்ஹேலர் பயன்படுத்துதல்',
      'youtubeUrl': 'https://www.youtube.com/watch?v=yY1d7jYh4zQ',
      'thumbnailUrl': 'https://img.youtube.com/vi/yY1d7jYh4zQ/hqdefault.jpg',
    },
  ];

  /// Videos for DPI (Dry Powder Inhaler)
  static const List<Map<String, String>> dpiInhalerVideos = [
    {
      'title': 'How to Use Dry Powder Inhaler',
      'titleTamil': 'உலர் பொடி இன்ஹேலர் பயன்படுத்தும் முறை',
      'description': 'Correct technique for dry powder inhalers like Rotahaler',
      'descriptionTamil': 'ரோட்டஹேலர் போன்ற உலர் பொடி இன்ஹேலர்களுக்கான சரியான நுட்பம்',
      'youtubeUrl': 'https://www.youtube.com/watch?v=fVPKNl2tNu4',
      'thumbnailUrl': 'https://img.youtube.com/vi/fVPKNl2tNu4/hqdefault.jpg',
    },
  ];

  /// Videos for Nebulizer
  static const List<Map<String, String>> nebulizerVideos = [
    {
      'title': 'How to Use a Nebulizer',
      'titleTamil': 'நெபுலைசர் பயன்படுத்தும் முறை',
      'description': 'Step-by-step guide to using a nebulizer machine',
      'descriptionTamil': 'நெபுலைசர் இயந்திரத்தைப் பயன்படுத்துவதற்கான படிப்படியான வழிகாட்டி',
      'youtubeUrl': 'https://www.youtube.com/watch?v=LNq1Q3I0oA4',
      'thumbnailUrl': 'https://img.youtube.com/vi/LNq1Q3I0oA4/hqdefault.jpg',
    },
  ];

  /// Videos for Nasal Sprays
  static const List<Map<String, String>> nasalSprayVideos = [
    {
      'title': 'How to Use Nasal Spray',
      'titleTamil': 'மூக்கு ஸ்ப்ரே பயன்படுத்தும் முறை',
      'description': 'Proper technique for using nasal spray medications',
      'descriptionTamil': 'மூக்கு ஸ்ப்ரே மருந்துகளைப் பயன்படுத்துவதற்கான சரியான நுட்பம்',
      'youtubeUrl': 'https://www.youtube.com/watch?v=_SjK2T7E594',
      'thumbnailUrl': 'https://img.youtube.com/vi/_SjK2T7E594/hqdefault.jpg',
    },
  ];

  /// Videos for Insulin Injection
  static const List<Map<String, String>> insulinVideos = [
    {
      'title': 'How to Inject Insulin',
      'titleTamil': 'இன்சுலின் ஊசி போடும் முறை',
      'description': 'Safe and proper insulin injection technique',
      'descriptionTamil': 'பாதுகாப்பான மற்றும் சரியான இன்சுலின் ஊசி நுட்பம்',
      'youtubeUrl': 'https://www.youtube.com/watch?v=QV4IRg9gQ-E',
      'thumbnailUrl': 'https://img.youtube.com/vi/QV4IRg9gQ-E/hqdefault.jpg',
    },
  ];

  /// Videos for Eye Drops
  static const List<Map<String, String>> eyeDropVideos = [
    {
      'title': 'How to Apply Eye Drops',
      'titleTamil': 'கண் சொட்டு மருந்து போடும் முறை',
      'description': 'Correct way to apply eye drop medications',
      'descriptionTamil': 'கண் சொட்டு மருந்துகளைப் பயன்படுத்துவதற்கான சரியான வழி',
      'youtubeUrl': 'https://www.youtube.com/watch?v=R23g0XG_p0Q',
      'thumbnailUrl': 'https://img.youtube.com/vi/R23g0XG_p0Q/hqdefault.jpg',
    },
  ];

  /// Videos for general tablet/pill taking
  static const List<Map<String, String>> tabletVideos = [
    {
      'title': 'Taking Medications Safely',
      'titleTamil': 'மருந்துகளை பாதுகாப்பாக எடுத்தல்',
      'description': 'Tips for taking tablets and capsules correctly',
      'descriptionTamil': 'மாத்திரைகள் மற்றும் காப்ஸ்யூல்களை சரியாக எடுப்பதற்கான குறிப்புகள்',
      'youtubeUrl': 'https://www.youtube.com/watch?v=wLp65JK4bRE',
      'thumbnailUrl': 'https://img.youtube.com/vi/wLp65JK4bRE/hqdefault.jpg',
    },
  ];

  /// Get videos based on dose form
  static List<Map<String, String>> getVideosForDoseForm(String doseForm) {
    final lowerDoseForm = doseForm.toLowerCase();
    
    List<Map<String, String>> videos = [];
    
    // Check for inhaler types
    if (lowerDoseForm.contains('inhaler')) {
      videos.addAll(mdiInhalerVideos);
      // Check if it might be a DPI
      if (lowerDoseForm.contains('rotahaler') || 
          lowerDoseForm.contains('diskus') ||
          lowerDoseForm.contains('turbuhaler')) {
        videos.addAll(dpiInhalerVideos);
      }
    }
    
    // Check for nebulizer
    if (lowerDoseForm.contains('nebulizer')) {
      videos.addAll(nebulizerVideos);
    }
    
    // Check for nasal spray
    if (lowerDoseForm.contains('nasal') || lowerDoseForm.contains('spray')) {
      videos.addAll(nasalSprayVideos);
    }
    
    // Check for injection (insulin)
    if (lowerDoseForm.contains('injection') || lowerDoseForm.contains('insulin')) {
      videos.addAll(insulinVideos);
    }
    
    // Check for eye drops
    if (lowerDoseForm.contains('eye') || lowerDoseForm.contains('drops')) {
      videos.addAll(eyeDropVideos);
    }
    
    // For tablets/capsules/syrup, show general medication tips
    if (lowerDoseForm.contains('tablet') || 
        lowerDoseForm.contains('capsule') ||
        lowerDoseForm.contains('syrup')) {
      videos.addAll(tabletVideos);
    }
    
    return videos;
  }

  /// Get video thumbnail URL from YouTube video ID
  static String getThumbnailUrl(String youtubeUrl) {
    final videoId = extractVideoId(youtubeUrl);
    if (videoId != null) {
      return 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
    }
    return '';
  }

  /// Extract video ID from YouTube URL
  static String? extractVideoId(String url) {
    final regex = RegExp(
      r'(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?)\/|.*[?&]v=)|youtu\.be\/)([^"&?\/\s]{11})',
    );
    final match = regex.firstMatch(url);
    return match?.group(1);
  }
}
