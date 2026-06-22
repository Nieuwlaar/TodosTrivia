import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/library_edit_provider.dart';
import 'providers/player_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/library_provider.dart';
import 'services/storage_service.dart';
import 'services/quiz_loader_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  await storageService.init();

  final quizLoader = QuizLoaderService();

  final libraryProvider = LibraryProvider();
  await libraryProvider.loadItems();

  final playerProvider = PlayerProvider(storageService);
  playerProvider.seedStartersIfNeeded(libraryProvider.starterItems);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: playerProvider),
        ChangeNotifierProvider(create: (_) => QuizProvider(quizLoader)),
        ChangeNotifierProvider.value(value: libraryProvider),
        ChangeNotifierProvider(create: (_) => LibraryEditProvider()),
      ],
      child: const TodosTriviaApp(),
    ),
  );
}
