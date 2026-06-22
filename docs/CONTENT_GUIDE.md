# Todos Trivia — Content & Asset Guide for the Designer

This app is a Flutter mobile app. Content comes in through three channels: **Excel (questions)**, **PNG images**, and a few **small JSON files** that define the taxonomy. Everything else is code.

## 1. Recommended handoff workflow

The designer never needs to open Flutter or Dart. Drop files into a shared folder (Drive / Dropbox) with this structure:

```
HANDOFF/
├── questions.xlsx                # master spreadsheet, one sheet per subcategory
├── domains/                      # five circular domain icons
├── library/
│   ├── room_bg.png               # empty room with no furniture
│   └── items/                    # individual item PNGs, transparent bg
├── portraits/                    # optional — for deep-dive pages (authors, scientists…)
└── splash/
    └── hero.png                  # title-screen hero image
```

When a batch lands, the dev will: (a) run an Excel→JSON pass for questions, (b) drop PNGs into `assets/images/...`, (c) update `pubspec.yaml` / subcategory metadata as needed.

---

## 2. Questions — Excel format

One `.xlsx` file. **One worksheet per subcategory**. Worksheet name = `subcategoryId` (e.g. `literature_classics`, `science_basics`). Columns, in order:

| Column | Required | Notes |
|---|---|---|
| `id` | yes | short unique slug, e.g. `lit_c_012`. Never reuse an id once published. |
| `level` | yes | integer 1–4 (difficulty) |
| `question` | yes | plain text, 1–2 sentences |
| `optionA` … `optionD` | yes | four options, plain text |
| `correctLetter` | yes | one of `A`, `B`, `C`, `D` |
| `explanation` | yes | ~30 words, shown immediately after answering |
| `deepDiveTitle` | optional | bold heading on the deep-dive page (e.g. "Ernest Hemingway") |
| `deepDiveBody` | optional | 1–2 paragraphs, shown if player taps "learn more" |
| `deepDiveImage` | optional | filename only, e.g. `hemingway.png` (must also land in `portraits/`) |

~40 questions per level is a good target (10 for level 1, ~45 for levels 2–4 per the original design). Target totals per subcategory: ~150 questions.

---

## 3. Taxonomy — domains & subcategories

These live in **two tiny JSON files**. They can be maintained in a small spreadsheet and the dev will convert:

**`domains.json`** (top-level categories shown on home screen)

| id | name | description | color (hex) | iconAsset |
|---|---|---|---|---|

**`subcategories.json`** (children of domains)

| id | domainId | name | description |
|---|---|---|---|

Conventions:
- `id` is lowercase snake_case. Subcategory ids prefix the domain: `literature_classics`, `literature_modern_contemporary`.
- The existing five domains are `literature`, `art`, `geography`, `history`, `science`. Adding Entertainment / Tech / Sports later is a JSON edit + one new icon each.

---

## 4. Images — shared rules

- **Format**: PNG with transparent background unless specified otherwise.
- **Color mode**: sRGB.
- **Max file size per image**: 500 KB (aggressive compression expected; these are mobile assets). For AI-generated stock at 2048×2048, pass through TinyPNG or `pngquant` before handover.
- **No text in images**. Any labels (item names, section titles) are rendered by the app in the UI font. Text baked into PNGs can't be translated and blurs on small screens.
- **File naming**: lowercase, underscores, no spaces, `.png`. Must match the `id`/asset path exactly.

---

## 5. Image assets — the full shopping list

### A. Domain icons (5 total, one per top-level category)

- **Path**: `assets/images/domains/{id}.png`
- **Size**: 512×512 square
- **Composition**: the subject artwork is a **circle**, centered, with ~10% margin on all sides. Background fully transparent.
- **Critical**: current icons contain bits of neighboring circles bleeding into the square — code currently clips a circle on top to hide that, but the real fix is **each icon cropped as a single standalone circle with nothing else in the frame**.
- Files needed: `literature.png`, `art.png`, `geography.png`, `history.png`, `science.png`.
- Style tip: keep all five icons visually consistent (same line weight, same color palette, same rendering style) — they sit in a grid together.

### B. Subcategory icons (one per subcategory, currently ~10 needed)

- **Path**: `assets/images/subcategories/{subcategoryId}.png`
- **Size**: 256×256
- **Composition**: same transparent-circle rules, simpler/flatter style than domain icons.
- These appear as small icons inside domain pages (e.g. "Classics", "Modern & Contemporary" rows under Literature).

### C. Library room background (1 image)

- **Path**: `assets/images/library/room_bg.png`
- **Aspect ratio**: **617 × 805 portrait (≈ 0.766)** — hard constraint, code aspect-ratios the container to this. Ideal export: **1234 × 1610** (2×) or higher at the same aspect.
- **Content**: an empty cozy room — wooden floor, wallpaper/walls, windows/lamp as permanent fixtures, **empty shelves / empty desk / empty corners where items will be placed**. No pre-filled books, no furniture that isn't permanent.
- When the player buys items, those PNGs are overlaid on top of this bg at designer-specified coordinates (see next section).

### D. Library items (28 items currently spec'd in `library_items.json`; 3 PNGs exist)

Each item is a single PNG, transparent background.

- **Path**: `assets/images/library/items/{item_id}.png`
- **Aspect ratio**: **must match the `width`/`height` fraction in the JSON**. Example: if JSON says `"width": 0.12, "height": 0.18`, the item occupies 12% × 18% of the room area; its aspect is `12/18 = 0.666` (portrait). The PNG should be the same aspect so it doesn't squish.
- **Recommended resolution**: whatever renders sharp when placed at its size on a phone ~6×4 inches. Rule of thumb: item's final pixel footprint ≈ `width × 1200` = ~150 px wide. Export at **3×** that (~450 px on the long edge), up to 1024 px max.
- **Style**: isometric or front-view, consistent shadow direction and palette across all items, no floor/ground baked in (item sits on the room bg's floor).

**The 28 items already listed in `assets/data/library_items.json`:**

| Category | IDs needed |
|---|---|
| **Books** (spine / stack) | `book_classics`, `book_science`, `book_poetry`, `book_history`, `book_art`, `book_geography` |
| **Furniture** | `desk_oak`, `chair_reading`, `armchair_velvet`, `rug_persian`, `bookshelf_tall` |
| **Lighting** | `lamp_desk`, `lamp_floor`, `lamp_fairy` |
| **Plants** | `plant_fern`, `plant_monstera`, `plant_succulent`, `plant_flowers` |
| **Pets** | `pet_cat`, `pet_dog`, `pet_bird`, `pet_fish` |
| **Decorations** | `painting_landscape`, `painting_abstract`, `clock_grandfather` ✅, `clock_wall` ✅, `clock_cuckoo` ✅, `globe_antique`, `telescope_brass` |

Clocks already delivered. The other 25 are the concrete list.

**Placement workflow:** The designer marks item positions directly on a copy of the room background (screenshots annotated in PowerPoint / Figma), the dev translates the annotations into `posX`/`posY`/`width`/`height` fractions in the JSON. He doesn't touch JSON.

### E. Deep-dive portraits (optional, per question)

- **Path**: `assets/images/portraits/{subject_slug}.png`
- **Size**: 512 × 768 portrait (aspect ~0.667)
- **Content**: headshot / portrait / illustration of the subject (author, scientist, artist, historical figure, place).
- Referenced by the `deepDiveImage` column in the Excel questions sheet.
- Nice-to-have, not blocking MVP. Can ship questions without any and add portraits later.

### F. Splash / title hero (1 image)

- **Path**: `assets/images/splash/hero.png`
- **Size**: anything portrait, 1024 × 1536 is a good target
- **Content**: the brand hero image (PPT slide 1 had a cozy library illustration).
- Already delivered; only replace if restyling the title screen.

### G. Leaderboard / settings panels (post-MVP)

Not needed until those screens are built. PPT slides 7 and 10 flagged them as future work.

---

## 6. File size budgets

Mobile app install size matters. Rough caps:

- Room bg ≤ 500 KB
- Each domain icon ≤ 80 KB
- Each library item ≤ 120 KB
- Each portrait ≤ 200 KB
- Splash hero ≤ 800 KB

Total assets ballpark: under 20 MB for the current MVP scope.

---

## 7. What NOT to send

- Videos, animations, Lottie files — not wired up, skip.
- Raw AI generations with watermarks / missing backgrounds — clean them up before handover.
- Baked-in text (labels, titles, captions on images) — rendered by the app.
- Single-file PSDs / PPTX — working format only. For handover, flatten to PNG.
- Anything outside the list above — ask first so we don't build around an asset that won't get used.

---

## 8. Iteration cadence

- **Questions**: ship in batches per subcategory. One Excel sheet arrives → within a day, it's playable in the app.
- **Images**: ship in batches per category (e.g. "all 4 plants", "all 6 books"). Missing items are silently invisible in the library, so partial batches are safe.
- **Taxonomy changes** (new domain, new subcategory): ping the dev first — those also need a JSON update and affect unlock logic.
