import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages the active UI language (Arabic, French, English) and persists
/// user preference across app restarts via SharedPreferences.
class LocaleProvider extends ChangeNotifier {
  static const String _prefKey = 'app_locale_code';
  Locale _locale = const Locale('ar');

  Locale get locale => _locale;
  String get langCode => _locale.languageCode;
  bool get isRtl => langCode == 'ar';

  LocaleProvider() {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefKey);
      if (saved != null && ['ar', 'fr', 'en'].contains(saved)) {
        _locale = Locale(saved);
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Cycles cleanly between Arabic -> French -> English for the compact header toggle.
  Future<void> cycleLanguage() async {
    final next = langCode == 'ar'
        ? 'fr'
        : langCode == 'fr'
            ? 'en'
            : 'ar';
    await setLocale(next);
  }

  Future<void> setLocale(String code) async {
    if (!['ar', 'fr', 'en'].contains(code)) return;
    _locale = Locale(code);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, code);
    } catch (_) {}
  }

  /// Translates any registered UI key into the active language (AR / FR / EN).
  String tr(String key) {
    final map = _translations[key];
    if (map == null) return key;
    return map[langCode] ?? map['ar'] ?? key;
  }

  static const Map<String, Map<String, String>> _translations = {
    'app_title': {
      'ar': 'IJAR+ | إيجار بلس',
      'fr': 'IJAR+ | Location Bechar',
      'en': 'IJAR+ | Bechar Rentals',
    },
    'nav_home': {'ar': 'الرئيسية', 'fr': 'Accueil', 'en': 'Home'},
    'nav_search': {'ar': 'البحث', 'fr': 'Recherche', 'en': 'Search'},
    'nav_ai': {'ar': 'المساعد', 'fr': 'Assistant', 'en': 'AI Chat'},
    'nav_messages': {'ar': 'الرسائل', 'fr': 'Messages', 'en': 'Messages'},
    'nav_profile': {'ar': 'حسابي', 'fr': 'Profil', 'en': 'Profile'},
    'nav_admin': {'ar': 'الإدارة', 'fr': 'Admin', 'en': 'Admin'},
    'add_property': {'ar': 'أضف عقارك', 'fr': 'Publier', 'en': 'Post Ad'},
    'available_properties': {
      'ar': 'العقارات المتاحة في ولاية بشار',
      'fr': 'Biens disponibles a Bechar',
      'en': 'Available Properties in Bechar',
    },
    'promoted_badge': {'ar': 'إعلان ممول', 'fr': 'Sponsorise', 'en': 'Sponsored'},
    'search_hint': {
      'ar': 'ابحث بالاسم، الحي، أو الدائرة في بشار...',
      'fr': 'Rechercher par quartier, daira...',
      'en': 'Search by title, neighborhood, district...',
    },
    'all': {'ar': 'الكل', 'fr': 'Tout', 'en': 'All'},
    'reset_filters': {
      'ar': 'إعادة ضبط الفلاتر',
      'fr': 'Reinitialiser',
      'en': 'Reset Filters',
    },
    'no_results': {
      'ar': 'لا توجد عقارات مطابقة للمعايير المحددة',
      'fr': 'Aucun bien ne correspond aux criteres',
      'en': 'No properties match selected filters',
    },
    'signup_title': {
      'ar': 'إنشاء حساب جديد',
      'fr': 'Creer un compte',
      'en': 'Create Account',
    },
    'login_title': {
      'ar': 'تسجيل الدخول',
      'fr': 'Connexion',
      'en': 'Sign In',
    },
    'logout': {
      'ar': 'تسجيل الخروج',
      'fr': 'Deconnexion',
      'en': 'Log Out',
    },
    'ai_assistant': {
      'ar': 'المساعد الذكي للعقارات',
      'fr': 'Assistant Immobilier IA',
      'en': 'Property AI Assistant',
    },
    'open_maps': {
      'ar': 'عرض الموقع على الخريطة',
      'fr': 'Voir sur Google Maps',
      'en': 'View on Google Maps',
    },
    'welcome': {'ar': 'مرحباً،', 'fr': 'Bonjour,', 'en': 'Welcome,'},
    'home_subtitle': {
      'ar': 'عروض الكراء الشهري في ولاية بشار ودوائرها (بالدينار الجزائري)',
      'fr': 'Locations mensuelles dans la wilaya de Bechar (en DA)',
      'en': 'Monthly rentals across Wilaya Bechar (in DZD)',
    },
    'bechar_dairas': {
      'ar': 'دوائر ولاية بشار',
      'fr': 'Dairas de Bechar',
      'en': 'Bechar Districts',
    },
    'property_unit': {'ar': 'عقار', 'fr': 'biens', 'en': 'listings'},
    'refresh': {'ar': 'تحديث', 'fr': 'Actualiser', 'en': 'Refresh'},
    'filters_btn': {'ar': 'فلاتر', 'fr': 'Filtres', 'en': 'Filters'},
    'search_btn': {'ar': 'بحث', 'fr': 'Rechercher', 'en': 'Search'},
    'search_apply_btn': {
      'ar': 'بحث وتطبيق الفلاتر',
      'fr': 'Appliquer la recherche',
      'en': 'Search & Apply Filters',
    },
    'reset_btn': {'ar': 'إعادة ضبط', 'fr': 'Effacer', 'en': 'Reset'},
    'clear_all': {'ar': 'مسح الكل', 'fr': 'Tout effacer', 'en': 'Clear All'},
    'daira_bechar_label': {
      'ar': 'الدائرة (ولاية بشار)',
      'fr': 'Daira (Wilaya Bechar)',
      'en': 'District (Wilaya Bechar)',
    },
    'neighborhood_filter_hint': {
      'ar': 'الحي (اختياري، مثال: حي البدر، واكدة)',
      'fr': 'Quartier (optionnel, ex: Hay El Badr)',
      'en': 'Neighborhood (optional, e.g. Hay El Badr)',
    },
    'property_type': {
      'ar': 'نوع العقار',
      'fr': 'Type de bien',
      'en': 'Property Type',
    },
    'rooms_f_label': {
      'ar': 'عدد الغرف (نظام F)',
      'fr': 'Nombre de pieces (F)',
      'en': 'Rooms (F-Notation)',
    },
    'price_range_label': {
      'ar': 'نطاق السعر الشهري (دج)',
      'fr': 'Loyer mensuel (DA)',
      'en': 'Monthly Rent Range (DZD)',
    },
    'min_area_label': {
      'ar': 'الحد الأدنى للمساحة',
      'fr': 'Surface minimale',
      'en': 'Minimum Area',
    },
    'search_results': {
      'ar': 'نتائج البحث',
      'fr': 'Resultats',
      'en': 'Search Results',
    },
    'sqm_or_more': {
      'ar': 'م² فأكثر',
      'fr': 'm2 et plus',
      'en': 'sqm+',
    },
    'da_short': {'ar': 'دج', 'fr': 'DA', 'en': 'DZD'},
    'sqm_short': {'ar': 'م²', 'fr': 'm2', 'en': 'sqm'},
    'daira_prefix': {'ar': 'دائرة', 'fr': 'Daira', 'en': 'District'},
    'no_image': {
      'ar': 'لا توجد صورة مرفقة',
      'fr': 'Aucune photo jointe',
      'en': 'No image attached',
    },
    'translate_post': {
      'ar': 'ترجمة المنشور',
      'fr': 'Traduire l\'annonce',
      'en': 'Translate Post',
    },
    'show_original': {
      'ar': 'عرض النص الأصلي',
      'fr': 'Voir l\'original',
      'en': 'Show Original',
    },
    'monthly_rent': {
      'ar': 'الإيجار الشهري',
      'fr': 'Loyer mensuel',
      'en': 'Monthly Rent',
    },
    'bechar_dzd': {
      'ar': 'ولاية بشار - الدينار الجزائري',
      'fr': 'Wilaya de Bechar - Dinar Algerien',
      'en': 'Wilaya Bechar - Algerian Dinar',
    },
    'smart_price_analysis': {
      'ar': 'تحليل السعر الذكي (حسب قاعدة البيانات)',
      'fr': 'Analyse intelligente du prix',
      'en': 'Smart Price Analysis',
    },
    'specs_title': {'ar': 'المواصفات', 'fr': 'Caracteristiques', 'en': 'Specifications'},
    'rooms_notation_label': {'ar': 'صيغة الغرف', 'fr': 'Pieces', 'en': 'Rooms'},
    'furnished_label': {'ar': 'مفروش', 'fr': 'Meuble', 'en': 'Furnished'},
    'condition_label': {'ar': 'الحالة', 'fr': 'Etat', 'en': 'Condition'},
    'area_label': {'ar': 'المساحة', 'fr': 'Surface', 'en': 'Area'},
    'area_unspecified': {'ar': 'غير محددة', 'fr': 'Non specifiee', 'en': 'N/A'},
    'detailed_desc': {
      'ar': 'الوصف التفصيلي',
      'fr': 'Description detaillee',
      'en': 'Description',
    },
    'no_extra_desc': {
      'ar': 'لا يوجد وصف إضافي.',
      'fr': 'Aucune description supplementaire.',
      'en': 'No additional description.',
    },
    'owner_phone': {
      'ar': 'رقم هاتف المعلن',
      'fr': 'Telephone du proprietaire',
      'en': 'Owner Phone',
    },
    'stop_promo': {'ar': 'إيقاف الترويج', 'fr': 'Arreter promo', 'en': 'Stop Promo'},
    'promote_ad': {'ar': 'ترويج الإعلان', 'fr': 'Sponsoriser', 'en': 'Promote Ad'},
    'request_booking': {'ar': 'طلب حجز', 'fr': 'Reserver', 'en': 'Book Now'},
    'message_owner': {'ar': 'مراسلة', 'fr': 'Message', 'en': 'Message'},
    'booking_dialog_title': {
      'ar': 'طلب حجز عقار',
      'fr': 'Demande de reservation',
      'en': 'Booking Request',
    },
    'rent_months': {
      'ar': 'مدة الكراء (بالأشهر):',
      'fr': 'Duree (mois) :',
      'en': 'Duration (months):',
    },
    'months_unit': {'ar': 'شهر', 'fr': 'mois', 'en': 'months'},
    'cancel': {'ar': 'إلغاء', 'fr': 'Annuler', 'en': 'Cancel'},
    'confirm_booking': {'ar': 'تأكيد الطلب', 'fr': 'Confirmer', 'en': 'Confirm'},
    'send': {'ar': 'إرسال', 'fr': 'Envoyer', 'en': 'Send'},
    'settings_title': {'ar': 'الإعدادات', 'fr': 'Parametres', 'en': 'Settings'},
    'lang_and_ui': {
      'ar': 'اللغة والواجهة',
      'fr': 'Langue et interface',
      'en': 'Language & UI',
    },
    'notifications_section': {
      'ar': 'الإشعارات والتنبيهات',
      'fr': 'Notifications',
      'en': 'Notifications',
    },
    'new_bechar_alerts': {
      'ar': 'تنبيهات العقارات الجديدة في بشار',
      'fr': 'Alertes nouveaux biens a Bechar',
      'en': 'New Bechar property alerts',
    },
    'messages_booking_alerts': {
      'ar': 'إشعارات الرسائل وطلبات الحجز',
      'fr': 'Alertes messages et reservations',
      'en': 'Messages & booking alerts',
    },
    'about_app': {
      'ar': 'حول التطبيق',
      'fr': 'A propos',
      'en': 'About App',
    },
    'geo_scope': {
      'ar': 'النطاق الجغرافي',
      'fr': 'Zone couverte',
      'en': 'Coverage Area',
    },
    'bechar_08': {
      'ar': 'ولاية بشار (08)',
      'fr': 'Wilaya de Bechar (08)',
      'en': 'Wilaya Bechar (08)',
    },
    'app_version': {
      'ar': 'إصدار التطبيق',
      'fr': 'Version',
      'en': 'App Version',
    },
    'license_privacy': {
      'ar': 'معلومات الترخيص والخصوصية',
      'fr': 'Licence et confidentialite',
      'en': 'License & Privacy',
    },
    'favorites': {'ar': 'المفضلة', 'fr': 'Favoris', 'en': 'Favorites'},
    'my_ads': {'ar': 'إعلاناتي', 'fr': 'Mes annonces', 'en': 'My Ads'},
    'bookings': {'ar': 'الحجوزات', 'fr': 'Reservations', 'en': 'Bookings'},
    'add_new_property': {
      'ar': 'إضافة عقار جديد',
      'fr': 'Ajouter un bien',
      'en': 'Add New Property',
    },
    'manage_my_ads': {
      'ar': 'إدارة منشوراتي وإعلاناتي المدفوعة',
      'fr': 'Gerer mes annonces et promotions',
      'en': 'Manage My Ads & Promotions',
    },
    'saved_favorites': {
      'ar': 'العقارات المحفوظة في المفضلة',
      'fr': 'Biens enregistres en favoris',
      'en': 'Saved Favorite Properties',
    },
    'incoming_bookings': {
      'ar': 'طلبات الحجز الواردة',
      'fr': 'Demandes de reservation recues',
      'en': 'Incoming Booking Requests',
    },
    'my_bookings': {
      'ar': 'حجوزاتي',
      'fr': 'Mes reservations',
      'en': 'My Bookings',
    },
    'settings_and_lang': {
      'ar': 'الإعدادات واللغة',
      'fr': 'Parametres et langue',
      'en': 'Settings & Language',
    },
    'mark_all_read': {
      'ar': 'تحديد الكل كمقروء',
      'fr': 'Tout marquer comme lu',
      'en': 'Mark all as read',
    },
    'no_messages': {
      'ar': 'لا توجد رسائل حالياً',
      'fr': 'Aucun message pour le moment',
      'en': 'No messages yet',
    },
    'no_messages_sub': {
      'ar': 'عند مراسلة صاحب أي عقار في ولاية بشار ستظهر المحادثات هنا',
      'fr': 'Vos echanges avec les proprietaires apparaitront ici',
      'en': 'Conversations with Bechar property owners will appear here',
    },
    'ai_welcome': {
      'ar': 'مرحباً بك في المساعد الذكي لمنصة IJAR+ في ولاية بشار.\nيمكنك سؤالي عن الشقق، المنازل، المكاتب أو المحلات حسب السعر الشهري (بالدينار أو المليون)، المساحة، صيغة الغرف (مثل F3)، أو طلب تحليل متوسط الأسعار.',
      'fr': 'Bienvenue dans l\'assistant intelligent IJAR+ pour Bechar.\nDemandez des appartements, maisons ou locaux selon votre budget (DA), surface, pieces (F2/F3) ou demandez une analyse des prix.',
      'en': 'Welcome to the IJAR+ Smart Assistant for Bechar.\nAsk for apartments, houses, offices, or shops by monthly budget (DZD), area, rooms (F2/F3), or request a market price analysis.',
    },
    'ai_input_hint': {
      'ar': 'اسأل عن عقار أو اطلب تحليلاً...',
      'fr': 'Posez une question ou filtrez...',
      'en': 'Ask about a property or analysis...',
    },
    'admin_dashboard': {
      'ar': 'لوحة تحكم الأدمن',
      'fr': 'Tableau de bord Admin',
      'en': 'Admin Dashboard',
    },
    'tab_properties': {'ar': 'العقارات', 'fr': 'Biens', 'en': 'Properties'},
    'tab_users': {'ar': 'الحسابات', 'fr': 'Comptes', 'en': 'Users'},
    'tab_bookings': {'ar': 'الحجوزات', 'fr': 'Reservations', 'en': 'Bookings'},
    'tab_messages': {'ar': 'الرسائل', 'fr': 'Messages', 'en': 'Messages'},
    'full_name': {'ar': 'الاسم الكامل', 'fr': 'Nom complet', 'en': 'Full Name'},
    'email': {'ar': 'البريد الإلكتروني', 'fr': 'E-mail', 'en': 'Email'},
    'phone': {'ar': 'رقم الهاتف', 'fr': 'Telephone', 'en': 'Phone'},
    'password': {'ar': 'كلمة المرور', 'fr': 'Mot de passe', 'en': 'Password'},
    'sign_in_btn': {'ar': 'دخول', 'fr': 'Se connecter', 'en': 'Sign In'},
    'create_account_btn': {
      'ar': 'إنشاء الحساب',
      'fr': 'Creer le compte',
      'en': 'Create Account',
    },
    'have_account': {
      'ar': 'لديك حساب بالفعل؟',
      'fr': 'Deja un compte ?',
      'en': 'Already have an account?',
    },
    'no_account': {
      'ar': 'ليس لديك حساب بعد؟',
      'fr': 'Pas encore de compte ?',
      'en': 'Don\'t have an account?',
    },
    'add_property_title': {
      'ar': 'إضافة عقار في بشار',
      'fr': 'Publier un bien a Bechar',
      'en': 'Post Property in Bechar',
    },
    'edit_property_title': {
      'ar': 'تعديل الإعلان',
      'fr': 'Modifier l\'annonce',
      'en': 'Edit Listing',
    },
    'avg_price_btn': {
      'ar': 'متوسط السعر',
      'fr': 'Prix moyen',
      'en': 'Avg Price',
    },
    'smart_desc_btn': {
      'ar': 'وصف ذكي',
      'fr': 'Description IA',
      'en': 'Smart Desc',
    },
    'publish_now': {
      'ar': 'نشر الإعلان الآن',
      'fr': 'Publier l\'annonce',
      'en': 'Publish Listing',
    },
    'save_changes': {
      'ar': 'حفظ التعديلات',
      'fr': 'Enregistrer',
      'en': 'Save Changes',
    },
  };
}
