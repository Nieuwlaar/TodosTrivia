import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/library_item.dart';
import '../models/library_slot.dart';

class LibraryProvider extends ChangeNotifier {
  List<LibraryItem> _allItems = [];
  Map<String, LibrarySlot> _slotsById = {};
  List<LibrarySlot> _slotsSortedByZ = [];
  String? _recentlyPurchasedId;

  List<LibraryItem> get allItems => _allItems;
  Map<String, LibrarySlot> get slotsById => _slotsById;
  List<LibrarySlot> get slotsSortedByZ => _slotsSortedByZ;
  String? get recentlyPurchasedId => _recentlyPurchasedId;

  LibrarySlot? slot(String id) => _slotsById[id];

  LibraryItem? itemById(String id) {
    for (final i in _allItems) {
      if (i.id == id) return i;
    }
    return null;
  }

  List<LibraryItem> itemsForSlot(String slotId) =>
      _allItems.where((i) => i.slotId == slotId).toList();

  List<LibraryItem> itemsByCategory(ItemCategory category) =>
      _allItems.where((i) => i.category == category).toList();

  List<LibraryItem> get starterItems =>
      _allItems.where((i) => i.starter).toList();

  LibraryItem? equippedItem(String slotId, Map<String, String> equipped) {
    final id = equipped[slotId];
    if (id == null) return null;
    return itemById(id);
  }

  List<LibraryItem> booksInShelf(
    String bookshelfSlotId,
    List<String> bookIds,
  ) {
    final result = <LibraryItem>[];
    for (final id in bookIds) {
      final item = itemById(id);
      if (item != null) result.add(item);
    }
    return result;
  }

  Future<void> loadItems() async {
    final slotsJson =
        await rootBundle.loadString('assets/data/library_slots.json');
    final List<dynamic> slotList = json.decode(slotsJson);
    final slots = slotList
        .map((j) => LibrarySlot.fromJson(j as Map<String, dynamic>))
        .toList();
    _slotsById = {for (final s in slots) s.id: s};
    _slotsSortedByZ = [...slots]
      ..sort((a, b) {
        final byZ = a.zIndex.compareTo(b.zIndex);
        return byZ != 0 ? byZ : a.id.compareTo(b.id);
      });

    final itemsJson =
        await rootBundle.loadString('assets/data/library_items.json');
    final List<dynamic> itemList = json.decode(itemsJson);
    _allItems = itemList
        .map((j) => LibraryItem.fromJson(j as Map<String, dynamic>))
        .toList();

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
