import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-only accounts for the CampusMart UI prototype.
class AuthStore extends ChangeNotifier {
  AuthStore._();
  static final AuthStore instance = AuthStore._();

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  // Keep existing keys so previously registered accounts and sessions survive.
  static const _accountsKey = 'campusmart_demo_accounts_v1';
  static const _sessionKey = 'campusmart_demo_session_v1';
  static const _sellerNameKey = 'campusmart_demo_name_v1';
  static const _buyerNameKey = 'campusmart_buyer_name_v1';

  static const sellerEmail = 'seller@campusmart.app';
  static const buyerEmail = 'buyer@campusmart.app';
  static const _legacySellerEmail = 'demo@campusmart.app';
  // Retained for previous patches that reference this constant.
  static const demoEmail = sellerEmail;

  final Map<String, Map<String, String>> _accounts = {};
  String? _email;
  String _sellerName = 'Campus Seller';
  String _buyerName = 'Campus Buyer';

  bool get isSignedIn => _email != null;
  String get email => _email ?? '';
  String get role {
    if (_email == sellerEmail || _email == _legacySellerEmail) return 'Seller';
    if (_email == buyerEmail) return 'Buyer';
    return _accounts[_email]?['role'] ?? 'Seller';
  }
  bool get canPost => isSignedIn && role == 'Seller';
  String get displayName {
    if (_email == sellerEmail || _email == _legacySellerEmail) return _sellerName;
    if (_email == buyerEmail) return _buyerName;
    return _accounts[_email]?['name'] ?? 'Campus User';
  }

  Future<void> load() async {
    try {
      final raw = await _prefs.getString(_accountsKey);
      if (raw != null) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _accounts
          ..clear()
          ..addAll(data.map((key, value) => MapEntry(
            key,
            Map<String, String>.from(value as Map),
          )));
      }
      _sellerName = await _prefs.getString(_sellerNameKey) ?? 'Campus Seller';
      _buyerName = await _prefs.getString(_buyerNameKey) ?? 'Campus Buyer';
      final session = await _prefs.getString(_sessionKey);
      if (session == sellerEmail || session == _legacySellerEmail) {
        _email = sellerEmail;
      } else if (session == buyerEmail || _accounts.containsKey(session)) {
        _email = session;
      } else {
        _email = null;
      }
    } catch (error) {
      debugPrint('Unable to load account: $error');
      _email = null;
    }
    notifyListeners();
  }

  String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  String _salt() {
    final random = Random.secure();
    return List<int>.generate(16, (_) => random.nextInt(256))
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  Future<String?> register(
    String name, String email, String password, {
    String role = 'Buyer',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedName = name.trim();
    if (normalizedName.isEmpty || !normalizedEmail.contains('@')) {
      return 'Enter your name and a valid email.';
    }
    if (password.length < 6) return 'Use at least 6 characters.';
    if (_accounts.containsKey(normalizedEmail) ||
        normalizedEmail == sellerEmail ||
        normalizedEmail == buyerEmail ||
        normalizedEmail == _legacySellerEmail) {
      return 'An account with this email already exists.';
    }
    final salt = _salt();
    _accounts[normalizedEmail] = {
      'name': normalizedName,
      'salt': salt,
      'hash': _hash(salt, password),
      'role': role == 'Seller' ? 'Seller' : 'Buyer',
    };
    try {
      await _prefs.setString(_accountsKey, jsonEncode(_accounts));
      await _prefs.setString(_sessionKey, normalizedEmail);
    } catch (error) {
      _accounts.remove(normalizedEmail);
      return 'Could not save your account on this device.';
    }
    _email = normalizedEmail;
    notifyListeners();
    return null;
  }

  Future<String?> signIn(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    String? selected;
    if (normalizedEmail == sellerEmail || normalizedEmail == _legacySellerEmail) {
      if (password == 'demo1234') selected = sellerEmail;
    } else if (normalizedEmail == buyerEmail) {
      if (password == 'buyer1234') selected = buyerEmail;
    } else {
      final account = _accounts[normalizedEmail];
      if (account != null &&
          _hash(account['salt'] ?? '', password) == account['hash']) {
        selected = normalizedEmail;
      }
    }
    if (selected == null) return 'Incorrect email or password.';
    try {
      await _prefs.setString(_sessionKey, selected);
    } catch (error) {
      return 'Could not save your session.';
    }
    _email = selected;
    notifyListeners();
    return null;
  }

  Future<void> useDemoAccount() => continueAsSeller();

  Future<void> continueAsSeller() async {
    await _prefs.setString(_sessionKey, sellerEmail);
    _email = sellerEmail;
    notifyListeners();
  }

  Future<void> continueAsBuyer() async {
    await _prefs.setString(_sessionKey, buyerEmail);
    _email = buyerEmail;
    notifyListeners();
  }

  Future<bool> updateName(String newName) async {
    if (!isSignedIn || newName.trim().isEmpty) return false;
    final value = newName.trim();
    try {
      if (_email == sellerEmail || _email == _legacySellerEmail) {
        await _prefs.setString(_sellerNameKey, value);
        _sellerName = value;
      } else if (_email == buyerEmail) {
        await _prefs.setString(_buyerNameKey, value);
        _buyerName = value;
      } else {
        _accounts[_email]!['name'] = value;
        await _prefs.setString(_accountsKey, jsonEncode(_accounts));
      }
      notifyListeners();
      return true;
    } catch (error) {
      debugPrint('Unable to save account name: $error');
      return false;
    }
  }

  Future<void> signOut() async {
    await _prefs.remove(_sessionKey);
    _email = null;
    notifyListeners();
  }
}
