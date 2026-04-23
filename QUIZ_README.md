# Adding Content to BattleBrains

This guide explains how to add quiz questions, new genres, and library items.

## Quiz Questions

Quiz questions are stored as JSON files in `assets/data/genres/`. Each genre has its own file.

### Adding questions to an existing genre

1. Open the genre file, e.g. `assets/data/genres/science.json`
2. Add new question objects to the `questions` array:

```json
{
  "id": "sci_021",
  "question": "What is the hardest natural substance on Earth?",
  "options": ["Granite", "Diamond", "Titanium", "Quartz"],
  "correctIndex": 1,
  "explanation": "Diamond is the hardest naturally occurring substance, rating 10 on the Mohs scale."
}
```

### Question format

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Unique ID (use genre prefix + number, e.g. `sci_021`) |
| `question` | string | The question text |
| `options` | string[] | Exactly 4 answer options |
| `correctIndex` | int | Index of the correct answer (0-3) |
| `explanation` | string? | Optional explanation shown after answering |

### Tips
- Each genre should have **20+ questions** so that each quiz (8 questions) feels fresh
- Mix difficulty levels: some easy, some medium, some hard
- Keep questions concise — they need to fit on a mobile screen
- Double-check that `correctIndex` points to the right answer!

---

## Adding a New Genre

1. **Add the genre definition** to `assets/data/genres.json`:
```json
{
  "id": "food",
  "name": "Food & Cooking",
  "description": "Culinary trivia from around the world",
  "iconAsset": "assets/images/genres/food.png",
  "quizFile": "assets/data/genres/food.json",
  "color": "#FF8A65"
}
```

2. **Create the quiz file** at `assets/data/genres/food.json` with 20+ questions using the format above.

3. **Add a genre icon** at `assets/images/genres/food.png` (recommended: 256x256px, transparent background).

4. **Add an icon mapping** in `lib/screens/home/genre_card.dart` in the `_genreIcon()` method:
```dart
case 'food':
  return Icons.restaurant_rounded;
```

5. **Register the new assets** if needed — the `pubspec.yaml` already includes the `assets/data/genres/` and `assets/images/genres/` directories.

---

## Library Items

Library items are decorations players can buy for their reading room using braincoins. All items are defined in `assets/data/library_items.json`.

### Adding a new item

1. **Add the item image** to `assets/images/library/items/` (PNG with transparent background).

2. **Add the item entry** to `assets/data/library_items.json`:
```json
{
  "id": "telescope",
  "name": "Brass Telescope",
  "description": "Gaze at the stars from your library",
  "category": "decorations",
  "price": 25,
  "imageAsset": "assets/images/library/items/telescope.png",
  "posX": 0.80,
  "posY": 0.40,
  "width": 0.08,
  "height": 0.18,
  "zIndex": 15,
  "slotId": null
}
```

### Item format

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Unique identifier |
| `name` | string | Display name in the shop |
| `description` | string | Short description |
| `category` | string | One of: `books`, `furniture`, `pets`, `plants`, `lighting`, `decorations` |
| `price` | int | Cost in braincoins |
| `imageAsset` | string | Path to the item image |
| `posX` | double | Horizontal position in the room (0.0 = left edge, 1.0 = right edge) |
| `posY` | double | Vertical position in the room (0.0 = top, 1.0 = bottom) |
| `width` | double | Item width relative to room (0.0 - 1.0) |
| `height` | double | Item height relative to room (0.0 - 1.0) |
| `zIndex` | int | Layering order (higher = drawn on top) |
| `slotId` | string? | If set, this item replaces base furniture with that slot (e.g. `"desk"`, `"chair"`) |

### Position guide

The room is rendered as a full-screen area. Positions are normalized from 0.0 to 1.0:

```
(0,0) ─────────────────── (1,0)
  │  Window area    ~0.05  │
  │  Bookshelf      ~0.04-0.36  │
  │  Wall items     ~0.36-0.55  │
  │  Desk area      ~0.55-0.67  │
  │  Chair/floor    ~0.67-0.90  │
(0,1) ─────────────────── (1,1)
```

### Slot system

Items with a `slotId` replace the base furniture:
- `"desk"` — replaces the basic desk
- `"chair"` — replaces the basic chair
- `null` — item is additive (placed on top of the scene)

Only one item per slot can be active. If a player buys multiple desk upgrades, the most recently purchased one is shown.

### Pricing guide

| Category | Suggested range | Examples |
|----------|----------------|----------|
| Plants | 8-22 | Small pots, hanging ferns |
| Lighting | 10-20 | Candles, lamps |
| Books | 12-25 | Book sets for shelves |
| Decorations | 15-30 | Globe, clock, paintings |
| Furniture | 25-55 | Desk/chair upgrades, rugs |
| Pets | 20-60 | Cats, birds, fish |
