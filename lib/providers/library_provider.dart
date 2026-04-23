import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/library_item.dart';

class LibraryProvider extends ChangeNotifier {
  List<LibraryItem> _allItems = [];
  String? _recentlyPurchasedId;

  List<LibraryItem> get allItems => _allItems;
  String? get recentlyPurchasedId => _recentlyPurchasedId;

  List<LibraryItem> ownedItems(Set<String> ownedIds) {
    return _allItems.where((i) => ownedIds.contains(i.id)).toList()
      ..sort((a, b) => a.zIndex.compareTo(b.zIndex));
  }

  List<LibraryItem> itemsByCategory(ItemCategory category) {
    return _allItems.where((i) => i.category == category).toList();
  }

  Future<void> loadItems() async {
    final jsonStr =
        await rootBundle.loadString('assets/data/library_items.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    _allItems = jsonList.map((j) => LibraryItem.fromJson(j)).toList();
    notifyListeners();
  }

  void markRecentPurchase(String itemId) {
    _recentlyPurchasedId = itemId;
    notifyListeners();
    Future.delayed(const Duration(seconds: 1), () {
      _recentlyPurchasedId = null;
      notifyListeners();
    });
  }
}
