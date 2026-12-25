import '../constants/bechar_data.dart';
import '../models/property.dart';

/// Result returned by the price analysis engine for a specific listing.
class PriceAnalysisResult {
  final double averageMarketPrice;
  final int comparableCount;
  final String verdictCode; // fair, good_deal, above_average, unpriced
  final String summaryAr;
  final String summaryFr;
  final String summaryEn;

  const PriceAnalysisResult({
    required this.averageMarketPrice,
    required this.comparableCount,
    required this.verdictCode,
    required this.summaryAr,
    required this.summaryFr,
    required this.summaryEn,
  });

  String getSummary(String lang) {
    if (lang == 'fr') return summaryFr;
    if (lang == 'en') return summaryEn;
    return summaryAr;
  }
}

/// Price suggestion returned during listing creation based on specifications.
class PriceSuggestionResult {
  final double suggestedPrice;
  final int sampleCount;
  final String explanation;

  const PriceSuggestionResult({
    required this.suggestedPrice,
    required this.sampleCount,
    required this.explanation,
  });
}

/// Translated view of a single property post (similar to X/Twitter post translation).
class TranslatedListing {
  final String title;
  final String description;
  final String targetLang;

  const TranslatedListing({
    required this.title,
    required this.description,
    required this.targetLang,
  });
}

/// Response returned by the local database-backed AI assistant.
class AiAssistantReply {
  final String text;
  final List<Property> suggestedProperties;

  const AiAssistantReply({
    required this.text,
    this.suggestedProperties = const [],
  });
}

/// Smart analysis, local fallback description, translation, and weighted NLU
/// filtering engine connected directly to the live Bechar database.
class AiAssistantService {
  /// Generates persuasive, natural real estate marketing copy from structured
  /// listing inputs. Used when the cloud `/describe` API is unavailable.
  static String generateMarketingDescription({
    required String type,
    required String daira,
    required String neighborhood,
    required int bedrooms,
    required double area,
    required double price,
    String condition = 'جيدة',
    String furnished = 'لا',
    String lang = 'ar',
  }) {
    final isRes = BecharData.isResidentialType(type);
    final roomTag = isRes ? BecharData.formatRooms(bedrooms) : '';
    final isCommercial = type == 'محل تجاري' || type == 'مكتب' || type == 'مستودع';

    if (lang == 'fr') {
      final typeFr = _mapType(type, 'fr');
      final roomPart = roomTag.isNotEmpty ? ' ($roomTag)' : '';
      final areaPart = area > 0 ? 'd\'une surface confortable de ${area.toInt()} m2' : 'avec un bel agencement';
      final furnPart = furnished == 'نعم'
          ? 'entierement meuble et pret a vous accueillir'
          : 'non meuble, pret a etre amenage selon vos besoins';
      final condPart = condition == 'جيدة' ? 'en tres bon etat' : 'en etat correct';
      final pricePart = price > 0
          ? 'Propose a ${BecharData.formatMonthlyPrice(price, lang: "fr")}.'
          : 'Loyer interessant a convenir par telephone.';

      return 'Belle opportunite a saisir dans le secteur de $neighborhood (daira de $daira, Bechar) ! '
          'Decouvrez ce $typeFr$roomPart $areaPart, $condPart et $furnPart. '
          'Situe a proximite des commodites essentielles et des axes principaux, ce bien offre un cadre ideal au quotidien. '
          '$pricePart Contactez directement le proprietaire pour organiser une visite.';
    }

    if (lang == 'en') {
      final typeEn = _mapType(type, 'en');
      final roomPart = roomTag.isNotEmpty ? ' ($roomTag)' : '';
      final areaPart = area > 0 ? 'spanning ${area.toInt()} sqm' : 'with a practical layout';
      final furnPart = furnished == 'نعم'
          ? 'fully furnished for immediate move-in'
          : 'unfurnished and ready for your personal touch';
      final condPart = condition == 'جيدة' ? 'well-maintained' : 'in fair condition';
      final pricePart = price > 0
          ? 'Available for ${BecharData.formatMonthlyPrice(price, lang: "en")}.'
          : 'Competitive monthly rate available upon call.';

      return 'Prime rental opportunity in $neighborhood, $daira District (Wilaya Bechar). '
          'This $condPart $typeEn$roomPart, $areaPart, comes $furnPart. '
          'Conveniently positioned near daily services and main routes for effortless living or business. '
          '$pricePart Reach out directly to book a viewing.';
    }

    final areaPhrase = area > 0 ? 'بمساحة رحبة تبلغ ${area.toInt()} متر مربع' : 'بتصميم عملي ومريح';
    final condPhrase = condition == 'جيدة' ? 'في حالة ممتازة وجاهز للاستغلال الفوري' : 'بحالة جيدة ومهيأ للسكن أو العمل';
    final furnPhrase = furnished == 'نعم'
        ? 'ومجهز بالأثاث اللازم ليوفر لك عناء التنقل والتجهيز'
        : 'وغير مفروش ليمنحك حرية ترتيبه حسب ذوقك واحتياجاتك';
    final pricePhrase = price > 0
        ? 'بسعر شهري مدروس قدره ${BecharData.formatMonthlyPrice(price)}، مما يجعله خياراً متوازناً مقارنة بعروض المنطقة.'
        : 'وبإيجار شهري مرن يُتفق عليه مباشرة عند التواصل.';

    if (isCommercial) {
      return 'فرصة مميزة لأصحاب المشاريع والأنشطة المهنية في قلب $neighborhood (دائرة $daira - بشار). '
          'يُعرض للكراء $type $areaPhrase، $condPhrase، ويتمتع بموقع حيوي يسهل الوصول إليه ويضمن حركة يومية ممتازة لزبائنك. '
          '$pricePhrase لا تتردد في التواصل الآن للاستفسار أو تحديد موعد للمعاينة.';
    }

    return 'استمتع بالراحة والهدوء في هذا العرض السكني المميز بحي $neighborhood، دائرة $daira (ولاية بشار). '
        'يتعلق الأمر بـ$type${roomTag.isNotEmpty ? " بصيغة $roomTag" : ""} $areaPhrase، $condPhrase $furnPhrase. '
        'يتميز الموقع بقربه من المرافق اليومية والخدمات الأساسية، $pricePhrase '
        'للمعاينة أو حجز موعد يرجى الاتصال مباشرة عبر التطبيق.';
  }

  /// Local fallback price estimator if the FastAPI `/predict` backend is offline.
  static PriceSuggestionResult suggestAveragePrice({
    required String type,
    required String daira,
    required int bedrooms,
    required double area,
    required List<Property> databaseProperties,
  }) {
    final isRes = BecharData.isResidentialType(type);

    var matches = databaseProperties.where((p) {
      if (p.price <= 0 || p.type != type) return false;
      if (isRes && p.bedrooms != bedrooms) return false;
      return true;
    }).toList();

    if (matches.isEmpty) {
      matches = databaseProperties.where((p) => p.price > 0 && p.type == type).toList();
    }

    if (matches.isNotEmpty) {
      final avg = matches.map((p) => p.price).reduce((a, b) => a + b) / matches.length;
      final rounded = ((avg / 500).round() * 500).toDouble();
      return PriceSuggestionResult(
        suggestedPrice: rounded,
        sampleCount: matches.length,
        explanation:
            'تقدير محلي احتياطي من قاعدة البيانات: ${rounded.toInt()} دج/شهر (بناءً على ${matches.length} إعلان).',
      );
    }

    return const PriceSuggestionResult(
      suggestedPrice: 30000,
      sampleCount: 0,
      explanation: 'تقدير محلي احتياطي: 30000 دج/شهر.',
    );
  }

  /// Translates a single property post (title and description) into targetLang
  /// (similar to X/Twitter post translation).
  static TranslatedListing translateListing(Property property, String targetLang) {
    final typeEn = _mapType(property.type, 'en');
    final typeFr = _mapType(property.type, 'fr');
    final roomText = BecharData.isResidentialType(property.type)
        ? ' ${property.roomNotation}'
        : '';

    if (targetLang == 'fr') {
      final title = 'Location $typeFr$roomText - ${property.neighborhood}, ${property.daira} (Bechar)';
      final desc = _translateDescriptionText(property, 'fr');
      return TranslatedListing(title: title, description: desc, targetLang: 'fr');
    }

    if (targetLang == 'en') {
      final title = 'For Rent: $typeEn$roomText - ${property.neighborhood}, ${property.daira} (Bechar)';
      final desc = _translateDescriptionText(property, 'en');
      return TranslatedListing(title: title, description: desc, targetLang: 'en');
    }

    final roomAr = BecharData.isResidentialType(property.type) ? ' ${property.roomNotation}' : '';
    final title = 'للكراء: ${property.type}$roomAr - ${property.neighborhood}، دائرة ${property.daira}';
    final desc = _translateDescriptionText(property, 'ar');
    return TranslatedListing(title: title, description: desc, targetLang: 'ar');
  }

  static String _mapType(String arType, String lang) {
    if (lang == 'fr') {
      switch (arType) {
        case 'شقة':
          return 'Appartement';
        case 'منزل':
          return 'Maison';
        case 'فيلا':
          return 'Villa';
        case 'محل تجاري':
          return 'Local commercial';
        case 'مكتب':
          return 'Bureau';
        case 'مستودع':
          return 'Entrepot / Hangar';
        default:
          return arType;
      }
    }
    switch (arType) {
      case 'شقة':
        return 'Apartment';
      case 'منزل':
        return 'House';
      case 'فيلا':
        return 'Villa';
      case 'محل تجاري':
        return 'Commercial Shop';
      case 'مكتب':
        return 'Office';
      case 'مستودع':
        return 'Warehouse';
      default:
        return arType;
    }
  }

  static String _translateDescriptionText(Property property, String lang) {
    final raw = property.description;
    final areaStr = property.area > 0 ? '${property.area.toInt()} m2' : '';
    final priceStr = BecharData.formatMonthlyPrice(property.price, lang: lang);

    final hasWater = raw.contains('ماء') || raw.contains('الماء') || raw.toLowerCase().contains('eau');
    final hasGas = raw.contains('غاز') || raw.contains('الغاز') || raw.toLowerCase().contains('gaz');
    final hasElec = raw.contains('كهرباء') || raw.contains('الكهرباء') || raw.toLowerCase().contains('electri');
    final hasFurnished = property.furnished == 'نعم' || raw.contains('مفروش') || raw.contains('مؤثث');
    final hasGarage = raw.contains('مرآب') || raw.toLowerCase().contains('garage');
    final hasAc = raw.contains('مكيف');

    if (lang == 'fr') {
      final features = <String>[
        if (hasWater) 'eau',
        if (hasGas) 'gaz',
        if (hasElec) 'electricite',
        if (hasFurnished) 'meuble',
        if (hasGarage) 'garage',
        if (hasAc) 'climatisation',
      ];
      return 'Bien a ${property.neighborhood}, daira de ${property.daira} (Bechar).'
          '${areaStr.isNotEmpty ? " Superficie : $areaStr." : ""}'
          ' Etat : ${property.condition}.'
          ' Loyer : $priceStr.'
          '${features.isNotEmpty ? " Atouts : ${features.join(", ")}." : ""}'
          '${property.phone.isNotEmpty ? " Tel : ${property.phone}." : ""}';
    }

    if (lang == 'en') {
      final features = <String>[
        if (hasWater) 'water',
        if (hasGas) 'gas',
        if (hasElec) 'electricity',
        if (hasFurnished) 'furnished',
        if (hasGarage) 'garage',
        if (hasAc) 'A/C',
      ];
      return 'Property in ${property.neighborhood}, ${property.daira} District, Bechar.'
          '${areaStr.isNotEmpty ? " Area: $areaStr." : ""}'
          ' Condition: ${property.condition}.'
          ' Rent: $priceStr.'
          '${features.isNotEmpty ? " Features: ${features.join(", ")}." : ""}'
          '${property.phone.isNotEmpty ? " Phone: ${property.phone}." : ""}';
    }

    final featuresAr = <String>[
      if (hasWater) 'الماء',
      if (hasGas) 'الغاز',
      if (hasElec) 'الكهرباء',
      if (hasFurnished) 'مفروش',
      if (hasGarage) 'مرآب',
      if (hasAc) 'تكييف',
    ];
    return 'عقار في ${property.neighborhood}، دائرة ${property.daira}، ولاية بشار.'
        '${property.area > 0 ? " المساحة: ${property.area.toInt()} م²." : ""}'
        ' الحالة: ${property.condition}.'
        ' الإيجار: $priceStr.'
        '${featuresAr.isNotEmpty ? " التجهيزات: ${featuresAr.join("، ")}." : ""}'
        '${property.phone.isNotEmpty ? " الهاتف: ${property.phone}." : ""}';
  }

  /// Evaluates a property's monthly rent against comparable priced listings in SQLite.
  static PriceAnalysisResult analyzePropertyPrice(
    Property target,
    List<Property> allProperties,
  ) {
    if (target.price <= 0) {
      return const PriceAnalysisResult(
        averageMarketPrice: 0,
        comparableCount: 0,
        verdictCode: 'unpriced',
        summaryAr:
            'لم يحدد المعلن سعراً ثابتاً بعد. متوسط الشقق في بشار يتراوح عادة بين 15,000 و 50,000 دج شهرياً حسب الحي والمساحة.',
        summaryFr:
            'Aucun prix fixe indique. A Bechar, les loyers mensuels varient generalement entre 15 000 et 50 000 DA.',
        summaryEn:
            'No fixed price listed yet. Monthly rents in Bechar typically range from 15,000 to 50,000 DZD.',
      );
    }

    var comparables = allProperties
        .where((p) => p.price > 0 && p.type == target.type && p.id != target.id)
        .toList();

    if (comparables.isEmpty) {
      comparables = allProperties.where((p) => p.price > 0 && p.id != target.id).toList();
    }

    if (comparables.isEmpty) {
      return PriceAnalysisResult(
        averageMarketPrice: target.price,
        comparableCount: 0,
        verdictCode: 'fair',
        summaryAr:
            'لا توجد عروض مسعرة كافية للمقارنة حالياً. السعر المعروض: ${target.price.toInt()} دج/شهر.',
        summaryFr:
            'Donnees comparatives insuffisantes. Loyer affiche : ${target.price.toInt()} DA/mois.',
        summaryEn:
            'Not enough comparable priced listings yet. Listed rent: ${target.price.toInt()} DZD/month.',
      );
    }

    final avg = comparables.map((p) => p.price).reduce((a, b) => a + b) / comparables.length;
    final ratio = target.price / avg;

    if (ratio <= 0.85) {
      return PriceAnalysisResult(
        averageMarketPrice: avg,
        comparableCount: comparables.length,
        verdictCode: 'good_deal',
        summaryAr:
            'سعر مناسب جداً مقارنة بمتوسط العروض المشابهة في قاعدة البيانات (${avg.toInt()} دج/شهر، بناءً على ${comparables.length} عروض).',
        summaryFr:
            'Offre avantageuse par rapport a la moyenne (${avg.toInt()} DA/mois sur ${comparables.length} annonces).',
        summaryEn:
            'Competitive price compared to the database average (${avg.toInt()} DZD/month across ${comparables.length} listings).',
      );
    } else if (ratio >= 1.20) {
      return PriceAnalysisResult(
        averageMarketPrice: avg,
        comparableCount: comparables.length,
        verdictCode: 'above_average',
        summaryAr:
            'السعر أعلى من متوسط العروض المسعرة في قاعدة البيانات (${avg.toInt()} دج/شهر). يُنصح بالمقارنة أو التفاوض.',
        summaryFr:
            'Loyer superieur a la moyenne des offres (${avg.toInt()} DA/mois).',
        summaryEn:
            'Price is above the database average (${avg.toInt()} DZD/month).',
      );
    }

    return PriceAnalysisResult(
      averageMarketPrice: avg,
      comparableCount: comparables.length,
      verdictCode: 'fair',
      summaryAr: 'السعر متوافق مع متوسط السوق المحلي في قاعدة البيانات (${avg.toInt()} دج/شهر).',
      summaryFr: 'Prix conforme a la moyenne locale (${avg.toInt()} DA/mois).',
      summaryEn: 'Price aligns with the local database average (${avg.toInt()} DZD/month).',
    );
  }

  /// Smart local NLU & weighted scoring filter connected to the real database.
  /// Extracts type, rooms (F), district/daira, furnished, condition, budget
  /// (supports DZD and "مليون" shorthand), and area, then ranks matching offers.
  static AiAssistantReply processQuery(
    String rawQuery,
    List<Property> allProperties, {
    String lang = 'ar',
  }) {
    final query = _normalizeDigits(rawQuery).toLowerCase().trim();
    if (query.isEmpty) {
      return AiAssistantReply(
        text: lang == 'fr'
            ? 'Decrivez votre besoin (ex: F3 meuble Bechar sous 35000 DA).'
            : lang == 'en'
                ? 'Describe what you need (e.g. F3 furnished Bechar under 35000 DZD).'
                : 'اكتب طلبك بحرية مثل: شقة F3 مفروشة في بشار أقل من 35000، أو مكتب في الحي الجامعي، أو اطلب تحليل الأسعار.',
      );
    }

    final wantsAnalysis = query.contains('تحليل') ||
        query.contains('متوسط') ||
        query.contains('اسعار') ||
        query.contains('أسعار') ||
        query.contains('analyse') ||
        query.contains('prix') ||
        query.contains('price');

    if (wantsAnalysis && !RegExp(r'\d{4,}').hasMatch(query)) {
      final priced = allProperties.where((p) => p.price > 0).toList();
      if (priced.isEmpty) {
        return const AiAssistantReply(text: 'لا توجد عقارات مسعرة حالياً في قاعدة البيانات.');
      }
      final avg = priced.map((p) => p.price).reduce((a, b) => a + b) / priced.length;
      final minP = priced.map((p) => p.price).reduce((a, b) => a < b ? a : b);
      final maxP = priced.map((p) => p.price).reduce((a, b) => a > b ? a : b);

      return AiAssistantReply(
        text: 'تحليل قاعدة البيانات (${allProperties.length} عقاراً في ولاية بشار، منها ${priced.length} بسعر محدد):\n'
            '- متوسط الإيجار الشهري: ${avg.toInt()} دج\n'
            '- أقل سعر مسجل: ${minP.toInt()} دج\n'
            '- أعلى سعر مسجل: ${maxP.toInt()} دج\n'
            'أبرز العروض المتوفرة حالياً:',
        suggestedProperties: priced.take(3).toList(),
      );
    }

    // 1. Parse room count (F1..F6 or Arabic words)
    int? targetRooms;
    final fMatch = RegExp(r'f\s*([1-6])', caseSensitive: false).firstMatch(query);
    if (fMatch != null) {
      targetRooms = int.tryParse(fMatch.group(1)!);
    } else if (query.contains('غرفتين')) {
      targetRooms = 2;
    } else if (query.contains('ثلاث') || query.contains('3 غرف')) {
      targetRooms = 3;
    } else if (query.contains('أربع') || query.contains('اربع') || query.contains('4 غرف')) {
      targetRooms = 4;
    } else if (query.contains('خمس') || query.contains('5 غرف')) {
      targetRooms = 5;
    }

    // 2. Parse property type
    String? targetType;
    if (query.contains('شقة') || query.contains('شقق') || query.contains('appartement')) {
      targetType = 'شقة';
    } else if (query.contains('فيلا') || query.contains('فيلات') || query.contains('villa')) {
      targetType = 'فيلا';
    } else if (query.contains('منزل') || query.contains('دار') || query.contains('maison')) {
      targetType = 'منزل';
    } else if (query.contains('مكتب') || query.contains('bureau') || query.contains('office')) {
      targetType = 'مكتب';
    } else if (query.contains('محل') || query.contains('تجاري') || query.contains('local') || query.contains('shop')) {
      targetType = 'محل تجاري';
    } else if (query.contains('مستودع') || query.contains('مخزن') || query.contains('entrepot') || query.contains('warehouse')) {
      targetType = 'مستودع';
    }

    // 3. Parse furnished & condition
    String? targetFurnished;
    if (query.contains('غير مفروش') || query.contains('بلا أثاث') || query.contains('فارغ')) {
      targetFurnished = 'لا';
    } else if (query.contains('مفروش') || query.contains('مجهز') || query.contains('مؤثث') || query.contains('meuble')) {
      targetFurnished = 'نعم';
    }

    String? targetCondition;
    if (query.contains('جيدة') || query.contains('جيد') || query.contains('ممتاز') || query.contains('نظيف')) {
      targetCondition = 'جيدة';
    } else if (query.contains('متوسطة') || query.contains('متوسط')) {
      targetCondition = 'متوسطة';
    }

    // 4. Parse neighborhood or daira
    String? targetNeighborhood;
    for (final list in BecharData.dairaNeighborhoods.values) {
      for (final n in list) {
        if (query.contains(n.toLowerCase())) {
          targetNeighborhood = n;
          break;
        }
      }
      if (targetNeighborhood != null) break;
    }

    String? targetDaira;
    if (targetNeighborhood == null) {
      for (final d in BecharData.dairas) {
        if (query.contains(d.toLowerCase())) {
          targetDaira = d;
          break;
        }
      }
    }

    // 5. Parse budget (handles DZD numbers >= 3000 and Algerian "مليون" shorthand)
    double? maxBudget;
    final millionMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:مليون|ملايين|m)').firstMatch(query);
    if (millionMatch != null) {
      final val = double.tryParse(millionMatch.group(1)!);
      if (val != null && val > 0 && val <= 30) {
        maxBudget = val * 10000;
      }
    }

    double? minArea;
    final numbers = RegExp(r'\d+').allMatches(query).map((m) => double.tryParse(m.group(0)!) ?? 0).toList();
    for (final n in numbers) {
      if (n >= 3000 && maxBudget == null) {
        maxBudget = n;
      } else if (n >= 20 && n < 2000 && (query.contains('متر') || query.contains('مساح') || query.contains('m2') || query.contains('m²'))) {
        minArea = n;
      }
    }

    // 6. Strict filter first, then relevance scoring
    var matches = allProperties.where((p) {
      if (targetType != null && p.type != targetType) return false;
      if (targetRooms != null && p.bedrooms != targetRooms) return false;
      if (targetFurnished != null && p.furnished != targetFurnished) return false;
      if (targetCondition != null && p.condition != targetCondition) return false;
      if (targetNeighborhood != null && !p.neighborhood.toLowerCase().contains(targetNeighborhood.toLowerCase())) return false;
      if (targetDaira != null && p.daira != targetDaira) return false;
      if (maxBudget != null && p.price > 0 && p.price > maxBudget) return false;
      if (minArea != null && p.area > 0 && p.area < minArea) return false;
      return true;
    }).toList();

    // Rank matches: promoted & priced first, then closest match
    matches.sort((a, b) {
      final aPromo = a.isPromotionActive ? 1 : 0;
      final bPromo = b.isPromotionActive ? 1 : 0;
      if (aPromo != bPromo) return bPromo.compareTo(aPromo);
      if (a.price > 0 && b.price > 0) return a.price.compareTo(b.price);
      return b.createdAt.compareTo(a.createdAt);
    });

    if (matches.isEmpty) {
      // Partial-match scoring fallback when strict combination returns 0
      final scored = <MapEntry<Property, int>>[];
      for (final p in allProperties) {
        int score = 0;
        if (targetType != null && p.type == targetType) score += 3;
        if (targetNeighborhood != null && p.neighborhood.contains(targetNeighborhood)) score += 3;
        if (targetDaira != null && p.daira == targetDaira) score += 2;
        if (targetRooms != null && p.bedrooms == targetRooms) score += 2;
        if (targetFurnished != null && p.furnished == targetFurnished) score += 1;
        if (maxBudget != null && p.price > 0 && p.price <= maxBudget) score += 2;
        if (score > 0) scored.add(MapEntry(p, score));
      }
      scored.sort((a, b) => b.value.compareTo(a.value));
      final fallbackList = scored.isNotEmpty
          ? scored.take(3).map((e) => e.key).toList()
          : allProperties.take(3).toList();

      return AiAssistantReply(
        text: 'لم أجد تطابقاً كاملاً لجميع الشروط معاً، لكن هذه أقرب العروض المتوفرة في قاعدة البيانات لولاية بشار:',
        suggestedProperties: fallbackList,
      );
    }

    final summaryParts = <String>[
      if (targetType != null) targetType,
      if (targetRooms != null) 'F$targetRooms',
      if (targetNeighborhood != null) targetNeighborhood,
      if (targetFurnished != null) (targetFurnished == 'نعم' ? 'مفروش' : 'غير مفروش'),
      if (maxBudget != null) 'بسعر حتى ${maxBudget.toInt()} دج',
    ];

    final filterNote = summaryParts.isNotEmpty ? ' (${summaryParts.join(' • ')})' : '';
    return AiAssistantReply(
      text: 'تم العثور على ${matches.length} عرض/عروض مطابقة$filterNote:',
      suggestedProperties: matches.take(5).toList(),
    );
  }

  static String _normalizeDigits(String input) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    var out = input;
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(ar[i], '$i');
    }
    return out;
  }
}
