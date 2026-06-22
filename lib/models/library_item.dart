enum ItemCategory { books, furniture, pets, plants, lighting, decorations }

class LibraryItem {
  final String id;
  final String name;
  final String description;
  final ItemCategory category;
  final int price;
  final String imageAsset;

  /// The slot this item occupies when equipped. Books target a bookshelf slot
  /// (e.g. "bookshelf_a"); their exact grid cell is decided at render time
  /// from the equippedBooks list order.
  final String slotId;

  /// Optional override of the slot's placeholderColor. Lets e.g. individual
  /// book variants render as different colored spines.
  final String? placeholderColor;

  /// Free items the player starts with (floor, wall, plinten, basic furniture).
  /// Auto-equipped on first run and hidden from the shop.
  final bool starter;

  /// Sort hint among book variants within a bookshelf. Unused for non-books.
  final int? bookVariant;

  const LibraryItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.imageAsset,
    required this.slotId,
    this.placeholderColor,
    this.starter = false,
    this.bookVariant,
  });

  factory LibraryItem.fromJson(Map<String, dynamic> json) => LibraryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        category: ItemCategory.values.firstWhere(
          (c) => c.name == json['category'],
        ),
        price: json['price'] as int,
        imageAsset: json['imageAsset'] as String,
        slotId: json['slotId'] as String,
        placeholderColor: json['placeholderColor'] as String?,
        starter: json['starter'] as bool? ?? false,
        bookVariant: json['bookVariant'] as int?,
      );
}
