import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/marketplace_item.dart';
import 'sample_data.dart';

// Local-only prototype store. Saves user listings and compressed images on device.
class MarketplaceStore extends ChangeNotifier {
  MarketplaceStore._();
  static final MarketplaceStore instance = MarketplaceStore._();
  static const String _key = 'campusmart_items_v1';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  final List<MarketplaceItem> _userItems = [];

  List<MarketplaceItem> get items => [..._userItems, ...sampleItems];

  // Only local listings belonging to this signed-in demo seller.
  List<MarketplaceItem> listingsFor(String email) => List.unmodifiable(
        _userItems.where((item) =>
            item.sellerId == email ||
            (email == 'seller@campusmart.app' &&
                item.sellerId == 'demo@campusmart.app') ||
            (item.sellerId == null && item.seller == 'You')),
      );

  Future<bool> removeItem(MarketplaceItem item) async {
    final index = _userItems.indexOf(item);
    if (index < 0) return false;
    _userItems.removeAt(index);
    notifyListeners();
    try {
      await _prefs.setString(
        _key,
        jsonEncode(_userItems.map((entry) => entry.toJson()).toList()),
      );
      return true;
    } catch (error) {
      debugPrint('Listing removed in memory but could not be saved: $error');
      return false;
    }
  }


  Future<void> load() async {
    try {
      final value = await _prefs.getString(_key);
      if (value == null) return;
      final decoded = jsonDecode(value) as List<dynamic>;
      _userItems
        ..clear()
        ..addAll(decoded.map((entry) =>
            MarketplaceItem.fromJson(Map<String, dynamic>.from(entry as Map))));
      notifyListeners();
    } catch (error) {
      debugPrint('Unable to restore saved listings: $error');
    }
  }

  Future<bool> addItem(MarketplaceItem item) async {
    _userItems.insert(0, item);
    notifyListeners();
    try {
      await _prefs.setString(
        _key,
        jsonEncode(_userItems.map((entry) => entry.toJson()).toList()),
      );
      return true;
    } catch (error) {
      debugPrint('Listing added in memory but could not be saved: $error');
      return false;
    }
  }
}
