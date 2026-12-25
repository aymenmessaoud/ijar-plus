/// Fixed reference data for Wilaya of Bechar (08), Algeria.
/// Contains official administrative divisions (dairas and communes),
/// dataset-aligned neighborhoods, supported property types, conditions,
/// F-notation helpers, and BiDi-safe monthly DZD price formatting.
class BecharData {
  static const String wilayaName = 'بشار';
  static const String wilayaCode = '08';

  /// Official 6 dairas of Wilaya Bechar with their communes and major neighborhoods.
  /// The 'بشار' daira includes all 14 districts from dataset_immobilie.xlsx
  /// plus additional local neighborhoods used by existing listings.
  static const Map<String, List<String>> dairaNeighborhoods = {
    'بشار': [
      'وسط المدينة',
      'دبدابة',
      'حي الانارة',
      'حي 220 مسكن',
      'حي 400 مسكن',
      'حي 1500 مسكن',
      'حي الارصاد الجوية',
      'حي البدر',
      'المنطقة الزرقاء',
      'حي السلام',
      'حي النور',
      'بشار الجديد',
      'الحي الجامعي',
      'واكدة',
      'حي الفتح (صبان)',
      'حي النصر',
      'حي التقدم',
      'حي المستقبل',
      'حي قطاية',
      'حي المحطة',
    ],
    'العبادلة': [
      'وسط العبادلة',
      'مشرع هواري بومدين',
      'عرق فراج',
    ],
    'القنادسة': [
      'وسط القنادسة',
      'المريجة',
      'الحي الإداري',
    ],
    'بني ونيف': [
      'وسط بني ونيف',
      'الحي السكني الجديد',
    ],
    'لحمر': [
      'وسط لحمر',
      'موغل',
      'بوكايس',
    ],
    'تاغيت': [
      'وسط تاغيت',
      'قصر تاغيت',
      'الحي السياحي',
    ],
  };

  /// All supported dairas in Wilaya Bechar.
  static List<String> get dairas => dairaNeighborhoods.keys.toList();

  /// Supported property types for the Bechar rental market.
  static const List<String> propertyTypes = [
    'شقة',
    'منزل',
    'فيلا',
    'محل تجاري',
    'مكتب',
    'مستودع',
  ];

  /// Property condition options matching the trained AI prediction model.
  static const List<String> propertyConditions = [
    'جيدة',
    'متوسطة',
  ];

  /// Furnished status options matching the trained AI prediction model.
  static const List<String> furnishedOptions = [
    'نعم',
    'لا',
  ];

  /// Returns true if the property type uses residential F-notation rooms.
  static bool isResidentialType(String type) {
    return type == 'شقة' || type == 'منزل' || type == 'فيلا';
  }

  /// Standard Algerian F-notation room options.
  static const List<int> roomCounts = [1, 2, 3, 4, 5, 6];

  /// Converts integer bedroom count into standard Algerian F-notation (e.g. 3 -> F3).
  static String formatRooms(int count) {
    if (count <= 0) return 'F0';
    return 'F$count';
  }

  /// Formats monthly rent in Algerian Dinars (DZD / دج) using BiDi-safe
  /// comma-separated thousands so numbers never reverse in RTL contexts.
  static String formatMonthlyPrice(double price, {String lang = 'ar'}) {
    if (price <= 0) {
      if (lang == 'fr') return 'Prix sur appel';
      if (lang == 'en') return 'Price on call';
      return 'السعر عند الاتصال';
    }
    final intPrice = price.toInt();
    final formatted = intPrice.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    // Wrap numeric token in Unicode LTR isolate (\u2066...\u2069) to prevent RTL reversal.
    final safeNumber = '\u2066$formatted\u2069';
    if (lang == 'fr') return '$safeNumber DA / mois';
    if (lang == 'en') return '$safeNumber DZD / month';
    return '$safeNumber دج / شهر';
  }

  /// Translates property type label into the active UI language.
  static String translateType(String arType, String lang) {
    if (lang == 'ar') return arType;
    if (lang == 'fr') {
      switch (arType) {
        case 'الكل':
          return 'Tout';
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
          return 'Entrepot';
        default:
          return arType;
      }
    }
    switch (arType) {
      case 'الكل':
        return 'All';
      case 'شقة':
        return 'Apartment';
      case 'منزل':
        return 'House';
      case 'فيلا':
        return 'Villa';
      case 'محل تجاري':
        return 'Shop';
      case 'مكتب':
        return 'Office';
      case 'مستودع':
        return 'Warehouse';
      default:
        return arType;
    }
  }

  /// Translates daira name into the active UI language.
  static String translateDaira(String arDaira, String lang) {
    if (lang == 'ar') return arDaira;
    if (arDaira == 'الكل') return lang == 'fr' ? 'Tout' : 'All';
    switch (arDaira) {
      case 'بشار':
        return 'Bechar';
      case 'العبادلة':
        return 'Abadla';
      case 'القنادسة':
        return 'Kenadsa';
      case 'بني ونيف':
        return 'Beni Ounif';
      case 'لحمر':
        return 'Lahmar';
      case 'تاغيت':
        return 'Taghit';
      default:
        return arDaira;
    }
  }

  /// Translates condition value into the active UI language.
  static String translateCondition(String arCond, String lang) {
    if (lang == 'ar') return arCond;
    if (lang == 'fr') return arCond == 'جيدة' ? 'Bon etat' : 'Etat moyen';
    return arCond == 'جيدة' ? 'Good' : 'Average';
  }

  /// Translates furnished value into the active UI language.
  static String translateFurnished(String arFurn, String lang) {
    if (lang == 'ar') return arFurn;
    if (lang == 'fr') return arFurn == 'نعم' ? 'Oui' : 'Non';
    return arFurn == 'نعم' ? 'Yes' : 'No';
  }
}
