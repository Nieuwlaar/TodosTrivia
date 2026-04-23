import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../models/library_item.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';

class RoomScene extends StatelessWidget {
  const RoomScene({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final ownedIds = context.watch<PlayerProvider>().ownedItemIds;
    final owned = library.ownedItems(ownedIds);
    final recentId = library.recentlyPurchasedId;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return ClipRect(
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(
              children: [
                // Wall background
                _buildWall(w, h, isDark),
                // Wainscoting / lower wall panel
                _buildWainscoting(w, h, isDark),
                // Floor with planks
                _buildFloor(w, h, isDark),
                // Baseboard
                _buildBaseboard(w, h, isDark),
                // Rug
                _buildRug(w, h, isDark),
                // Window with curtains
                _buildWindow(w, h, isDark),
                // Warm light glow from window
                _buildWindowGlow(w, h, isDark),
                // Bookshelf with books
                _buildBookshelf(w, h, isDark),
                // Wall frame
                _buildWallFrame(w, h, isDark),
                // Desk
                _buildDesk(w, h, isDark, owned),
                // Chair
                _buildChair(w, h, isDark, owned),
                // Owned items layered on top
                ...owned.map((item) {
                  if (item.slotId == 'desk' || item.slotId == 'chair') {
                    return const SizedBox.shrink();
                  }
                  return Positioned(
                    left: item.posX * w,
                    top: item.posY * h,
                    width: item.width * w,
                    height: item.height * h,
                    child: _buildItemWidget(item, recentId),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── WALL ──────────────────────────────────────────────────────────

  Widget _buildWall(double w, double h, bool isDark) {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.6, 1.0],
            colors: isDark
                ? [
                    const Color(0xFF3E3226),
                    const Color(0xFF362C20),
                    const Color(0xFF302820),
                  ]
                : [
                    const Color(0xFFFFF8F0),
                    const Color(0xFFFFF2E5),
                    const Color(0xFFFFEDD8),
                  ],
          ),
        ),
      ),
    );
  }

  // ─── WAINSCOTING (lower wall panel) ────────────────────────────────

  Widget _buildWainscoting(double w, double h, bool isDark) {
    final wallLine = h * 0.62;
    return Positioned(
      left: 0,
      right: 0,
      top: wallLine - h * 0.14,
      height: h * 0.14,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    const Color(0xFF362C20),
                    const Color(0xFF3A3028),
                  ]
                : [
                    const Color(0xFFF5E8D6),
                    const Color(0xFFF0E0CC),
                  ],
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 2,
              color: isDark
                  ? const Color(0xFF4A3E30)
                  : const Color(0xFFE0D0B8),
            ),
            const Spacer(),
            // Chair rail molding
            Container(
              height: 3,
              margin: const EdgeInsets.only(bottom: 1),
              color: isDark
                  ? const Color(0xFF4A3E30)
                  : const Color(0xFFE0D0B8),
            ),
          ],
        ),
      ),
    );
  }

  // ─── FLOOR ─────────────────────────────────────────────────────────

  Widget _buildFloor(double w, double h, bool isDark) {
    final floorTop = h * 0.62;
    final floorHeight = h - floorTop;
    final plankCount = 6;

    return Positioned(
      left: 0,
      right: 0,
      top: floorTop,
      height: floorHeight,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    const Color(0xFF5A4630),
                    const Color(0xFF4A3828),
                  ]
                : [
                    const Color(0xFFDEC4A0),
                    const Color(0xFFD0B48C),
                  ],
          ),
        ),
        child: Column(
          children: List.generate(plankCount, (i) {
            return Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isDark
                          ? const Color(0xFF3E3020).withValues(alpha: 0.6)
                          : const Color(0xFFC4A880).withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ─── BASEBOARD ─────────────────────────────────────────────────────

  Widget _buildBaseboard(double w, double h, bool isDark) {
    final floorTop = h * 0.62;
    return Positioned(
      left: 0,
      right: 0,
      top: floorTop - 4,
      height: 8,
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF5C4A38)
              : const Color(0xFFB89E7C),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }

  // ─── RUG ───────────────────────────────────────────────────────────

  Widget _buildRug(double w, double h, bool isDark) {
    return Positioned(
      left: w * 0.15,
      right: w * 0.15,
      top: h * 0.72,
      height: h * 0.22,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.9,
            colors: isDark
                ? [
                    const Color(0xFF6B4A3A),
                    const Color(0xFF5A3E2E),
                  ]
                : [
                    const Color(0xFFE8C4A0),
                    const Color(0xFFD4A880),
                  ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        // Rug border pattern
        child: Container(
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF7E5C46).withValues(alpha: 0.5)
                  : const Color(0xFFC89E74).withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF7E5C46).withValues(alpha: 0.3)
                    : const Color(0xFFC89E74).withValues(alpha: 0.3),
                width: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── WINDOW ────────────────────────────────────────────────────────

  Widget _buildWindow(double w, double h, bool isDark) {
    final windowLeft = w * 0.65;
    final windowTop = h * 0.06;
    final windowW = w * 0.28;
    final windowH = h * 0.22;

    return Positioned(
      left: windowLeft,
      top: windowTop,
      width: windowW,
      height: windowH,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Window frame outer
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF6B5A48)
                  : const Color(0xFFC4A882),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(5),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [
                          const Color(0xFF1E3448),
                          const Color(0xFF2A4060),
                        ]
                      : [
                          const Color(0xFFD0E8FF),
                          const Color(0xFFE8F4FF),
                        ],
                ),
              ),
              child: Stack(
                children: [
                  // Window cross bars
                  Center(
                    child: Container(
                      width: 2.5,
                      color: isDark
                          ? const Color(0xFF6B5A48)
                          : const Color(0xFFC4A882),
                    ),
                  ),
                  Center(
                    child: Container(
                      height: 2.5,
                      color: isDark
                          ? const Color(0xFF6B5A48)
                          : const Color(0xFFC4A882),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Left curtain
          Positioned(
            left: -windowW * 0.15,
            top: -4,
            width: windowW * 0.28,
            height: windowH + 10,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: isDark
                      ? [
                          const Color(0xFF6B4040),
                          const Color(0xFF7A4A4A),
                        ]
                      : [
                          const Color(0xFFD4A0A0),
                          const Color(0xFFDEB0A8),
                        ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(4),
                  bottomRight: Radius.circular(2),
                ),
              ),
            ),
          ),
          // Right curtain
          Positioned(
            right: -windowW * 0.15,
            top: -4,
            width: windowW * 0.28,
            height: windowH + 10,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: isDark
                      ? [
                          const Color(0xFF7A4A4A),
                          const Color(0xFF6B4040),
                        ]
                      : [
                          const Color(0xFFDEB0A8),
                          const Color(0xFFD4A0A0),
                        ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(2),
                  bottomRight: Radius.circular(4),
                ),
              ),
            ),
          ),
          // Curtain rod
          Positioned(
            left: -windowW * 0.2,
            right: -windowW * 0.2,
            top: -6,
            height: 5,
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF8B7A68)
                    : const Color(0xFFAA9070),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── WINDOW GLOW ───────────────────────────────────────────────────

  Widget _buildWindowGlow(double w, double h, bool isDark) {
    if (isDark) return const SizedBox.shrink();

    return Positioned(
      left: w * 0.55,
      top: h * 0.0,
      width: w * 0.50,
      height: h * 0.50,
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.8,
            colors: [
              const Color(0xFFFFF8E0).withValues(alpha: 0.25),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }

  // ─── BOOKSHELF ─────────────────────────────────────────────────────

  Widget _buildBookshelf(double w, double h, bool isDark) {
    final shelfColor =
        isDark ? const Color(0xFF7A6650) : const Color(0xFFB89870);
    final shelfDark =
        isDark ? const Color(0xFF5A4A38) : const Color(0xFFA08060);
    final bgColor =
        isDark ? const Color(0xFF4A3828) : const Color(0xFFE8D5BC);

    final shelfLeft = w * 0.04;
    final shelfTop = h * 0.04;
    final shelfW = w * 0.52;
    final shelfH = h * 0.36;

    return Positioned(
      left: shelfLeft,
      top: shelfTop,
      width: shelfW,
      height: shelfH,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: shelfColor, width: 4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top shelf with books
            Expanded(child: _buildShelfRow(isDark, 0)),
            Container(height: 4, color: shelfDark),
            // Middle shelf with books
            Expanded(child: _buildShelfRow(isDark, 1)),
            Container(height: 4, color: shelfDark),
            // Bottom shelf with books
            Expanded(child: _buildShelfRow(isDark, 2)),
          ],
        ),
      ),
    );
  }

  Widget _buildShelfRow(bool isDark, int shelfIndex) {
    // Different book arrangements per shelf
    final bookSets = [
      // Top shelf
      [
        _BookInfo(0.12, const Color(0xFF8B4513), true),
        _BookInfo(0.10, const Color(0xFF2E5A3E), true),
        _BookInfo(0.08, const Color(0xFFA0522D), false),
        _BookInfo(0.11, const Color(0xFF4A5A8A), true),
        _BookInfo(0.09, const Color(0xFF8B0000), true),
        _BookInfo(0.13, const Color(0xFF6B4226), false),
      ],
      // Middle shelf
      [
        _BookInfo(0.14, const Color(0xFF2F4F4F), true),
        _BookInfo(0.09, const Color(0xFFB8860B), false),
        _BookInfo(0.11, const Color(0xFF556B2F), true),
        _BookInfo(0.10, const Color(0xFF8B6914), true),
        _BookInfo(0.08, const Color(0xFF6A0DAD), false),
        _BookInfo(0.12, const Color(0xFF8B4513), true),
      ],
      // Bottom shelf
      [
        _BookInfo(0.10, const Color(0xFF704214), false),
        _BookInfo(0.13, const Color(0xFF1B4D3E), true),
        _BookInfo(0.09, const Color(0xFF800020), true),
        _BookInfo(0.11, const Color(0xFF3B5998), false),
        _BookInfo(0.14, const Color(0xFF654321), true),
      ],
    ];

    final books = bookSets[shelfIndex % bookSets.length];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ...books.map((book) {
            final bookColor = isDark
                ? Color.lerp(book.color, Colors.black, 0.3)!
                : book.color;
            return Container(
              width: book.widthFraction * 300,
              margin: const EdgeInsets.only(right: 1.5),
              decoration: BoxDecoration(
                color: bookColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(1.5),
                  topRight: Radius.circular(1.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 1,
                    offset: const Offset(1, 0),
                  ),
                ],
              ),
              child: book.hasSpineDetail
                  ? Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 1,
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    )
                  : null,
            );
          }),
          const Spacer(),
        ],
      ),
    );
  }

  // ─── WALL FRAME ────────────────────────────────────────────────────

  Widget _buildWallFrame(double w, double h, bool isDark) {
    return Positioned(
      left: w * 0.35,
      top: h * 0.42,
      width: w * 0.18,
      height: h * 0.10,
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF6B5A48)
              : const Color(0xFFB8956A),
          borderRadius: BorderRadius.circular(3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 4,
              offset: const Offset(1, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(3),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF4A6050)
                : const Color(0xFFD8E8D0),
            borderRadius: BorderRadius.circular(1),
          ),
          child: Center(
            child: Icon(
              Icons.landscape_rounded,
              color: isDark
                  ? const Color(0xFF6A8A70)
                  : const Color(0xFF8AAA80),
              size: 16,
            ),
          ),
        ),
      ),
    );
  }

  // ─── DESK ──────────────────────────────────────────────────────────

  Widget _buildDesk(
      double w, double h, bool isDark, List<LibraryItem> owned) {
    final hasUpgrade = owned.any((i) => i.slotId == 'desk');

    final topColor = hasUpgrade
        ? (isDark ? const Color(0xFF8B7558) : const Color(0xFFB8956A))
        : (isDark ? const Color(0xFF6A5844) : const Color(0xFFD4B896));
    final legColor = hasUpgrade
        ? (isDark ? const Color(0xFF7A6448) : const Color(0xFFA07850))
        : (isDark ? const Color(0xFF5A4838) : const Color(0xFFC0A080));

    final deskTop = h * 0.54;
    final deskLeft = w * 0.18;
    final deskW = w * 0.64;

    return Positioned(
      left: deskLeft,
      top: deskTop,
      width: deskW,
      child: Column(
        children: [
          // Desk surface
          Container(
            height: h * 0.035,
            decoration: BoxDecoration(
              color: topColor,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
          ),
          // Desk front panel (drawer area)
          Container(
            height: h * 0.05,
            margin: EdgeInsets.symmetric(horizontal: deskW * 0.02),
            decoration: BoxDecoration(
              color: Color.lerp(topColor, Colors.black, 0.08),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(2),
                bottomRight: Radius.circular(2),
              ),
            ),
            child: Row(
              children: [
                const Spacer(),
                // Drawer handle
                Container(
                  width: deskW * 0.12,
                  height: 3,
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF9A8A78)
                        : const Color(0xFFA08860),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Spacer(),
                // Divider
                Container(
                  width: 1.5,
                  color: Color.lerp(topColor, Colors.black, 0.15),
                ),
                const Spacer(),
                // Second drawer handle
                Container(
                  width: deskW * 0.12,
                  height: 3,
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF9A8A78)
                        : const Color(0xFFA08860),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          const SizedBox(height: 2),
          // Legs
          SizedBox(
            height: h * 0.06,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: deskW * 0.06),
                Container(
                  width: deskW * 0.06,
                  decoration: BoxDecoration(
                    color: legColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(2),
                      bottomRight: Radius.circular(2),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  width: deskW * 0.06,
                  decoration: BoxDecoration(
                    color: legColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(2),
                      bottomRight: Radius.circular(2),
                    ),
                  ),
                ),
                SizedBox(width: deskW * 0.06),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── CHAIR ─────────────────────────────────────────────────────────

  Widget _buildChair(
      double w, double h, bool isDark, List<LibraryItem> owned) {
    final hasUpgrade = owned.any((i) => i.slotId == 'chair');

    final chairColor = hasUpgrade
        ? (isDark ? const Color(0xFF8B6A48) : const Color(0xFFA0785A))
        : (isDark ? const Color(0xFF6A5844) : const Color(0xFFD4B896));
    final cushionColor = hasUpgrade
        ? (isDark ? const Color(0xFF7A5040) : const Color(0xFFC48060))
        : (isDark ? const Color(0xFF5A4A3E) : const Color(0xFFCCA880));

    return Positioned(
      left: w * 0.38,
      top: h * 0.68,
      width: w * 0.24,
      child: Column(
        children: [
          // Chair back
          Container(
            height: h * 0.06,
            margin: EdgeInsets.symmetric(horizontal: w * 0.03),
            decoration: BoxDecoration(
              color: chairColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            // Back slats
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(3, (_) {
                return Container(
                  width: 2,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: Color.lerp(chairColor, Colors.black, 0.12),
                    borderRadius: BorderRadius.circular(1),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 2),
          // Chair seat with cushion
          Container(
            height: h * 0.03,
            decoration: BoxDecoration(
              color: cushionColor,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 1),
          // Chair legs
          SizedBox(
            height: h * 0.04,
            child: Row(
              children: [
                SizedBox(width: w * 0.02),
                Container(
                  width: w * 0.015,
                  decoration: BoxDecoration(
                    color: chairColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(2),
                      bottomRight: Radius.circular(2),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  width: w * 0.015,
                  decoration: BoxDecoration(
                    color: chairColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(2),
                      bottomRight: Radius.circular(2),
                    ),
                  ),
                ),
                SizedBox(width: w * 0.02),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── OWNED ITEM ────────────────────────────────────────────────────

  Widget _buildItemWidget(LibraryItem item, String? recentId) {
    final isRecent = item.id == recentId;

    Widget child = Container(
      decoration: BoxDecoration(
        color: _itemColor(item.category),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: _itemColor(item.category).withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          _itemIcon(item.category),
          color: Colors.white.withValues(alpha: 0.85),
          size: 20,
        ),
      ),
    );

    if (isRecent) {
      child = child
          .animate()
          .fadeIn(duration: 600.ms)
          .scale(
            begin: const Offset(0.8, 0.8),
            end: const Offset(1, 1),
            duration: 600.ms,
          );
    }

    return child;
  }

  Color _itemColor(ItemCategory category) {
    switch (category) {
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

  IconData _itemIcon(ItemCategory category) {
    switch (category) {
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

class _BookInfo {
  final double widthFraction;
  final Color color;
  final bool hasSpineDetail;

  const _BookInfo(this.widthFraction, this.color, this.hasSpineDetail);
}
