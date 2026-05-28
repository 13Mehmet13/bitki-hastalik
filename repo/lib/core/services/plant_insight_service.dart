import '../models/care_recommendation.dart';

class PlantInsightService {
  static const Map<String, String> _speciesTr = {
    'Apple': 'Elma',
    'Blueberry': 'Yaban Mersini',
    'Cherry (including sour)': 'Kiraz',
    'Corn (maize)': 'Mısır',
    'Grape': 'Üzüm',
    'Orange': 'Portakal',
    'Peach': 'Şeftali',
    'Pepper, bell': 'Biber',
    'Potato': 'Patates',
    'Raspberry': 'Ahududu',
    'Soybean': 'Soya',
    'Squash': 'Kabak',
    'Strawberry': 'Çilek',
    'Tomato': 'Domates',
  };

  static const Map<String, String> _conditionTr = {
    'healthy': 'Sağlıklı',
    'Apple scab': 'Elma karalekesi',
    'Black rot': 'Siyah çürüklük',
    'Cedar apple rust': 'Sedir elma pası',
    'Cercospora leaf spot Gray leaf spot': 'Cercospora yaprak lekesi',
    'Common rust': 'Yaygın pas',
    'Northern Leaf Blight': 'Kuzey yaprak yanıklığı',
    'Esca (Black Measles)': 'Esca (Siyah kızamık)',
    'Leaf blight (Isariopsis Leaf Spot)': 'Yaprak yanıklığı',
    'Haunglongbing (Citrus greening)': 'Turunçgil yeşillenmesi',
    'Bacterial spot': 'Bakteriyel leke',
    'Early blight': 'Erken yanıklık',
    'Late blight': 'Geç yanıklık',
    'Leaf Mold': 'Yaprak küfü',
    'Septoria leaf spot': 'Septorya yaprak lekesi',
    'Spider mites Two-spotted spider mite': 'İki noktalı kırmızı örümcek',
    'Target Spot': 'Hedef leke',
    'Tomato Yellow Leaf Curl Virus': 'Sarı yaprak kıvırcıklık virüsü',
    'Tomato mosaic virus': 'Domates mozaik virüsü',
    'Powdery mildew': 'Külleme',
    'Leaf scorch': 'Yaprak yanıklığı',
  };

  static String labelToTurkish(String label) {
    final species = speciesFromLabel(label);
    final condition = conditionFromLabel(label);
    return '$species - $condition';
  }

  static String speciesFromLabel(String label) {
    final normalized = label.replaceAll('___', '|');
    final speciesRaw = normalized.split('|').first;
    final cleaned = speciesRaw
        .replaceAll('_', ' ')
        .trim();
    return _speciesTr[cleaned] ?? cleaned;
  }

  static String conditionFromLabel(String label) {
    if (!label.contains('___')) return 'Durum analiz edilemedi';
    final condition = label.split('___').last.replaceAll('_', ' ').trim();
    return _conditionTr[condition] ?? condition;
  }

  static CareRecommendation careFor(String label) {
    final species = speciesFromLabel(label).toLowerCase();
    if (species.contains('domates')) {
      return const CareRecommendation(
        species: 'Domates',
        sunlight: 'Günde 6-8 saat direkt güneş',
        watering: 'Toprak üstü kurudukça derin sulama',
        reminderEveryDays: 2,
        note: 'Yaprakları ıslatmadan kökten sulama mantar riskini düşürür.',
      );
    }
    if (species.contains('patates')) {
      return const CareRecommendation(
        species: 'Patates',
        sunlight: 'Günde 6 saat ve üzeri güneş',
        watering: 'Haftada 2-3 kez, toprağı nemli tut',
        reminderEveryDays: 3,
        note: 'Aşırı sulama kök çürümesine yol açabilir.',
      );
    }
    if (species.contains('üzüm')) {
      return const CareRecommendation(
        species: 'Üzüm',
        sunlight: 'Tam güneş',
        watering: 'Derin ve seyrek sulama',
        reminderEveryDays: 4,
        note: 'Hava dolaşımı için budama hastalık riskini azaltır.',
      );
    }
    return const CareRecommendation(
      species: 'Genel Bitki',
      sunlight: 'Aydınlık, güçlü dolaylı ışık',
      watering: 'Toprak nemini kontrol ederek düzenli sulama',
      reminderEveryDays: 3,
      note: 'Sararma, leke ve ani solma belirtilerini erken takip edin.',
    );
  }

  static String treatmentAdvice(String label) {
    final condition = conditionFromLabel(label).toLowerCase();
    if (condition.contains('sağlıklı')) {
      return 'Bitki sağlıklı görünüyor. Düzenli sulama, iyi hava dolaşımı ve dengeli gübreleme ile bakım rutininizi koruyun.';
    }
    if (condition.contains('erken yanıklık')) {
      return 'Etkilenen yaprakları temizleyin, sabah sulaması yapın, yaprakları ıslatmayın ve uygun fungisit uygulamasını değerlendirin.';
    }
    if (condition.contains('geç yanıklık')) {
      return 'Hastalıklı yaprakları hızla uzaklaştırın, bitkiler arası mesafeyi artırın ve bakırlı koruyucu uygulamaları planlayın.';
    }
    if (condition.contains('bakteriyel')) {
      return 'Yaprak ıslaklığını azaltın, enfekte bölümleri budayın, aletleri dezenfekte edin ve bakır bazlı çözümleri danışarak kullanın.';
    }
    if (condition.contains('külleme')) {
      return 'Hava dolaşımını artırın, yoğun yaprakları seyreltin ve erken aşamada uygun antifungal ürünlerle müdahale edin.';
    }
    if (condition.contains('pas') || condition.contains('leke') || condition.contains('yanıklık')) {
      return 'Enfekte yaprakları uzaklaştırın, sulama düzenini optimize edin ve hastalık ilerlerse uzman önerisiyle uygun ilaçlama yapın.';
    }
    return 'Net tedavi için aynı bitkinin farklı açılardan daha yakın fotoğraflarıyla tekrar analiz önerilir.';
  }

  static String symptomAssessment(Set<String> symptoms) {
    final s = symptoms.map((e) => e.toLowerCase()).toSet();
    if (s.contains('sarı lekeler') && s.contains('alt yaprakta küf')) {
      return 'Mantar kaynaklı leke olasılığı yüksek. Sulama sıklığını azaltın ve hava dolaşımını artırın.';
    }
    if (s.contains('yaprak kıvrılması') && s.contains('beyaz toz')) {
      return 'Külleme benzeri enfeksiyon olası. Etkilenen yaprakları ayırın ve uygun fungisit değerlendirin.';
    }
    if (s.contains('kuruma') && s.contains('kahverengi kenarlar')) {
      return 'Düşük nem veya düzensiz sulama işareti olabilir. Sulamayı sabitleyin ve ortam nemini iyileştirin.';
    }
    if (s.isEmpty) {
      return 'Belirti seçilmedi. En az bir belirti girerek daha iyi analiz alın.';
    }
    return 'Belirtiler karışık görünüyor. Net tanı için daha yakın fotoğrafla tekrar analiz önerilir.';
  }
}
