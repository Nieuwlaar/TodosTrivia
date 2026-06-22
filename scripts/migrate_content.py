#!/usr/bin/env python3
"""One-shot migration: old flat genre JSONs -> new domain/subcategory/level tree.

Old: assets/data/genres.json + assets/data/genres/{genre}.json (8 files)
New: assets/data/domains.json + assets/data/subcategories.json +
     assets/data/questions/{domain}/{subcategory}_l1.json

All ported questions tag level=1. L2-L4 remain to be authored.
The sports/entertainment genres are folded into the closest PPT domain:
- entertainment -> art (pop-culture as modern art)
- sports is retired (no PPT-defined home; the trivia framing skews educational)
"""
import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "assets/data"
OLD_GENRES_DIR = DATA / "genres"
OLD_GENRES_FILE = DATA / "genres.json"
NEW_QUESTIONS_DIR = DATA / "questions"


def load_old_questions(genre_id):
    with open(OLD_GENRES_DIR / f"{genre_id}.json") as f:
        data = json.load(f)
    qs = data["questions"] if isinstance(data, dict) else data
    return qs


DOMAINS = [
    {
        "id": "literature",
        "name": "Literature",
        "description": "Great books, poetry, authors, and literary movements.",
        "color": "#A02B93",
        "iconAsset": "assets/images/domains/literature.png",
    },
    {
        "id": "art",
        "name": "Art",
        "description": "Painting, sculpture, music, film, and creative movements.",
        "color": "#E97132",
        "iconAsset": "assets/images/domains/art.png",
    },
    {
        "id": "geography",
        "name": "Geography",
        "description": "Countries, capitals, landforms, and the natural world.",
        "color": "#0F9ED5",
        "iconAsset": "assets/images/domains/geography.png",
    },
    {
        "id": "history",
        "name": "History",
        "description": "Civilizations, wars, leaders, and turning points.",
        "color": "#156082",
        "iconAsset": "assets/images/domains/history.png",
    },
    {
        "id": "science",
        "name": "Science",
        "description": "Physics, biology, chemistry, nature, and technology.",
        "color": "#196B24",
        "iconAsset": "assets/images/domains/science.png",
    },
]

# Each tuple: (subcategory_id, domain_id, name, description, source_genre_id)
SUBCATEGORIES = [
    ("literature_classics", "literature", "Classics",
     "Great works from Shakespeare to Hemingway.", "art_and_literature"),
    ("art_masterpieces", "art", "Masterpieces",
     "Famous films, music, and pop-culture touchstones.", "entertainment"),
    ("geography_world", "geography", "World Geography",
     "Countries, capitals, and the physical world.", "geography"),
    ("history_world", "history", "World History",
     "Key events, leaders, and turning points across civilizations.",
     "history"),
    ("science_basics", "science", "Science Basics",
     "Physics, chemistry, and the fundamental sciences.", "science"),
    ("science_nature", "science", "Nature",
     "Plants, animals, and the natural environment.", "nature"),
    ("science_technology", "science", "Technology",
     "Gadgets, computing, and modern engineering.", "technology"),
]


def migrate():
    # Write domains.json
    with open(DATA / "domains.json", "w") as f:
        json.dump(DOMAINS, f, indent=2)
    print(f"wrote {DATA / 'domains.json'}")

    # Write subcategories.json
    subs_out = [
        {
            "id": sid,
            "domainId": did,
            "name": name,
            "description": desc,
        }
        for (sid, did, name, desc, _) in SUBCATEGORIES
    ]
    with open(DATA / "subcategories.json", "w") as f:
        json.dump(subs_out, f, indent=2)
    print(f"wrote {DATA / 'subcategories.json'}")

    # Write per-subcategory question files (level 1)
    for sid, did, name, _, source_genre in SUBCATEGORIES:
        old_qs = load_old_questions(source_genre)
        new_qs = []
        for q in old_qs:
            new_qs.append({
                "id": q["id"],
                "question": q["question"],
                "options": q["options"],
                "correctIndex": q["correctIndex"],
                "explanation": q.get("explanation"),
                "deepDive": None,
                "level": 1,
                "subcategoryId": sid,
            })
        out_dir = NEW_QUESTIONS_DIR / did
        out_dir.mkdir(parents=True, exist_ok=True)
        out_path = out_dir / f"{sid.replace(did + '_', '', 1)}_l1.json"
        with open(out_path, "w") as f:
            json.dump({"questions": new_qs}, f, indent=2)
        print(f"wrote {out_path} ({len(new_qs)} questions)")

    # Remove old flat structure
    if OLD_GENRES_FILE.exists():
        OLD_GENRES_FILE.unlink()
        print(f"removed {OLD_GENRES_FILE}")
    if OLD_GENRES_DIR.exists():
        shutil.rmtree(OLD_GENRES_DIR)
        print(f"removed {OLD_GENRES_DIR}")


if __name__ == "__main__":
    migrate()
