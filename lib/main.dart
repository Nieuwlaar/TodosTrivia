import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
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

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlayerProvider(storageService)),
        ChangeNotifierProvider(create: (_) => QuizProvider(quizLoader)),
        ChangeNotifierProvider(
          create: (_) => LibraryProvider()..loadItems(),
        ),
      ],
      child: const BattleBrainsApp(),
    ),
  );
}
