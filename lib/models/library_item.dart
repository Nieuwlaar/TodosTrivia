enum ItemCategory { books, furniture, pets, plants, lighting, decorations }

class LibraryItem {
  final String id;
  final String name;
  final String description;
  final ItemCategory category;
  final int price;
  final String imageAsset;
  final double posX;
  final double posY;
  final double width;
  final double height;
  final int zIndex;
  final String? slotId;

  LibraryItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.imageAsset,
    required this.posX,
    required this.posY,
    required this.width,
    required this.height,
    required this.zIndex,
    this.slotId,
  });

  factory LibraryItem.fromJson(Map<String, dynamic> json) {
    return LibraryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      category: ItemCategory.values.firstWhere(
        (c) => c.name == json['category'],
      ),
      price: json['price'] as int,
      imageAsset: json['imageAsset'] as String,
      posX: (json['posX'] as num).toDouble(),
      posY: (json['posY'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      zIndex: json['zIndex'] as int,
      slotId: json['slotId'] as String?,
    );
  }
}
