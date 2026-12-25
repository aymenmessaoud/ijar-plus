import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../models/property.dart';
import '../models/user.dart';

/// Provides verified baseline data for Wilaya Bechar (Algeria), combining:
/// 1) 5 real public Ouedkniss listings, and
/// 2) 14 representative listings (one per district) from dataset_immobilie.xlsx,
/// along with initial role accounts for local database seeding.
class MockDataProvider {
  /// Hashes a plain-text password using SHA-256 for secure local storage.
  static String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  /// Initial role accounts seeded into SQLite on first launch.
  /// Owner account (id: 2) starts verified so the blue verification badge
  /// can be demonstrated immediately and toggled by Admin in the dashboard.
  static List<User> getInitialUsers() {
    final now = DateTime.now();
    return [
      User(
        id: 1,
        email: 'admin@ijarplus.dz',
        password: hashPassword('admin123'),
        name: 'مدير المنصة - بشار',
        role: 'admin',
        phone: '0660 00 00 01',
        isVerified: true,
        createdAt: now,
      ),
      User(
        id: 2,
        email: 'owner@ijarplus.dz',
        password: hashPassword('owner123'),
        name: 'محمد بن علي (مؤجر)',
        role: 'owner',
        phone: '0672 51 83 97',
        isVerified: true,
        createdAt: now,
      ),
      User(
        id: 3,
        email: 'tenant@ijarplus.dz',
        password: hashPassword('tenant123'),
        name: 'يوسف منصوري (مستأجر)',
        role: 'tenant',
        phone: '0674 27 58 21',
        isVerified: false,
        createdAt: now,
      ),
    ];
  }

  /// Returns all 19 baseline Bechar listings:
  /// - 5 Ouedkniss real listings
  /// - 14 district-representative listings from dataset_immobilie.xlsx
  static List<Property> getInitialProperties() {
    final now = DateTime.now();
    return [
      // --- 5 Ouedkniss listings ---
      Property(
        id: 'ok_d58691523',
        title: 'كراء فيلا طابق أرضي مكتملة بحي البدر',
        wilaya: 'بشار',
        daira: 'بشار',
        neighborhood: 'حي البدر',
        locationUrl: 'https://www.google.com/maps/search/?api=1&query=Hay+El+Badr+Bechar+Algeria',
        price: 30000,
        area: 177,
        bedrooms: 3,
        bathrooms: 1,
        type: 'فيلا',
        condition: 'جيدة',
        furnished: 'لا',
        description:
            'فيلا في الطابق الأرضي بمساحة 177 متر مربع بحي البدر بشار. مكتملة وتتوفر على جميع الخدمات الأساسية: الماء، الغاز، الكهرباء، خزان ماء، تدفئة مركزية، مكيف هواء وحديقة.',
        phone: '0672 51 83 97',
        images: [
          'https://cdn8.ouedkniss.com/1600/medias/announcements/images/jZ25Xv/8IdHmK9HWgfMX1gM6UYi0bDxohuECl2dLnwdSNtD.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 1)),
        ownerId: '2',
        isPromoted: true,
        promotedUntil: now.add(const Duration(days: 30)),
        viewsCount: 142,
      ),
      Property(
        id: 'ok_d41797936',
        title: 'كراء شقة عصرية مجهزة F3 في بشار',
        wilaya: 'بشار',
        daira: 'بشار',
        neighborhood: 'وسط المدينة',
        locationUrl: 'https://www.google.com/maps/search/?api=1&query=Bechar+Centre+Algeria',
        price: 60000,
        area: 100,
        bedrooms: 3,
        bathrooms: 1,
        type: 'شقة',
        condition: 'جيدة',
        furnished: 'نعم',
        description:
            'شقة عصرية مجهزة بالكامل في الطابق الأول بمساحة 100 متر مربع، مكونة من 3 غرف (F3). تتوفر على حديقة، مرآب للسيارات، كاميرات مراقبة، كهرباء وغاز وماء.',
        phone: '0675 38 13 78',
        images: [
          'https://cdn8.ouedkniss.com/1600/medias/announcements/images/P103Rn/OdyQFDUPFUxhWms1LTwzfyAwC0XgfrpRn1BO1xur.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 2)),
        ownerId: '2',
        isPromoted: true,
        promotedUntil: now.add(const Duration(days: 15)),
        viewsCount: 98,
      ),
      Property(
        id: 'ok_d50332948',
        title: 'كراء شقة F2 مفروشة بحي الفتح (صبان)',
        wilaya: 'بشار',
        daira: 'بشار',
        neighborhood: 'حي الفتح (صبان)',
        locationUrl: 'https://www.google.com/maps/search/?api=1&query=Hay+El+Fateh+Bechar+Algeria',
        price: 0,
        area: 0,
        bedrooms: 2,
        bathrooms: 1,
        type: 'شقة',
        condition: 'جيدة',
        furnished: 'نعم',
        description:
            'شقة F2 نظيفة ومؤثثة في الطابق الأول بترقية عقارية قرب محطة سوغرال ومسجد الهدى. مجهزة بغسالة أوتوماتيكية، مكيف، ثلاجة، سخان ماء، تلفاز 43 بوصة وموقد، مع توفر الماء 24/24.',
        phone: '0674 27 58 21',
        images: [
          'https://cdn9.ouedkniss.com/1600/medias/announcements/images/gKPml/Xmm68ZHJ1L0zAu61cvl33OyJW170FdXIbcklgjXz.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 3)),
        ownerId: '2',
        viewsCount: 64,
      ),
      Property(
        id: 'ok_d32423729',
        title: 'كراء شقة F3 في واكدة بشار',
        wilaya: 'بشار',
        daira: 'بشار',
        neighborhood: 'واكدة',
        locationUrl: 'https://www.google.com/maps/search/?api=1&query=Ouakda+Bechar+Algeria',
        price: 0,
        area: 0,
        bedrooms: 3,
        bathrooms: 1,
        type: 'شقة',
        condition: 'متوسطة',
        furnished: 'لا',
        description:
            'شقة F3 للكراء الشهري في حي واكدة ببلدية بشار، تتوفر على التوصيلات الأساسية من غاز وماء وكهرباء.',
        phone: '0660 91 16 15',
        images: const [
          'assets/images/properties/apt_exterior.jpg',
          'assets/images/properties/interior_1.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 4)),
        ownerId: '2',
        viewsCount: 41,
      ),
      Property(
        id: 'ok_d58445694',
        title: 'كراء شقة F3 بوسط مدينة تاغيت',
        wilaya: 'بشار',
        daira: 'تاغيت',
        neighborhood: 'وسط تاغيت',
        locationUrl: 'https://www.google.com/maps/search/?api=1&query=Taghit+Bechar+Algeria',
        price: 0,
        area: 0,
        bedrooms: 3,
        bathrooms: 1,
        type: 'شقة',
        condition: 'جيدة',
        furnished: 'لا',
        description:
            'شقة F3 في ترقية عقارية بوسط مدينة تاغيت بجانب فندق الساورة، موقع هادئ ومناسب للعائلات والزوار.',
        phone: '0674 77 65 80',
        images: [
          'https://cdn7.ouedkniss.com/1600/medias/announcements/images/yrYJzW/mfjlUIgxt0SK0X0ilHUDQuenjJAtkxiAQAjU8lUb.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 5)),
        ownerId: '2',
        viewsCount: 77,
      ),

      // --- 14 District Listings from dataset_immobilie.xlsx (1 per district) ---
      _datasetProperty(
        id: 'ds_01',
        type: 'منزل',
        neighborhood: 'وسط المدينة',
        area: 145,
        rooms: 5,
        condition: 'جيدة',
        furnished: 'لا',
        price: 40000,
        images: const [
          'assets/images/properties/ground_house_ext.jpg',
          'assets/images/properties/interior_1.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 6)),
      ),
      _datasetProperty(
        id: 'ds_02',
        type: 'محل تجاري',
        neighborhood: 'دبدابة',
        area: 25,
        rooms: 1,
        condition: 'جيدة',
        furnished: 'لا',
        price: 64000,
        images: const ['assets/images/properties/apt_entrance.jpg'],
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      _datasetProperty(
        id: 'ds_03',
        type: 'شقة',
        neighborhood: 'حي 220 مسكن',
        area: 85,
        rooms: 3,
        condition: 'جيدة',
        furnished: 'لا',
        price: 28000,
        images: const [
          'assets/images/properties/hay_600.jpg',
          'assets/images/properties/interior_2.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 8)),
      ),
      _datasetProperty(
        id: 'ds_04',
        type: 'منزل',
        neighborhood: 'حي الارصاد الجوية',
        area: 100,
        rooms: 5,
        condition: 'جيدة',
        furnished: 'نعم',
        price: 40000,
        images: const [
          'assets/images/properties/two_floor_house.jpg',
          'assets/images/properties/interior_3.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 9)),
      ),
      _datasetProperty(
        id: 'ds_05',
        type: 'مكتب',
        neighborhood: 'حي البدر',
        area: 35,
        rooms: 3,
        condition: 'متوسطة',
        furnished: 'لا',
        price: 48000,
        images: const ['assets/images/properties/apt_entrance.jpg'],
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      _datasetProperty(
        id: 'ds_06',
        type: 'محل تجاري',
        neighborhood: 'المنطقة الزرقاء',
        area: 45,
        rooms: 1,
        condition: 'جيدة',
        furnished: 'لا',
        price: 70000,
        images: const ['assets/images/properties/blue_zone.jpg'],
        createdAt: now.subtract(const Duration(days: 11)),
      ),
      _datasetProperty(
        id: 'ds_07',
        type: 'شقة',
        neighborhood: 'حي السلام',
        area: 95,
        rooms: 2,
        condition: 'متوسطة',
        furnished: 'لا',
        price: 20000,
        images: const [
          'assets/images/properties/apt_exterior.jpg',
          'assets/images/properties/interior_2.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      _datasetProperty(
        id: 'ds_08',
        type: 'شقة',
        neighborhood: 'حي الانارة',
        area: 80,
        rooms: 2,
        condition: 'جيدة',
        furnished: 'لا',
        price: 20000,
        images: const [
          'assets/images/properties/hay_600.jpg',
          'assets/images/properties/interior_1.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 13)),
      ),
      _datasetProperty(
        id: 'ds_09',
        type: 'منزل',
        neighborhood: 'بشار الجديد',
        area: 45,
        rooms: 4,
        condition: 'جيدة',
        furnished: 'لا',
        price: 28000,
        images: const [
          'assets/images/properties/ground_house_ext.jpg',
          'assets/images/properties/interior_3.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 14)),
      ),
      _datasetProperty(
        id: 'ds_10',
        type: 'محل تجاري',
        neighborhood: 'حي 1500 مسكن',
        area: 35,
        rooms: 1,
        condition: 'متوسطة',
        furnished: 'لا',
        price: 35000,
        images: const ['assets/images/properties/blue_zone.jpg'],
        createdAt: now.subtract(const Duration(days: 15)),
      ),
      _datasetProperty(
        id: 'ds_11',
        type: 'مكتب',
        neighborhood: 'الحي الجامعي',
        area: 30,
        rooms: 1,
        condition: 'جيدة',
        furnished: 'لا',
        price: 35000,
        images: const ['assets/images/properties/apt_entrance.jpg'],
        createdAt: now.subtract(const Duration(days: 16)),
      ),
      _datasetProperty(
        id: 'ds_12',
        type: 'منزل',
        neighborhood: 'حي النور',
        area: 130,
        rooms: 5,
        condition: 'جيدة',
        furnished: 'لا',
        price: 30000,
        images: const [
          'assets/images/properties/two_floor_house.jpg',
          'assets/images/properties/interior_1.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 17)),
      ),
      _datasetProperty(
        id: 'ds_13',
        type: 'شقة',
        neighborhood: 'حي 400 مسكن',
        area: 85,
        rooms: 2,
        condition: 'جيدة',
        furnished: 'لا',
        price: 25000,
        images: const [
          'assets/images/properties/apt_exterior.jpg',
          'assets/images/properties/interior_3.jpg',
        ],
        createdAt: now.subtract(const Duration(days: 18)),
      ),
      _datasetProperty(
        id: 'ds_14',
        type: 'محل تجاري',
        neighborhood: 'واكدة',
        area: 80,
        rooms: 1,
        condition: 'جيدة',
        furnished: 'لا',
        price: 35000,
        images: const ['assets/images/properties/ground_house_ext.jpg'],
        createdAt: now.subtract(const Duration(days: 19)),
      ),
    ];
  }

  static Property _datasetProperty({
    required String id,
    required String type,
    required String neighborhood,
    required double area,
    required int rooms,
    required String condition,
    required String furnished,
    required double price,
    required List<String> images,
    required DateTime createdAt,
  }) {
    final isRes = type == 'شقة' || type == 'منزل' || type == 'فيلا';
    final roomLabel = isRes ? ' F$rooms' : '';
    final furnLabel = furnished == 'نعم' ? 'مفروش' : 'غير مفروش';
    final query = Uri.encodeComponent('$neighborhood بشار الجزائر');

    return Property(
      id: id,
      title: 'كراء $type$roomLabel في $neighborhood',
      wilaya: 'بشار',
      daira: 'بشار',
      neighborhood: neighborhood,
      locationUrl: 'https://www.google.com/maps/search/?api=1&query=$query',
      price: price,
      area: area,
      bedrooms: rooms,
      bathrooms: 1,
      type: type,
      condition: condition,
      furnished: furnished,
      description:
          '$type للكراء الشهري في $neighborhood بمدينة بشار. المساحة ${area.toInt()} م²، الحالة: $condition، العقار $furnLabel.',
      phone: '0672 51 83 97',
      images: images,
      createdAt: createdAt,
      ownerId: '2',
      viewsCount: 15,
    );
  }
}
