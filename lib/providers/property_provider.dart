import 'package:flutter/foundation.dart';
import '../models/property.dart';
import '../models/booking.dart';
import '../models/message.dart';
import '../services/database_helper.dart';
import '../services/mock_data_provider.dart';

/// Central state manager for Bechar property listings, stackable search filters,
/// paid promotions, rental bookings, and user messages backed by SQLite.
class PropertyProvider extends ChangeNotifier {
  List<Property> _properties = [];
  List<Booking> _bookings = [];
  List<ChatMessage> _messages = [];
  bool _isLoading = false;

  // Stackable search filters (any combination can be active simultaneously)
  String _searchQuery = '';
  String _selectedDaira = 'الكل';
  String _neighborhoodFilter = '';
  String _selectedType = 'الكل';
  int _selectedRooms = 0; // 0 = All, 1..6 = F1..F6
  double _minPrice = 0;
  double _maxPrice = 150000;
  double _minArea = 0;

  List<Property> get properties => List.unmodifiable(_properties);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;

  String get searchQuery => _searchQuery;
  String get selectedDaira => _selectedDaira;
  String get neighborhoodFilter => _neighborhoodFilter;
  String get selectedType => _selectedType;
  int get selectedRooms => _selectedRooms;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;
  double get minArea => _minArea;

  PropertyProvider() {
    loadProperties();
  }

  /// Loads properties from SQLite (falling back to Bechar seed data on Web).
  /// Active promoted ads are always sorted before regular listings.
  Future<void> loadProperties() async {
    _isLoading = true;
    notifyListeners();

    try {
      final dbProps = await DatabaseHelper.instance.getProperties();
      if (dbProps.isNotEmpty) {
        _properties = dbProps;
      } else {
        _properties = List.from(MockDataProvider.getInitialProperties());
      }
      _sortProperties();
    } catch (e) {
      debugPrint('Failed to load properties: $e');
      if (_properties.isEmpty) {
        _properties = List.from(MockDataProvider.getInitialProperties());
        _sortProperties();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Pull-to-refresh helper for screens.
  Future<void> refreshAll({int? userId, bool isAdmin = false}) async {
    await loadProperties();
    await loadBookings();
    if (userId != null) {
      await loadMessages(userId: userId, isAdmin: isAdmin);
    }
  }

  void _sortProperties() {
    _properties.sort((a, b) {
      final aPromo = a.isPromotionActive ? 1 : 0;
      final bPromo = b.isPromotionActive ? 1 : 0;
      if (aPromo != bPromo) return bPromo.compareTo(aPromo);
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  /// Applies all active filters cumulatively (stackable).
  /// If only one filter is set, only that filter restricts the list.
  List<Property> get filteredProperties {
    return _properties.where((prop) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final match = prop.title.toLowerCase().contains(q) ||
            prop.daira.toLowerCase().contains(q) ||
            prop.neighborhood.toLowerCase().contains(q) ||
            prop.type.toLowerCase().contains(q) ||
            prop.description.toLowerCase().contains(q) ||
            prop.roomNotation.toLowerCase().contains(q);
        if (!match) return false;
      }

      if (_selectedDaira != 'الكل' && prop.daira != _selectedDaira) {
        return false;
      }

      if (_neighborhoodFilter.isNotEmpty &&
          !prop.neighborhood.toLowerCase().contains(_neighborhoodFilter.toLowerCase())) {
        return false;
      }

      if (_selectedType != 'الكل' && prop.type != _selectedType) {
        return false;
      }

      if (_selectedRooms > 0) {
        if (_selectedRooms >= 5) {
          if (prop.bedrooms < 5) return false;
        } else if (prop.bedrooms != _selectedRooms) {
          return false;
        }
      }

      if (_minPrice > 0 && prop.price > 0 && prop.price < _minPrice) {
        return false;
      }

      if (_maxPrice < 150000 && prop.price > 0 && prop.price > _maxPrice) {
        return false;
      }

      if (_minArea > 0 && prop.area > 0 && prop.area < _minArea) {
        return false;
      }

      return true;
    }).toList();
  }

  List<Property> get promotedProperties =>
      _properties.where((p) => p.isPromotionActive).toList();

  List<Property> get favoriteProperties =>
      _properties.where((p) => p.isFavorite).toList();

  List<Property> getPropertiesByOwner(String ownerId) =>
      _properties.where((p) => p.ownerId == ownerId).toList();

  int get activeFilterCount {
    int count = 0;
    if (_searchQuery.isNotEmpty) count++;
    if (_selectedDaira != 'الكل') count++;
    if (_neighborhoodFilter.isNotEmpty) count++;
    if (_selectedType != 'الكل') count++;
    if (_selectedRooms > 0) count++;
    if (_minPrice > 0 || _maxPrice < 150000) count++;
    if (_minArea > 0) count++;
    return count;
  }

  Future<void> addProperty(Property property) async {
    await DatabaseHelper.instance.insertProperty(property);
    _properties.insert(0, property);
    _sortProperties();
    notifyListeners();
  }

  Future<void> updateProperty(Property property) async {
    await DatabaseHelper.instance.updateProperty(property);
    final index = _properties.indexWhere((p) => p.id == property.id);
    if (index != -1) {
      _properties[index] = property;
      _sortProperties();
      notifyListeners();
    }
  }

  Future<void> deleteProperty(String id) async {
    await DatabaseHelper.instance.deleteProperty(id);
    _properties.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final index = _properties.indexWhere((p) => p.id == id);
    if (index != -1) {
      final updated = _properties[index].copyWith(isFavorite: !_properties[index].isFavorite);
      _properties[index] = updated;
      await DatabaseHelper.instance.updateProperty(updated);
      notifyListeners();
    }
  }

  /// Activates or cancels a paid promotion for a property listing.
  Future<void> setPromotionStatus(String propertyId, {required bool promote, int days = 15}) async {
    final index = _properties.indexWhere((p) => p.id == propertyId);
    if (index == -1) return;
    final current = _properties[index];
    final updated = current.copyWith(
      isPromoted: promote,
      promotedUntil: promote ? DateTime.now().add(Duration(days: days)) : null,
      viewsCount: promote ? current.viewsCount + 25 : current.viewsCount,
    );
    _properties[index] = updated;
    await DatabaseHelper.instance.updateProperty(updated);
    _sortProperties();
    notifyListeners();
  }

  // -------------------- Filter Setters --------------------

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedDaira(String daira) {
    _selectedDaira = daira;
    notifyListeners();
  }

  void setNeighborhoodFilter(String neighborhood) {
    _neighborhoodFilter = neighborhood;
    notifyListeners();
  }

  void setSelectedType(String type) {
    _selectedType = type;
    notifyListeners();
  }

  void setSelectedRooms(int rooms) {
    _selectedRooms = rooms;
    notifyListeners();
  }

  void setPriceRange(double min, double max) {
    _minPrice = min;
    _maxPrice = max;
    notifyListeners();
  }

  void setMinArea(double area) {
    _minArea = area;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedDaira = 'الكل';
    _neighborhoodFilter = '';
    _selectedType = 'الكل';
    _selectedRooms = 0;
    _minPrice = 0;
    _maxPrice = 150000;
    _minArea = 0;
    notifyListeners();
  }

  // -------------------- Bookings --------------------

  Future<void> loadBookings() async {
    _bookings = await DatabaseHelper.instance.getBookings();
    notifyListeners();
  }

  Future<void> createBooking(Booking booking) async {
    final id = await DatabaseHelper.instance.insertBooking(booking);
    _bookings.insert(
      0,
      Booking(
        id: id,
        propertyId: booking.propertyId,
        propertyTitle: booking.propertyTitle,
        tenantId: booking.tenantId,
        tenantName: booking.tenantName,
        ownerId: booking.ownerId,
        startDate: booking.startDate,
        months: booking.months,
        totalPrice: booking.totalPrice,
        notes: booking.notes,
        status: booking.status,
        createdAt: booking.createdAt,
      ),
    );
    notifyListeners();
  }

  Future<void> updateBookingStatus(int bookingId, String status) async {
    await DatabaseHelper.instance.updateBookingStatus(bookingId, status);
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final old = _bookings[idx];
      _bookings[idx] = Booking(
        id: old.id,
        propertyId: old.propertyId,
        propertyTitle: old.propertyTitle,
        tenantId: old.tenantId,
        tenantName: old.tenantName,
        ownerId: old.ownerId,
        startDate: old.startDate,
        months: old.months,
        totalPrice: old.totalPrice,
        notes: old.notes,
        status: status,
        createdAt: old.createdAt,
      );
      notifyListeners();
    }
  }

  // -------------------- Messages --------------------

  Future<void> loadMessages({required int userId, bool isAdmin = false}) async {
    _messages = isAdmin
        ? await DatabaseHelper.instance.getAllMessages()
        : await DatabaseHelper.instance.getMessagesForUser(userId);
    notifyListeners();
  }

  Future<void> sendMessage(ChatMessage msg) async {
    final id = await DatabaseHelper.instance.insertMessage(msg);
    _messages.insert(
      0,
      ChatMessage(
        id: id,
        propertyId: msg.propertyId,
        propertyTitle: msg.propertyTitle,
        senderId: msg.senderId,
        senderName: msg.senderName,
        receiverId: msg.receiverId,
        receiverName: msg.receiverName,
        content: msg.content,
        createdAt: msg.createdAt,
        isRead: msg.isRead,
      ),
    );
    notifyListeners();
  }

  Future<void> markAllMessagesRead(int userId) async {
    await DatabaseHelper.instance.markMessagesAsRead(userId);
    await loadMessages(userId: userId);
  }
}
