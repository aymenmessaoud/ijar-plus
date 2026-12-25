import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/database_helper.dart';
import '../services/mock_data_provider.dart';

/// Manages user authentication, persistent login state, role-based access control,
/// and admin-controlled blue verification badges.
class AuthProvider extends ChangeNotifier {
  static const String _prefUserIdKey = 'logged_in_user_id';
  static const String _prefHasAccountHistoryKey = 'has_account_history';

  User? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _hasAccountHistory = false;
  List<User> _allUsers = [];
  final Set<int> _verifiedUserIds = {1, 2};

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get shouldShowSignupFirst => !_hasAccountHistory;
  List<User> get allUsers => List.unmodifiable(_allUsers);

  /// Returns whether a property owner (by string ownerId) holds a verified badge.
  bool isOwnerVerified(String ownerId) {
    final parsed = int.tryParse(ownerId);
    if (parsed == null) return false;
    return _verifiedUserIds.contains(parsed);
  }

  /// Restores the saved session and verified-users cache at app startup.
  Future<void> initializeSession() async {
    if (_isInitialized) return;
    try {
      await _syncVerifiedCache();
      final prefs = await SharedPreferences.getInstance();
      _hasAccountHistory = prefs.getBool(_prefHasAccountHistoryKey) ?? false;
      final savedUserId = prefs.getInt(_prefUserIdKey);

      if (savedUserId != null) {
        final dbUser = await DatabaseHelper.instance.getUserById(savedUserId);
        if (dbUser != null) {
          _currentUser = dbUser;
        } else if (kIsWeb) {
          final fallback = MockDataProvider.getInitialUsers()
              .where((u) => u.id == savedUserId)
              .toList();
          if (fallback.isNotEmpty) {
            _currentUser = fallback.first;
          }
        }
      }
    } catch (e) {
      debugPrint('Session restore error: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> _syncVerifiedCache() async {
    final users = await DatabaseHelper.instance.getAllUsers();
    if (users.isNotEmpty) {
      _allUsers = users;
      _verifiedUserIds
        ..clear()
        ..addAll(users.where((u) => u.isVerified).map((u) => u.id));
    }
  }

  /// Authenticates an existing user against SQLite (and demo accounts on Web).
  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final cleanEmail = email.trim().toLowerCase();
      final cleanPassword = password.trim();
      final hashed = MockDataProvider.hashPassword(cleanPassword);

      User? user = await DatabaseHelper.instance.getUserByEmail(cleanEmail);
      if (user == null && kIsWeb) {
        final demoMatches = MockDataProvider.getInitialUsers()
            .where((u) => u.email.toLowerCase() == cleanEmail)
            .toList();
        if (demoMatches.isNotEmpty) user = demoMatches.first;
      }

      if (user == null) {
        _isLoading = false;
        notifyListeners();
        return 'البريد الإلكتروني غير مسجل';
      }

      if (user.password != hashed && user.password != cleanPassword) {
        _isLoading = false;
        notifyListeners();
        return 'كلمة المرور غير صحيحة';
      }

      _currentUser = user;
      _hasAccountHistory = true;
      await _persistSession(user.id);
      await _syncVerifiedCache();
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'حدث خطأ أثناء تسجيل الدخول';
    }
  }

  /// Registers a new owner or tenant account in SQLite and persists the session.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final cleanEmail = email.trim().toLowerCase();
      final existing = await DatabaseHelper.instance.getUserByEmail(cleanEmail);
      if (existing != null) {
        _isLoading = false;
        notifyListeners();
        return 'هذا البريد الإلكتروني مستخدم بالفعل';
      }

      final newUser = User(
        id: 0,
        name: name.trim(),
        email: cleanEmail,
        password: MockDataProvider.hashPassword(password.trim()),
        role: role,
        phone: phone?.trim(),
        isVerified: false,
        createdAt: DateTime.now(),
      );

      final insertedId = await DatabaseHelper.instance.insertUser(newUser);
      _currentUser = newUser.copyWith(id: insertedId);
      _hasAccountHistory = true;
      await _persistSession(insertedId);

      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'تعذر إنشاء الحساب، يرجى التحقق من البيانات';
    }
  }

  Future<void> _persistSession(int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefUserIdKey, userId);
      await prefs.setBool(_prefHasAccountHistoryKey, true);
    } catch (_) {}
  }

  /// Logs out the active user and clears the stored session ID while preserving
  /// account history so the user stays logged out across app restarts.
  Future<void> logout() async {
    _currentUser = null;
    _hasAccountHistory = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefUserIdKey);
      await prefs.setBool(_prefHasAccountHistoryKey, true);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? phone}) async {
    if (_currentUser == null) return;
    final updated = _currentUser!.copyWith(
      name: name?.trim(),
      phone: phone?.trim(),
    );
    _currentUser = updated;
    await DatabaseHelper.instance.updateUser(updated);
    notifyListeners();
  }

  /// Loads all registered users for the Admin moderation dashboard.
  Future<void> loadAllUsers() async {
    _allUsers = await DatabaseHelper.instance.getAllUsers();
    _verifiedUserIds
      ..clear()
      ..addAll(_allUsers.where((u) => u.isVerified).map((u) => u.id));
    notifyListeners();
  }

  /// Toggles the blue verification badge for a user account (Admin only).
  Future<void> toggleUserVerification(int userId) async {
    final idx = _allUsers.indexWhere((u) => u.id == userId);
    final currentStatus = idx != -1
        ? _allUsers[idx].isVerified
        : _verifiedUserIds.contains(userId);
    final nextStatus = !currentStatus;

    await DatabaseHelper.instance.setUserVerified(userId, nextStatus);
    if (nextStatus) {
      _verifiedUserIds.add(userId);
    } else {
      _verifiedUserIds.remove(userId);
    }

    if (idx != -1) {
      _allUsers[idx] = _allUsers[idx].copyWith(isVerified: nextStatus);
    }
    if (_currentUser?.id == userId) {
      _currentUser = _currentUser!.copyWith(isVerified: nextStatus);
    }
    notifyListeners();
  }

  /// Deletes a user account (Admin only; cannot delete self).
  Future<void> deleteUserById(int userId) async {
    if (_currentUser?.id == userId) return;
    await DatabaseHelper.instance.deleteUser(userId);
    _allUsers.removeWhere((u) => u.id == userId);
    _verifiedUserIds.remove(userId);
    notifyListeners();
  }
}
