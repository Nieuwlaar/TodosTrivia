class Subcategory {
  final String id;
  final String domainId;
  final String name;
  final String description;

  Subcategory({
    required this.id,
    required this.domainId,
    required this.name,
    required this.description,
  });

  factory Subcategory.fromJson(Map<String, dynamic> json) {
    return Subcategory(
      id: json['id'] as String,
      domainId: json['domainId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
    );
  }

  /// Resolves the JSON asset path for a given level (1-4) of this subcategory.
  /// Expects filenames shaped like `{shortId}_l{N}.json` under
  /// `assets/data/questions/{domainId}/`.
  String questionFileForLevel(int level) {
    // Strip the "{domainId}_" prefix so file names match the migration script.
    final shortId = id.startsWith('${domainId}_')
        ? id.substring(domainId.length + 1)
        : id;
    return 'assets/data/questions/$domainId/${shortId}_l$level.json';
  }
}
