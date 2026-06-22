import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/library_item.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../../widgets/brain_icon.dart';

void showShopSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const ShopSheet(),
  );
}

class ShopSheet extends StatefulWidget {
  const ShopSheet({super.key});

  @override
  State<ShopSheet> createState() => _ShopSheetState();
}

class _ShopSheetState extends State<ShopSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _categories = ItemCategory.values;
  static const _categoryLabels = [
    'Books',
    'Furniture',
    'Pets',
    'Plants',
    'Lighting',
    'Decor',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Title
          Text(
            'Brain Shop',
            style: GoogleFonts.quicksand(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          // Category tabs
          TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor:
                Theme.of(context).textTheme.bodySmall?.color,
            indicatorColor: AppColors.primary,
            labelStyle: GoogleFonts.quicksand(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            tabs: _categoryLabels.map((l) => Tab(text: l)).toList(),
          ),
          // Item grid
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _categories.map((cat) {
                return _CategoryGrid(category: cat);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final ItemCategory category;

  const _CategoryGrid({required this.category});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    final items = library
        .itemsByCategory(category)
        .where((i) => !i.starter)
        .toList();
    final ownedIds = player.ownedItemIds;
    final coins = player.braincoins;

    if (items.isEmpty) {
      return Center(
        child: Text(
          'Coming soon!',
          style: GoogleFonts.nunito(
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.75,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isOwned = ownedIds.contains(item.id);
        final canAfford = coins >= item.price;

        return _ShopItemCard(
          item: item,
          isOwned: isOwned,
          canAfford: canAfford,
        );
      },
    );
  }
}

class _ShopItemCard extends StatelessWidget {
  final LibraryItem item;
  final bool isOwned;
  final bool canAfford;

  const _ShopItemCard({
    required this.item,
    required this.isOwned,
    required this.canAfford,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: isOwned || !canAfford
          ? null
          : () => _showPurchaseDialog(context),
      child: Opacity(
        opacity: isOwned ? 0.5 : (canAfford ? 1.0 : 0.6),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _categoryColor(item.category)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _categoryIcon(item.category),
                  color: _categoryColor(item.category),
                  size: 22,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.name,
                style: GoogleFonts.quicksand(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              if (isOwned)
                Text(
                  'Owned',
                  style: GoogleFonts.nunito(
                    fontSize: 10,
                    color: AppColors.correct,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BrainIcon(size: 12,
                        color: AppColors.brainPink),
                    const SizedBox(width: 2),
                    Text(
                      '${item.price}',
                      style: GoogleFonts.quicksand(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: canAfford
                            ? AppColors.coin
                            : AppColors.incorrect,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPurchaseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Buy ${item.name}?',
          style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),
        ),
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('This will cost ', style: GoogleFonts.nunito()),
            const BrainIcon(size: 16, color: AppColors.brainPink),
            Text(
              ' ${item.price} braincoins.',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.quicksand()),
          ),
          ElevatedButton(
            onPressed: () {
              final player = context.read<PlayerProvider>();
              final library = context.read<LibraryProvider>();
              final capacity = item.category == ItemCategory.books
                  ? library.slot(item.slotId)?.bookGrid?.capacity
                  : null;
              final success = player.purchaseItem(
                item,
                bookshelfCapacity: capacity,
              );
              if (success) {
                library.markRecentPurchase(item.id);
              }
              Navigator.pop(ctx);
              Navigator.pop(context); // close shop sheet
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Buy for ${item.price}',
              style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Color _categoryColor(ItemCategory cat) {
    switch (cat) {
      case ItemCategory.books:
        return const Color(0xFF8B6F47);
      case ItemCategory.furniture:
        return const Color(0xFFA0785A);
      case ItemCategory.pets:
        return const Color(0xFFE8985E);
      case ItemCategory.plants:
        return const Color(0xFF7BC67E);
      case ItemCategory.lighting:
        return const Color(0xFFFFD54F);
      case ItemCategory.decorations:
        return const Color(0xFF5C6BC0);
    }
  }

  IconData _categoryIcon(ItemCategory cat) {
    switch (cat) {
      case ItemCategory.books:
        return Icons.menu_book_rounded;
      case ItemCategory.furniture:
        return Icons.chair_rounded;
      case ItemCategory.pets:
        return Icons.pets_rounded;
      case ItemCategory.plants:
        return Icons.local_florist_rounded;
      case ItemCategory.lighting:
        return Icons.lightbulb_rounded;
      case ItemCategory.decorations:
        return Icons.auto_awesome_rounded;
    }
  }
}
