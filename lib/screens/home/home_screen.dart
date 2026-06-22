import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/domain.dart';
import '../../models/subcategory.dart';
import '../../providers/player_provider.dart';
import '../../services/quiz_loader_service.dart';
import '../../widgets/coin_badge.dart';
import '../../widgets/domain_card.dart';
import '../../widgets/xp_bar.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../topics/topic_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _loader = QuizLoaderService();
  List<Domain> _domains = [];
  List<Subcategory> _subcategories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final domains = await _loader.loadDomains();
    final subs = await _loader.loadSubcategories();
    if (!mounted) return;
    setState(() {
      _domains = domains;
      _subcategories = subs;
      _loading = false;
    });
  }

  List<String> _subIdsFor(String domainId) =>
      _subcategories.where((s) => s.domainId == domainId).map((s) => s.id).toList();

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      XpBar(
                        level: player.xpLevel,
                        xpInLevel: player.xpInCurrentLevel,
                        xpForNextLevel: player.xpForNextLevel,
                      ),
                      CoinBadge(coins: player.braincoins),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Todos Trivia',
                      style: GoogleFonts.quicksand(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.headlineLarge?.color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: _domains.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _domains.length) {
                          return _leaderboardTile(context);
                        }
                        final domain = _domains[index];
                        final progress =
                            player.domainProgress(_subIdsFor(domain.id));
                        return DomainCard(
                          domain: domain,
                          progress: progress,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    TopicListScreen(domain: domain),
                              ),
                            );
                          },
                        ).animate().fadeIn(
                              duration: 300.ms,
                              delay: (index * 60).ms,
                            );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _leaderboardTile(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [AppColors.accent, AppColors.coin],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              color: Colors.white,
              size: 48,
            ),
            const SizedBox(height: 10),
            Text(
              'Leaderboard',
              style: GoogleFonts.quicksand(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Coming soon',
              style: GoogleFonts.nunito(
                fontSize: 11,
                color: Colors.white70,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 300.ms, delay: 360.ms),
    );
  }
}
