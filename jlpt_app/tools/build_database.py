"""
JLPT Word Database Builder

Downloads open-source datasets and builds a SQLite database for the JLPT learning app.

Data sources:
- yomitan-jlpt-vocab: JLPT level tagged word lists with JMdict IDs
- KANJIDIC2: Kanji character data with Korean readings (음독)

Output: assets/jlpt_words.db
"""

import csv
import gzip
import io
import json
import os
import sqlite3
import sys
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

SCRIPT_DIR = Path(__file__).parent
PROJECT_DIR = SCRIPT_DIR.parent
ASSETS_DIR = PROJECT_DIR / "assets"
CACHE_DIR = SCRIPT_DIR / "cache"

JLPT_CSV_BASE = "https://raw.githubusercontent.com/stephenmk/yomitan-jlpt-vocab/main/original_data"
KANJIDIC2_URL = "https://www.edrdg.org/kanjidic/kanjidic2.xml.gz"

DB_PATH = ASSETS_DIR / "jlpt_words.db"


def download_file(url: str, dest: Path, is_gzip: bool = False) -> Path:
    if dest.exists():
        print(f"  [cached] {dest.name}")
        return dest
    print(f"  Downloading {url} ...")
    req = urllib.request.Request(url, headers={"User-Agent": "JLPT-App-Builder/1.0"})
    with urllib.request.urlopen(req) as response:
        data = response.read()
    if is_gzip:
        data = gzip.decompress(data)
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_bytes(data)
    print(f"  Saved to {dest.name} ({len(data)} bytes)")
    return dest


def download_jlpt_csvs() -> dict[int, Path]:
    """Download N5-N1 CSV files."""
    paths = {}
    for level in range(1, 6):
        url = f"{JLPT_CSV_BASE}/n{level}.csv"
        dest = CACHE_DIR / f"n{level}.csv"
        download_file(url, dest)
        paths[level] = dest
    return paths


def download_kanjidic2() -> Path:
    """Download KANJIDIC2 XML."""
    dest = CACHE_DIR / "kanjidic2.xml"
    return download_file(KANJIDIC2_URL, dest, is_gzip=True)


def parse_kanjidic2(xml_path: Path) -> dict[str, dict]:
    """Parse KANJIDIC2 XML and extract Korean readings and English meanings for each kanji."""
    print("  Parsing KANJIDIC2 XML...")
    kanji_data = {}
    tree = ET.parse(xml_path)
    root = tree.getroot()

    for character in root.findall("character"):
        literal = character.findtext("literal")
        if not literal:
            continue

        korean_h = ""
        korean_r = ""
        meanings_en = []

        rm = character.find("reading_meaning")
        if rm is None:
            continue

        for rmgroup in rm.findall("rmgroup"):
            for reading in rmgroup.findall("reading"):
                r_type = reading.get("r_type", "")
                if r_type == "korean_h":
                    korean_h = reading.text or ""
                elif r_type == "korean_r":
                    korean_r = reading.text or ""

            for meaning in rmgroup.findall("meaning"):
                if meaning.get("m_lang") is None:  # English (default)
                    meanings_en.append(meaning.text or "")

        if korean_h or meanings_en:
            # Build Korean-style meaning: e.g., "먹을 식" from meaning + korean_h
            # For now, use English meaning + Korean reading
            en_meaning = meanings_en[0] if meanings_en else ""
            kanji_meaning = f"{en_meaning} {korean_h}".strip() if korean_h else en_meaning

            kanji_data[literal] = {
                "korean_h": korean_h,
                "korean_r": korean_r,
                "meanings_en": meanings_en,
                "kanji_meaning": kanji_meaning,
            }

    print(f"  Parsed {len(kanji_data)} kanji entries")
    return kanji_data


def parse_jlpt_csv(csv_path: Path) -> list[dict]:
    """Parse a yomitan-jlpt-vocab CSV file.

    CSV format (no header): jmdict_id, kana, kanji, english_def
    """
    words = []
    raw = csv_path.read_bytes()
    text = raw.decode("utf-8")
    reader = csv.reader(io.StringIO(text))
    next(reader, None)  # Skip header row
    for row in reader:
        if len(row) < 4:
            continue
        jmdict_id, kana, kanji, english_def = row[0], row[1], row[2], row[3]
        word_text = kanji if kanji.strip() else kana
        words.append({
            "jmdict_id": jmdict_id.strip(),
            "word": word_text.strip(),
            "reading": kana.strip(),
            "meaning": english_def.strip(),
        })
    return words


def extract_kanji_chars(word: str) -> list[str]:
    """Extract individual kanji characters from a word."""
    kanji_chars = []
    for ch in word:
        cp = ord(ch)
        # CJK Unified Ideographs: U+4E00 - U+9FFF
        # CJK Extension A: U+3400 - U+4DBF
        if (0x4E00 <= cp <= 0x9FFF) or (0x3400 <= cp <= 0x4DBF):
            kanji_chars.append(ch)
    return kanji_chars


def create_database(db_path: Path) -> sqlite3.Connection:
    """Create SQLite database with schema."""
    if db_path.exists():
        db_path.unlink()
    db_path.parent.mkdir(parents=True, exist_ok=True)

    conn = sqlite3.connect(str(db_path))
    conn.executescript("""
        CREATE TABLE words (
            id          INTEGER PRIMARY KEY AUTOINCREMENT,
            word        TEXT NOT NULL,
            reading     TEXT NOT NULL,
            meaning_ko  TEXT NOT NULL,
            jlpt_level  INTEGER NOT NULL
        );
        CREATE INDEX idx_words_jlpt ON words(jlpt_level);

        CREATE TABLE word_kanji (
            id            INTEGER PRIMARY KEY AUTOINCREMENT,
            word_id       INTEGER NOT NULL REFERENCES words(id),
            kanji         TEXT NOT NULL,
            kanji_meaning TEXT NOT NULL
        );
        CREATE INDEX idx_word_kanji_word ON word_kanji(word_id);

        CREATE TABLE review_cards (
            id               INTEGER PRIMARY KEY AUTOINCREMENT,
            word_id          INTEGER NOT NULL UNIQUE REFERENCES words(id),
            easiness_factor  REAL NOT NULL DEFAULT 2.5,
            interval_days    INTEGER NOT NULL DEFAULT 0,
            repetitions      INTEGER NOT NULL DEFAULT 0,
            next_review_date TEXT NOT NULL,
            last_review_date TEXT
        );
        CREATE INDEX idx_review_next ON review_cards(next_review_date);

        CREATE TABLE study_log (
            id          INTEGER PRIMARY KEY AUTOINCREMENT,
            word_id     INTEGER NOT NULL REFERENCES words(id),
            quality     INTEGER NOT NULL,
            studied_at  TEXT NOT NULL
        );
        CREATE INDEX idx_study_log_date ON study_log(studied_at);

        CREATE TABLE user_settings (
            key   TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );
    """)
    return conn


def populate_database(
    conn: sqlite3.Connection,
    jlpt_csv_paths: dict[int, Path],
    kanji_data: dict[str, dict],
):
    """Populate the database with word and kanji data."""
    cursor = conn.cursor()
    total_words = 0
    total_kanji_links = 0

    for level in range(5, 0, -1):  # N5 first, then N4, ..., N1
        csv_path = jlpt_csv_paths[level]
        words = parse_jlpt_csv(csv_path)
        print(f"  N{level}: {len(words)} words")

        seen = set()
        for w in words:
            # Deduplicate by (word, reading)
            key = (w["word"], w["reading"])
            if key in seen:
                continue
            seen.add(key)

            cursor.execute(
                "INSERT INTO words (word, reading, meaning_ko, jlpt_level) VALUES (?, ?, ?, ?)",
                (w["word"], w["reading"], w["meaning"], level),
            )
            word_id = cursor.lastrowid
            total_words += 1

            # Link kanji characters
            kanji_chars = extract_kanji_chars(w["word"])
            for ch in kanji_chars:
                if ch in kanji_data:
                    kd = kanji_data[ch]
                    cursor.execute(
                        "INSERT INTO word_kanji (word_id, kanji, kanji_meaning) VALUES (?, ?, ?)",
                        (word_id, ch, kd["kanji_meaning"]),
                    )
                    total_kanji_links += 1

    conn.commit()
    print(f"\n  Total: {total_words} words, {total_kanji_links} kanji links")


def print_stats(conn: sqlite3.Connection):
    """Print database statistics."""
    cursor = conn.cursor()
    print("\n=== Database Statistics ===")
    for level in range(5, 0, -1):
        cursor.execute("SELECT COUNT(*) FROM words WHERE jlpt_level = ?", (level,))
        count = cursor.fetchone()[0]
        cursor.execute(
            "SELECT COUNT(DISTINCT wk.word_id) FROM word_kanji wk "
            "JOIN words w ON wk.word_id = w.id WHERE w.jlpt_level = ?",
            (level,),
        )
        kanji_words = cursor.fetchone()[0]
        print(f"  N{level}: {count} words ({kanji_words} with kanji data)")

    cursor.execute("SELECT COUNT(*) FROM word_kanji")
    total_kanji = cursor.fetchone()[0]
    print(f"  Total kanji links: {total_kanji}")

    # Sample entries
    print("\n=== Sample Entries ===")
    cursor.execute(
        "SELECT w.word, w.reading, w.meaning_ko, w.jlpt_level FROM words w "
        "WHERE w.jlpt_level = 5 LIMIT 5"
    )
    for row in cursor.fetchall():
        print(f"  {row[0]} ({row[1]}) - {row[2]} [N{row[3]}]")

    # Sample kanji
    print("\n=== Sample Kanji ===")
    cursor.execute(
        "SELECT w.word, wk.kanji, wk.kanji_meaning FROM words w "
        "JOIN word_kanji wk ON w.id = wk.word_id "
        "WHERE w.jlpt_level = 5 LIMIT 5"
    )
    for row in cursor.fetchall():
        print(f"  {row[0]} -> {row[1]}: {row[2]}")


def main():
    # Ensure UTF-8 output on Windows
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")

    print("=" * 50)
    print("JLPT Word Database Builder")
    print("=" * 50)

    print("\n[1/4] Downloading JLPT vocabulary CSVs...")
    jlpt_csv_paths = download_jlpt_csvs()

    print("\n[2/4] Downloading KANJIDIC2...")
    kanjidic2_path = download_kanjidic2()

    print("\n[3/4] Parsing KANJIDIC2...")
    kanji_data = parse_kanjidic2(kanjidic2_path)

    print("\n[4/4] Building database...")
    conn = create_database(DB_PATH)
    populate_database(conn, jlpt_csv_paths, kanji_data)
    print_stats(conn)
    conn.close()

    print(f"\nDatabase saved to: {DB_PATH}")
    print(f"File size: {DB_PATH.stat().st_size / 1024:.1f} KB")
    print("\nDone!")


if __name__ == "__main__":
    main()
