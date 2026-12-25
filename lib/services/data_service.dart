import '../models/property.dart';
import '../models/user.dart';
import 'database_helper.dart';
import 'mock_data_provider.dart';

class DataService {
  static final DataService _instance = DataService._();
  factory DataService() => _instance;
  final DatabaseHelper _db = DatabaseHelper.instance;

  DataService._();

  Future<List<Property>> getAllProperties() async {
    final dbProps = await _db.getProperties();
    if (dbProps.isNotEmpty) {
      return dbProps;
    }
    return MockDataProvider.getInitialProperties();
  }

  Future<Property?> getPropertyById(String id) async {
    final fromDb = await _db.getPropertyById(id);
    if (fromDb != null) return fromDb;
    try {
      return MockDataProvider.getInitialProperties().firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addProperty(Property property) async {
    await _db.insertProperty(property);
  }

  Future<void> updateProperty(Property property) async {
    await _db.updateProperty(property);
  }

  Future<void> deleteProperty(String id) async {
    await _db.deleteProperty(id);
  }

  Future<User?> authenticate(String email, String password) async {
    final user = await _db.getUserByEmail(email);
    if (user != null && user.password == password) {
      return user;
    }
    return null;
  }
}
