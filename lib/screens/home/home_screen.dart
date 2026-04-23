import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/quiz_provider.dart';
import '../../services/quiz_loader_service.dart';
import '../../models/genre.dart';
import '../../widgets/braincoin_display.dart';
import 'genre_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Genre> _genres = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGenres();
  }

  Future<void> _loadGenres() async {
    final loader = QuizLoaderService();
    final genres = await loader.loadGenres();
    if (mounted) {
      setState(() {
        _genres = genres;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'BattleBrains',
                  style: GoogleFonts.quicksand(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.headlineLarge?.color,
                  ),
                ),
                const BraincoinDisplay(),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: _genres.length,
                      itemBuilder: (context, index) {
                        final genre = _genres[index];
                        return GenreCard(
                          genre: genre,
                          onTap: () {
                            context.read<QuizProvider>().startQuiz(genre);
                          },
                        ).animate().fadeIn(
                              duration: 300.ms,
                              delay: (index * 50).ms,
                            );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
