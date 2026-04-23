# BattleBrains

A cozy casual trivia game built with Flutter. Test your knowledge across 8 genres, earn braincoins, and decorate your personal library room.

## Features

- **8 Trivia Genres**: Science, History, Geography, Sports, Entertainment, Nature, Technology, Art & Literature
- **Quiz Mode**: 8 questions per quiz with TikTok-style vertical swiping between questions
- **Braincoins**: Earn 1 braincoin per correct answer
- **Library Room**: Decorate your personal reading room with items bought from the Brain Shop
- **Shop System**: Buy books, furniture, pets, plants, lighting, and decorations
- **Dark Mode**: Toggle between light and dark themes
- **Persistent Progress**: All coins, scores, and purchases are saved locally

## Prerequisites

- Flutter SDK >= 3.16.0
- Dart SDK >= 3.2.0
- Android Studio or Xcode (for emulators)

## Getting Started

```bash
# Clone the repository
git clone <repo-url>
cd BattleBrains

# Install dependencies
flutter pub get

# Run on a connected device or emulator
flutter run
```

## Building

### Android
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle (for Google Play)
flutter build appbundle --release
```

### iOS
```bash
# Requires macOS with Xcode installed
flutter build ios --release
```

## Architecture

### Tech Stack
- **Flutter** with Material 3
- **Provider** for state management (ChangeNotifier pattern)
- **Hive** for local data persistence
- **Google Fonts** (Quicksand + Nunito)
- **flutter_animate** for animations

### Project Structure
```
lib/
├── main.dart                    # App entry point, Hive init, providers
├── app.dart                     # MaterialApp with theme
├── config/
│   ├── theme.dart               # Colors, fonts, component themes
│   └── constants.dart           # Quiz size, coin reward, durations
├── models/                      # Data classes (Genre, Question, etc.)
├── providers/                   # State management (Player, Quiz, Library)
├── services/                    # Storage + JSON loading
├── screens/                     # All screens organized by feature
│   ├── shell_screen.dart        # Bottom nav + quiz mode switching
│   ├── home/                    # Genre selection grid
│   ├── quiz/                    # Quiz flow (questions, progress, results)
│   ├── library/                 # Room scene + shop
│   └── settings/                # App settings
└── widgets/                     # Shared widgets (BraincoinDisplay, CozyCard)
```

### State Management
Three main providers:
- **PlayerProvider** — braincoins, owned items, quiz scores, settings
- **QuizProvider** — active quiz session, answer validation, page control
- **LibraryProvider** — all purchasable items, room display logic

### Data Storage
- Quiz questions and library items are stored as JSON in `assets/data/`
- Player progress is persisted locally with Hive (survives app restarts)

## Adding Content

See [QUIZ_README.md](QUIZ_README.md) for detailed instructions on:
- Adding new quiz questions to existing genres
- Creating entirely new genres
- Adding new library items to the shop

## Design

BattleBrains uses a cozy, warm visual style:
- Warm terracotta/amber primary color (#E8985E)
- Cream backgrounds with soft shadows
- Quicksand font for headings, Nunito for body text
- Rounded corners (16px cards, 12px buttons)
- Gentle animations throughout
