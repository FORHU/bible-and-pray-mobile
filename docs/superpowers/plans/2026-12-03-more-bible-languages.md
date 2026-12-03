# More Bible Languages Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Offer seven more wldeh/bible-api translations (Arabic, Central Kurdish, Chichewa, Czech, Ewe, Serbian, Spanish) next to English and German, with Arabic and Kurdish laid out right to left in the app.

**Architecture:**
- **API:** each translation becomes its own file in `src/models/translations/`. A one-off admission script (`npm run translation:admit -- <id>`) writes those files: it reads a wldeh text at the pinned revision, matches its localized folders to our canonical books by shape, and checks every chapter. `Translation` gains `textDirection`, which `/versions` and offline downloads already pass along.
- **App:** `Edition` and `OfflineBook` read `textDirection`, and `ChapterStore` exposes it. Scripture widgets lay out right to left when it says `rtl`.

**Tech Stack:**
- API: TypeScript 5.3, Express 4, axios, Joi, mocha + chai + supertest, ts-node.
- App: Flutter 3.50 / Dart 3.14, `material_ui`, `flutter_test`, `http/testing` `MockClient`.

**Spec:** `docs/superpowers/specs/2026-12-03-more-bible-languages-design.md`

**Conventions:**
- Both repositories are on branch `feat/bible-module`: `bible-and-pray-api` and `bible-and-pray-mobile`, side by side under `Documents/GitHub`.
- The shell is Git Bash on Windows. `yarn` is not installed, so use `npm run …` and `npx …`.
- **API:**
  - Run a single test file with `npx mocha --require ts-node/register test/<file>.spec.ts`, from `bible-and-pray-api`.
  - Type-check with `npx tsc --noEmit -p .`.
  - Database-backed suites skip unless `TEST_DATABASE_URL` is set. Never point it at the dev database `bible_and_pray`.
- **App:**
  - Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
  - Keep lines up to 120 characters.
  - Run `flutter analyze` and `flutter test` from `bible-and-pray-mobile`.
- **Commits:** end every commit message with the line `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. The commands below pass it as a second `-m`.
- **Stray processes:** stopping a background `ts-node` or `flutter run -d web-server` leaves its process holding the port on this machine. Afterwards, find it with `netstat -ano | grep ":<port> .*LISTENING"` and stop it with `taskkill //PID <pid> //F`.

---

## File map

**bible-and-pray-api**

| File | Status | Responsibility |
| --- | --- | --- |
| `src/models/canon.ts` | create | the 66 canonical books (moved out of `bible.model.ts`; imports nothing) |
| `src/models/translations/define.ts` | create | `defineTranslation(meta, rows)`, `TranslationMeta`, `BookRow` |
| `src/models/translations/en-asv.ts` | create | English ASV (moved) |
| `src/models/translations/de-tkw.ts` | create | German TKW (moved) |
| `src/models/translations/index.ts` | create | `translations`, in `/versions` order |
| `src/models/translations/{arb-kehm,ckb-okss,ny-tccl,cs-bkr,ee-oal,sr-Latn-srp1865,es-bes}.ts` | generated | written by the admission script |
| `src/models/bible.model.ts` | modify | types (`Translation.textDirection`), lookups, re-exports |
| `src/routes/bible-docs.route.ts` | modify | `/versions` schema |
| `src/services/bible.service.ts` | modify | export `providerGet` |
| `src/scripts/admission/match.ts` | create | folder → canonical book matching |
| `src/scripts/admission/check.ts` | create | one chapter's checks |
| `src/scripts/admission/render.ts` | create | writes a translation file's source |
| `src/scripts/admission/sources.ts` | create | per text: name, credit, direction, hand mappings |
| `src/scripts/admit-translation.ts` | create | the CLI |
| `package.json` | modify | `translation:admit` script |
| `test/translations.spec.ts` | create | consistency of every translation file |
| `test/admission-match.spec.ts`, `test/admission-check.spec.ts`, `test/admission-render.spec.ts` | create | the admission parts |
| `test/bible-translations.spec.ts` | modify | `/versions` list, Arabic books and folder |
| `README.md` | modify | Bible module section |

**bible-and-pray-mobile**

| File | Status | Responsibility |
| --- | --- | --- |
| `lib/features/bible/models/edition.dart` | modify | `textDirection` |
| `lib/features/library/models/offline_book.dart` | modify | `textDirection` (bundle and storage) |
| `lib/features/bible/api/mock_bible_data.dart` | modify | Arabic edition, Arabic Genesis 1:1–5 |
| `lib/features/bible/api/mock_bible_repository.dart` | modify | serve the Arabic text |
| `lib/features/library/api/mock_library_repository.dart` | modify | downloads carry the direction |
| `lib/features/bible/stores/chapter_store.dart` | modify | `textDirection` |
| `lib/features/bible/components/verse_row.dart` | modify | right-to-left layout |
| `lib/features/bible/views/chapter_view.dart` | modify | pass the direction to rows |
| `lib/features/bible/sheets/verse_sheet.dart` | modify | verse text direction |
| `lib/features/home/components/verse_of_the_day_card.dart` | modify | verse text direction |
| `test/features/bible/edition_test.dart` | create | parsing |
| `test/features/bible/verse_row_test.dart` | create | right-to-left row |
| `test/features/library/offline_library_test.dart`, `test/features/chapter_store_test.dart`, `test/features/mock_repositories_test.dart`, `test/features/bible_store_test.dart`, `test/flows/bible_flow_test.dart`, `test/features/bible/api_live_shapes_test.dart` | modify | as below |
| `test/fixtures/api/versions.json`, `test/fixtures/api/progress-<id>.json` (7 new) | re-record / create | from the running API |
| `README.md`, `docs/superpowers/specs/2026-12-03-bible-module-design.md`, `docs/superpowers/specs/2026-12-03-more-bible-languages-design.md` | modify | docs |

---

## Part 1: API (`bible-and-pray-api`)

### Task 1: Canon module and one file per translation (refactor, no behaviour change)

`bible.model.ts` will import the translations, and the translation files need the canon. If the
canon stayed in `bible.model.ts`, that would be an import cycle, and under CommonJS one side would
load `undefined`. So the canon moves to `canon.ts`, which imports nothing. The translation files
import only types from `bible.model.ts`; type imports are erased at compile time, so no runtime
cycle remains.

**Files:**
- Create: `src/models/canon.ts`, `src/models/translations/define.ts`, `src/models/translations/en-asv.ts`, `src/models/translations/de-tkw.ts`, `src/models/translations/index.ts`
- Modify: `src/models/bible.model.ts` (whole file)

- [ ] **Step 1: Confirm the baseline is green**

Run: `npx mocha --require ts-node/register test/bible-translations.spec.ts test/bible.spec.ts`
Expected: all passing.

- [ ] **Step 2: Create `src/models/canon.ts`**

```ts
/**
 * The 66 canonical books in reading order: our book id (stable across every translation and used
 * by voice-overs and purchases), the English name, the chapter count in the English translations
 * and the verse count (KJV numbering; 31,102 in all).
 *
 * This module imports nothing, so translation files can use it without an import cycle.
 */
const canon: [string, number, number][] = [
  ["Genesis", 50, 1533], ["Exodus", 40, 1213], ["Leviticus", 27, 859], ["Numbers", 36, 1288],
  ["Deuteronomy", 34, 959], ["Joshua", 24, 658], ["Judges", 21, 618], ["Ruth", 4, 85],
  ["1 Samuel", 31, 810], ["2 Samuel", 24, 695], ["1 Kings", 22, 816], ["2 Kings", 25, 719],
  ["1 Chronicles", 29, 942], ["2 Chronicles", 36, 822], ["Ezra", 10, 280], ["Nehemiah", 13, 406],
  ["Esther", 10, 167], ["Job", 42, 1070], ["Psalms", 150, 2461], ["Proverbs", 31, 915],
  ["Ecclesiastes", 12, 222], ["Song of Solomon", 8, 117], ["Isaiah", 66, 1292], ["Jeremiah", 52, 1364],
  ["Lamentations", 5, 154], ["Ezekiel", 48, 1273], ["Daniel", 12, 357], ["Hosea", 14, 197],
  ["Joel", 3, 73], ["Amos", 9, 146], ["Obadiah", 1, 21], ["Jonah", 4, 48], ["Micah", 7, 105],
  ["Nahum", 3, 47], ["Habakkuk", 3, 56], ["Zephaniah", 3, 53], ["Haggai", 2, 38],
  ["Zechariah", 14, 211], ["Malachi", 4, 55], ["Matthew", 28, 1071], ["Mark", 16, 678],
  ["Luke", 24, 1151], ["John", 21, 879], ["Acts", 28, 1007], ["Romans", 16, 433],
  ["1 Corinthians", 16, 437], ["2 Corinthians", 13, 257], ["Galatians", 6, 149], ["Ephesians", 6, 155],
  ["Philippians", 4, 104], ["Colossians", 4, 95], ["1 Thessalonians", 5, 89], ["2 Thessalonians", 3, 47],
  ["1 Timothy", 6, 113], ["2 Timothy", 4, 83], ["Titus", 3, 46], ["Philemon", 1, 25], ["Hebrews", 13, 303],
  ["James", 5, 108], ["1 Peter", 5, 105], ["2 Peter", 3, 61], ["1 John", 5, 105], ["2 John", 1, 13],
  ["3 John", 1, 14], ["Jude", 1, 25], ["Revelation", 22, 404],
];

export type CanonicalBook = { id: string; name: string; order: number; chapters: number; verses: number };

export const canonicalBooks: CanonicalBook[] = canon.map(([name, chapters, verses], index) => ({
  id: name.toLowerCase().replace(/ /g, ""),
  name,
  order: index + 1,
  chapters,
  verses,
}));

export const totalVerses = canonicalBooks.reduce((sum, book) => sum + book.verses, 0);

export const findCanonicalBook = (id: string) => canonicalBooks.find(book => book.id === id);
```

- [ ] **Step 3: Create `src/models/translations/define.ts`**

```ts
import type { Translation, TranslationBook } from "../bible.model";
import { canonicalBooks } from "../canon";

/** A translation's own facts, without its book table. */
export type TranslationMeta = Omit<Translation, "books">;

/** One book as a translation has it: canonical id, provider folder, name shown, chapter count. */
export type BookRow = [id: string, folder: string, name: string, chapters: number];

/**
 * Builds a translation from its facts and its 66 book rows. Throws when the rows are not the 66
 * canonical books in order, so a bad table fails at startup instead of serving the wrong book.
 */
export function defineTranslation(meta: TranslationMeta, rows: BookRow[]): Translation {
  if (rows.length !== canonicalBooks.length) {
    throw new Error(`${meta.id}: expected ${canonicalBooks.length} books, got ${rows.length}`);
  }
  const books: TranslationBook[] = rows.map(([id, folder, name, chapters], index) => {
    const book = canonicalBooks[index];
    if (id !== book.id) throw new Error(`${meta.id}: book ${index + 1} is ${id}, expected ${book.id}`);
    if (!Number.isInteger(chapters) || chapters < 1) throw new Error(`${meta.id}: ${id} has ${chapters} chapters`);
    return { ...book, folder, name, chapters };
  });
  return { ...meta, books };
}
```

- [ ] **Step 4: Create `src/models/translations/en-asv.ts`**

```ts
import { canonicalBooks } from "../canon";
import { BookRow, defineTranslation } from "./define";

/** English translations use the English names as folders (`songofsolomon`). */
export default defineTranslation(
  {
    id: "en-asv",
    name: "American Standard Version (1901)",
    abbreviation: "ASV",
    language: "English",
    languageCode: "en",
    attribution: "Public domain. Source: wldeh/bible-api.",
  },
  canonicalBooks.map((book): BookRow => [book.id, book.id, book.name, book.chapters]),
);
```

- [ ] **Step 5: Create `src/models/translations/de-tkw.ts`**

```ts
import { canonicalBooks } from "../canon";
import { BookRow, defineTranslation } from "./define";

/**
 * Kautzsch–Weizsäcker folders and names, in canonical order. "1.chonik" is the provider's own
 * spelling of the folder; the name shown is spelled correctly. Joel and Malachi follow the Hebrew
 * chapter division (4 and 3 chapters).
 */
const german: [string, string, number?][] = [
  ["1.mose", "1. Mose"], ["2.mose", "2. Mose"], ["3.mose", "3. Mose"], ["4.mose", "4. Mose"],
  ["5.mose", "5. Mose"], ["josua", "Josua"], ["richter", "Richter"], ["ruth", "Ruth"],
  ["1.samuel", "1. Samuel"], ["2.samuel", "2. Samuel"], ["1.könige", "1. Könige"], ["2.könige", "2. Könige"],
  ["1.chonik", "1. Chronik"], ["2.chronik", "2. Chronik"], ["esra", "Esra"], ["nehemia", "Nehemia"],
  ["esther", "Esther"], ["hiob", "Hiob"], ["psalmen", "Psalmen"], ["sprüche", "Sprüche"],
  ["prediger", "Prediger"], ["hohelied", "Hohelied"], ["jesaja", "Jesaja"], ["jeremia", "Jeremia"],
  ["klagelieder", "Klagelieder"], ["hesekiel", "Hesekiel"], ["daniel", "Daniel"], ["hosea", "Hosea"],
  ["joel", "Joel", 4], ["amos", "Amos"], ["obadja", "Obadja"], ["jona", "Jona"], ["micha", "Micha"],
  ["nahum", "Nahum"], ["habakuk", "Habakuk"], ["zephanja", "Zephanja"], ["haggai", "Haggai"],
  ["sacharja", "Sacharja"], ["maleachi", "Maleachi", 3], ["matthäus", "Matthäus"], ["markus", "Markus"],
  ["lukas", "Lukas"], ["johannes", "Johannes"], ["apostelgeschichte", "Apostelgeschichte"], ["römer", "Römer"],
  ["1.korinther", "1. Korinther"], ["2.korinther", "2. Korinther"], ["galater", "Galater"], ["epheser", "Epheser"],
  ["philipper", "Philipper"], ["kolosser", "Kolosser"], ["1.thessalonicher", "1. Thessalonicher"],
  ["2.thessalonicher", "2. Thessalonicher"], ["1.timotheus", "1. Timotheus"], ["2.timotheus", "2. Timotheus"],
  ["titus", "Titus"], ["philemon", "Philemon"], ["hebräer", "Hebräer"], ["jakobus", "Jakobus"],
  ["1.petrus", "1. Petrus"], ["2.petrus", "2. Petrus"], ["1.johannes", "1. Johannes"], ["2.johannes", "2. Johannes"],
  ["3.johannes", "3. Johannes"], ["judas", "Judas"], ["offenbarung", "Offenbarung"],
];

export default defineTranslation(
  {
    id: "de-tkw",
    name: "Textbibel von Kautzsch und Weizsäcker",
    abbreviation: "TKW",
    language: "Deutsch",
    languageCode: "de",
    attribution: "Public domain. Source: wldeh/bible-api.",
  },
  canonicalBooks.map((book, index): BookRow => {
    const [folder, name, chapters] = german[index];
    return [book.id, folder, name, chapters ?? book.chapters];
  }),
);
```

- [ ] **Step 6: Create `src/models/translations/index.ts`**

```ts
import deTkw from "./de-tkw";
import enAsv from "./en-asv";

/** The translations the app offers, in `/versions` order. The first, English (ASV), is the default. */
export const translations = [enAsv, deTkw];
```

- [ ] **Step 7: Replace `src/models/bible.model.ts` with**

```ts
import type { CanonicalBook } from "./canon";
import { translations } from "./translations";

export { canonicalBooks, findCanonicalBook, totalVerses } from "./canon";
export type { CanonicalBook } from "./canon";
export { translations };

/** The wldeh/bible-api commit every chapter is read from. Immutable, so chapters are cached for good. */
export const revision = "1d6987e268fcadb1e96ceb487e3d365a5e837f4a";

/** A book as one translation has it: localized name, provider folder and its own chapter count. */
export type TranslationBook = CanonicalBook & { folder: string };

export type Translation = {
  id: string;
  name: string;
  abbreviation: string;
  language: string;
  languageCode: string;
  attribution: string;
  books: TranslationBook[];
};

/** The first translation, English (ASV): the default. */
export const defaultTranslation = translations[0];

export const findTranslation = (id: string) => translations.find(item => item.id === id);

export const findTranslationBook = (version: string, book: string) =>
  findTranslation(version)?.books.find(item => item.id === book);

/** What `/versions` sends: everything but the book table. */
export const publicTranslation = ({ books: _books, ...rest }: Translation) => rest;

/** What `/:version/books` sends for one book. */
export const publicBook = ({ folder: _folder, ...rest }: TranslationBook) => rest;

export type ChapterRef = { version: string; book: string; chapter: number };
export type Verse = { verse: number; text: string };

export class ScriptureError extends Error {
  constructor(public readonly status: number, message: string) {
    super(message);
  }
}
```

This drops the unused exports `translation` and `books`, which were kept "for callers that only know
the original single translation". Nothing imports them any more.

- [ ] **Step 8: Check nothing used the dropped exports, then type-check**

Run: `grep -rnE "\b(translation|books)\b[^;]*from \"(\.\./)+(src/)?models/bible\.model\"" src test`
Expected: no output.

Run: `npx tsc --noEmit -p .`
Expected: no output.

- [ ] **Step 9: Run the tests**

Run: `npx mocha --require ts-node/register test/bible-translations.spec.ts test/bible.spec.ts test/reading.service.spec.ts test/store.service.spec.ts test/voice-over.service.spec.ts`
Expected: all passing. The database suites are skipped without `TEST_DATABASE_URL`.

- [ ] **Step 10: Commit**

```bash
git add src/models
git commit -m "refactor: one file per translation, the canon in its own module" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 2: Text direction, and a test over every translation file

**Files:**
- Create: `test/translations.spec.ts`
- Modify: `src/models/bible.model.ts`, `src/models/translations/en-asv.ts`, `src/models/translations/de-tkw.ts`, `src/routes/bible-docs.route.ts:12`, `test/bible-translations.spec.ts` (first test)

- [ ] **Step 1: Write the failing test `test/translations.spec.ts`**

```ts
import { expect } from "chai";
import { describe, it } from "mocha";
import { canonicalBooks, publicTranslation, translations } from "../src/models/bible.model";
import { BookRow, defineTranslation } from "../src/models/translations/define";

describe("Translation files", () => {
  for (const translation of translations) {
    describe(translation.id, () => {
      it("has the 66 canonical books in order, each with its own folder, a name and chapters", () => {
        expect(translation.books.map(book => book.id)).to.deep.equal(canonicalBooks.map(book => book.id));
        expect(new Set(translation.books.map(book => book.folder)).size).to.equal(canonicalBooks.length);
        for (const book of translation.books) {
          expect(book.name.trim(), book.id).to.not.equal("");
          expect(book.chapters, book.id).to.be.greaterThan(0);
        }
      });

      it("says which way its text runs and credits its source", () => {
        expect(["ltr", "rtl"]).to.include(translation.textDirection);
        expect(translation.attribution).to.contain("wldeh/bible-api");
        expect(publicTranslation(translation)).to.include({ textDirection: translation.textDirection });
      });
    });
  }

  it("refuses a book table that is not the 66 canonical books in order", () => {
    const meta = {
      id: "xx-test",
      name: "Test",
      abbreviation: "T",
      language: "Test",
      languageCode: "xx",
      textDirection: "ltr" as const,
      attribution: "Test. Source: wldeh/bible-api.",
    };
    const rows = canonicalBooks.map((book): BookRow => [book.id, book.id, book.name, book.chapters]);
    expect(() => defineTranslation(meta, rows.slice(1))).to.throw("expected 66 books, got 65");
    expect(() => defineTranslation(meta, [rows[1], rows[0], ...rows.slice(2)])).to.throw("book 1 is exodus, expected genesis");
    expect(defineTranslation(meta, rows).books[0]).to.deep.equal({ ...canonicalBooks[0], folder: "genesis" });
  });
});
```

- [ ] **Step 2: Run it to see it fail**

Run: `npx mocha --require ts-node/register test/translations.spec.ts`
Expected: FAIL to compile: `Property 'textDirection' does not exist on type 'Translation'` (or "Object literal may only specify known properties" for `textDirection`).

- [ ] **Step 3: Add the field**

In `src/models/bible.model.ts`, add above `export type Translation`:

```ts
/** Which way a translation's text runs. */
export type TextDirection = "ltr" | "rtl";
```

and in `Translation`, after `languageCode: string;`:

```ts
  /** "rtl" for Arabic and Kurdish. */
  textDirection: TextDirection;
```

In `src/models/translations/en-asv.ts` and `src/models/translations/de-tkw.ts`, add after the `languageCode` line of each:

```ts
    textDirection: "ltr",
```

In `src/routes/bible-docs.route.ts`, replace line 12 (`const version = object({ … });`) with:

```ts
const version = object({
  id: string, name: string, abbreviation: string, language: string, languageCode: string,
  textDirection: { type: "string", enum: ["ltr", "rtl"] }, attribution: string,
});
```

In `test/bible-translations.spec.ts`, in the first test, change
`expect(res.body[0]).to.include({ language: "English", languageCode: "en", abbreviation: "ASV" });` to:

```ts
    expect(res.body[0]).to.include({ language: "English", languageCode: "en", abbreviation: "ASV", textDirection: "ltr" });
```

- [ ] **Step 4: Run the tests**

Run: `npx mocha --require ts-node/register test/translations.spec.ts test/bible-translations.spec.ts test/bible.spec.ts`
Expected: all passing.

Run: `npx tsc --noEmit -p .`
Expected: no output.

- [ ] **Step 5: Commit**

```bash
git add src/models src/routes/bible-docs.route.ts test/translations.spec.ts test/bible-translations.spec.ts
git commit -m "feat: translations say which way their text runs" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 3: Folder matcher

wldeh names book folders in the text's own language and lists them alphabetically, with no book
codes (`sanmateo`, `التكوين`). The matcher compares each folder's *shape* (verses per chapter) with
the English text's books. Philemon and Jude are both one chapter of 25 verses, so they can only be
matched by hand.

**Files:**
- Create: `src/scripts/admission/match.ts`, `test/admission-match.spec.ts`

- [ ] **Step 1: Write the failing test `test/admission-match.spec.ts`**

```ts
import { expect } from "chai";
import { describe, it } from "mocha";
import { distance, matchFolders, Shape } from "../src/scripts/admission/match";

const canon = new Map<string, Shape>([
  ["obadiah", [21]],
  ["philemon", [25]],
  ["jude", [25]],
  ["2john", [13]],
  ["3john", [14]],
  ["ruth", [22, 23, 18, 22]],
]);

describe("matchFolders", () => {
  it("measures shapes by missing chapters first, then by verses", () => {
    expect(distance([22, 23, 18, 22], [22, 23, 18, 22])).to.equal(0);
    expect(distance([15], [14])).to.equal(1);
    expect(distance([20, 32, 21], [20, 27, 5, 21])).to.equal(100 + 0 + 5 + 16);
  });

  it("matches each folder to the book of the same shape, allowing small differences", () => {
    const result = matchFolders(new Map([["abdías", [21]], ["2juan", [13]], ["3juan", [15]], ["rut", [22, 23, 18, 22]]]), canon);
    expect([...result.matched]).to.deep.equal([["obadiah", "abdías"], ["2john", "2juan"], ["3john", "3juan"], ["ruth", "rut"]]);
    expect(result.ambiguous).to.deep.equal([]);
    expect(result.missing).to.deep.equal(["philemon", "jude"]);
  });

  it("leaves books of the same shape to be mapped by hand", () => {
    const folders = new Map<string, Shape>([["filemón", [25]], ["judas", [25]]]);
    expect(matchFolders(folders, canon).ambiguous).to.deep.equal([
      { folder: "filemón", candidates: ["philemon", "jude"] },
      { folder: "judas", candidates: ["philemon", "jude"] },
    ]);

    // The hand-made entry may be in another Unicode normalization than the provider's folder.
    const mapped = matchFolders(folders, canon, { "filemón": "philemon", judas: "jude" });
    expect(mapped.ambiguous).to.deep.equal([]);
    expect(mapped.matched.get("philemon")).to.equal("filemón");
    expect(mapped.matched.get("jude")).to.equal("judas");
  });

  it("flags two folders that pick the same book", () => {
    // German Joel has four chapters (Hebrew division), the shape of Ruth.
    const result = matchFolders(new Map([["ruth", [22, 23, 18, 22]], ["joel", [20, 27, 5, 21]]]), canon);
    expect(result.ambiguous).to.deep.equal([
      { folder: "ruth", candidates: ["ruth"] },
      { folder: "joel", candidates: ["ruth"] },
    ]);
    expect(result.matched.has("ruth")).to.equal(false);
  });

  it("refuses a hand-made entry for a folder or book that does not exist", () => {
    const folders = new Map<string, Shape>([["judas", [25]]]);
    expect(() => matchFolders(folders, canon, { judás: "jude" })).to.throw("Hand-mapped folder judás does not exist");
    expect(() => matchFolders(folders, canon, { judas: "judas" })).to.throw("Hand-mapped book judas is not a canonical book");
  });
});
```

- [ ] **Step 2: Run it to see it fail**

Run: `npx mocha --require ts-node/register test/admission-match.spec.ts`
Expected: FAIL: `Cannot find module '../src/scripts/admission/match'`.

- [ ] **Step 3: Write `src/scripts/admission/match.ts`**

```ts
/** Verses per chapter, chapter 1 first: the shape of a book. */
export type Shape = number[];

export type MatchResult = {
  /** Canonical book id → provider folder, for every book matched without doubt (hand-made ones too). */
  matched: Map<string, string>;
  /** Folders that fit two or more books equally well, or picked a book another folder also picked. */
  ambiguous: { folder: string; candidates: string[] }[];
  /** Canonical books no folder was matched to. */
  missing: string[];
};

/**
 * How unlike two shapes are: 100 for each chapter one has and the other lacks, plus the difference
 * in verses, chapter by chapter. 0 means the same shape.
 */
export function distance(a: Shape, b: Shape): number {
  let d = Math.abs(a.length - b.length) * 100;
  for (let i = 0; i < Math.min(a.length, b.length); i++) d += Math.abs(a[i] - b[i]);
  return d;
}

/**
 * Matches each provider folder to the canonical book whose shape (taken from the English text) is
 * closest. [manual] (folder → book id) is applied first; its folder names may differ in Unicode
 * normalization from the provider's. A folder is ambiguous when two books fit it equally well, or
 * when another folder picked the same book: those need a hand-made entry.
 */
export function matchFolders(
  folders: Map<string, Shape>,
  canon: Map<string, Shape>,
  manual: Record<string, string> = {},
): MatchResult {
  const matched = new Map<string, string>();
  const byNfc = new Map([...folders.keys()].map(folder => [folder.normalize("NFC"), folder]));
  const handMapped = new Set<string>();
  for (const [given, bookId] of Object.entries(manual)) {
    const folder = byNfc.get(given.normalize("NFC"));
    if (folder === undefined) throw new Error(`Hand-mapped folder ${given} does not exist`);
    if (!canon.has(bookId)) throw new Error(`Hand-mapped book ${bookId} is not a canonical book`);
    matched.set(bookId, folder);
    handMapped.add(folder);
  }

  const ambiguous: MatchResult["ambiguous"] = [];
  const picks = new Map<string, string[]>();
  for (const [folder, shape] of folders) {
    if (handMapped.has(folder)) continue;
    let best = Infinity;
    let candidates: string[] = [];
    for (const [bookId, bookShape] of canon) {
      if (matched.has(bookId)) continue;
      const d = distance(shape, bookShape);
      if (d < best) {
        best = d;
        candidates = [bookId];
      } else if (d === best) {
        candidates.push(bookId);
      }
    }
    if (candidates.length === 1) picks.set(candidates[0], [...(picks.get(candidates[0]) ?? []), folder]);
    else ambiguous.push({ folder, candidates });
  }
  for (const [bookId, picked] of picks) {
    if (picked.length === 1) matched.set(bookId, picked[0]);
    else for (const folder of picked) ambiguous.push({ folder, candidates: [bookId] });
  }

  const missing = [...canon.keys()].filter(bookId => !matched.has(bookId));
  return { matched, ambiguous, missing };
}
```

- [ ] **Step 4: Run it to see it pass**

Run: `npx mocha --require ts-node/register test/admission-match.spec.ts`
Expected: 5 passing.

- [ ] **Step 5: Commit**

```bash
git add src/scripts/admission/match.ts test/admission-match.spec.ts
git commit -m "feat: match a wldeh text's book folders to our books by shape" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 4: Chapter check

These checks block admission: rows of another book or chapter, verse numbers that aren't whole
numbers (merged ranges like `"2-15"`), repeats, empty verses, and translator notes glued into a verse. In a glued note,
the chapter and verse are stuck to a word and the note text follows, as in `…Kefa,”1:12 Yaani Petro. na…`.
Missing verse numbers are only reported, because modern texts leave some out (e.g. Matthew 17:21).

**Files:**
- Create: `src/scripts/admission/check.ts`, `test/admission-check.spec.ts`

- [ ] **Step 1: Write the failing test `test/admission-check.spec.ts`**

```ts
import { expect } from "chai";
import { describe, it } from "mocha";
import { checkChapter } from "../src/scripts/admission/check";

const row = (verse: unknown, text: string, extra: object = {}) => ({ book: "1 Juan", chapter: "1", verse, text, ...extra });

describe("checkChapter", () => {
  it("passes a clean chapter and reports verses the text leaves out", () => {
    const result = checkChapter("1juan", 1, [row("1", "Lo que era desde el principio"), row("2", "la vida fue manifestada"), row("4", "Estas cosas")]);
    expect(result).to.deep.equal({ problems: [], gaps: [3], verses: 3 });
  });

  it("finds merged verses, repeats, empty verses and rows of another book", () => {
    const result = checkChapter("1juan", 1, [
      row("1", "Lo que era"),
      row("2-3", "merged"),
      row("1", "again"),
      row("4", "  "),
      row("5", "text", { book: "2 Juan" }),
    ]);
    expect(result.problems).to.deep.equal([
      "1juan 1:2-3: verse number is not a whole number",
      "1juan 1:1: repeated",
      "1juan 1:4: empty",
      "1juan 1:5: belongs to book 2 Juan",
    ]);
  });

  it("finds a row of another chapter and an empty chapter", () => {
    expect(checkChapter("1juan", 2, [row("1", "Hijitos míos")]).problems).to.deep.equal(["1juan 2:1: belongs to chapter 1"]);
    expect(checkChapter("1juan", 1, []).problems).to.deep.equal(["1juan 1: no verses"]);
  });

  it("finds a translator note glued into a verse, but not a reference after a space", () => {
    const glued = checkChapter("1wakorintho", 1, [
      { book: "1 Wakorintho", chapter: "1", verse: "12", text: "mwingine, “Mimi ni wa Kefa,”1:12 Yaani Petro. na mwingine" },
    ]);
    expect(glued.problems).to.have.length(1);
    expect(glued.problems[0]).to.match(/^1wakorintho 1:12: translator note glued into the verse: /);

    expect(checkChapter("1juan", 1, [row("1", "como está escrito en Juan 1:1 y más")]).problems).to.deep.equal([]);
  });
});
```

- [ ] **Step 2: Run it to see it fail**

Run: `npx mocha --require ts-node/register test/admission-check.spec.ts`
Expected: FAIL: `Cannot find module '../src/scripts/admission/check'`.

- [ ] **Step 3: Write `src/scripts/admission/check.ts`**

```ts
/** A row of a provider chapter file (`data` of `…/chapters/<n>.json`), not yet trusted. */
export type ProviderRow = { book?: unknown; chapter?: unknown; verse?: unknown; text?: unknown };

export type ChapterCheck = {
  /** Problems that keep the translation out. */
  problems: string[];
  /** Verse numbers missing from 1 to the last verse: reported, not blocking. */
  gaps: number[];
  /** Verses in the chapter, each counted once. */
  verses: number;
};

/** "1 Juan" and "1juan" name the same book, as `fetchChapter` compares them. */
const key = (s: string) => s.normalize("NFC").toLowerCase().replace(/\s/g, "");

/**
 * Checks one chapter file of [folder]: every row belongs to the book and chapter, verse numbers are
 * whole numbers (no merged ranges like "2-15") with no repeats, no verse is empty, and no translator
 * note is glued into a verse ("…Kefa,”1:12 Yaani Petro. na…": chapter and verse stuck to a word).
 */
export function checkChapter(folder: string, chapter: number, rows: ProviderRow[]): ChapterCheck {
  const problems: string[] = [];
  if (rows.length === 0) problems.push(`${folder} ${chapter}: no verses`);
  const seen = new Set<number>();
  for (const row of rows) {
    const id = String(row.verse ?? "");
    const at = `${folder} ${chapter}:${id}`;
    if (typeof row.book !== "string" || key(row.book) !== key(folder)) problems.push(`${at}: belongs to book ${String(row.book)}`);
    if (String(row.chapter) !== String(chapter)) problems.push(`${at}: belongs to chapter ${String(row.chapter)}`);
    if (!/^[1-9]\d*$/.test(id)) {
      problems.push(`${at}: verse number is not a whole number`);
      continue;
    }
    const verse = Number(id);
    if (seen.has(verse)) problems.push(`${at}: repeated`);
    seen.add(verse);
    const text = typeof row.text === "string" ? row.text.trim() : "";
    if (text === "") problems.push(`${at}: empty`);
    else if (new RegExp(String.raw`\S${chapter}[:.]${verse}(\s|$)`, "u").test(text)) {
      problems.push(`${at}: translator note glued into the verse: ${text.slice(0, 80)}`);
    }
  }
  const last = Math.max(0, ...seen);
  const gaps: number[] = [];
  for (let verse = 1; verse <= last; verse++) if (!seen.has(verse)) gaps.push(verse);
  return { problems, gaps, verses: seen.size };
}
```

- [ ] **Step 4: Run it to see it pass**

Run: `npx mocha --require ts-node/register test/admission-check.spec.ts`
Expected: 4 passing.

- [ ] **Step 5: Commit**

```bash
git add src/scripts/admission/check.ts test/admission-check.spec.ts
git commit -m "feat: check a wldeh chapter for merged verses, repeats and glued notes" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 5: Translation file writer

**Files:**
- Create: `src/scripts/admission/render.ts`, `test/admission-render.spec.ts`

- [ ] **Step 1: Write the failing test `test/admission-render.spec.ts`**

The second test compiles the written source and runs it, to prove it builds the same translation.

```ts
import { expect } from "chai";
import { describe, it } from "mocha";
import ts from "typescript";
import { canonicalBooks } from "../src/models/bible.model";
import * as define from "../src/models/translations/define";
import { BookRow, defineTranslation, TranslationMeta } from "../src/models/translations/define";
import { renderTranslation } from "../src/scripts/admission/render";

const meta: TranslationMeta = {
  id: "arb-kehm",
  name: "Ketab El Hayat (New Arabic Version)",
  abbreviation: "KEHM",
  language: "العربية",
  languageCode: "ar",
  textDirection: "rtl",
  attribution: "© 1988, 1997, 2012 Biblica, Inc. CC BY-SA 4.0. Source: eBible.org via wldeh/bible-api.",
};

describe("renderTranslation", () => {
  it("writes a file that says how it was made and keeps every script as it is", () => {
    const lines = renderTranslation(meta, [["genesis", "التكوين", "التكوين", 50]]).split("\n");
    expect(lines[0]).to.equal("// Generated by `npm run translation:admit -- arb-kehm` from wldeh/bible-api at the pinned revision.");
    expect(lines).to.include('    language: "العربية",');
    expect(lines).to.include('    textDirection: "rtl",');
    expect(lines).to.include('    ["genesis", "التكوين", "التكوين", 50],');
  });

  it("writes source that builds the translation it was given", () => {
    const rows = canonicalBooks.map((book): BookRow => [book.id, `${book.id}-folder`, `${book.name} (test)`, book.chapters]);
    const js = ts.transpileModule(renderTranslation(meta, rows), { compilerOptions: { module: ts.ModuleKind.CommonJS } }).outputText;
    const module = { exports: {} as { default?: unknown } };
    const load = (name: string) => {
      if (name === "./define") return define;
      throw new Error(`unexpected import ${name}`);
    };
    new Function("require", "module", "exports", js)(load, module, module.exports);
    expect(module.exports.default).to.deep.equal(defineTranslation(meta, rows));
  });
});
```

- [ ] **Step 2: Run it to see it fail**

Run: `npx mocha --require ts-node/register test/admission-render.spec.ts`
Expected: FAIL: `Cannot find module '../src/scripts/admission/render'`.

- [ ] **Step 3: Write `src/scripts/admission/render.ts`**

```ts
import type { BookRow, TranslationMeta } from "../../models/translations/define";

/** The TypeScript source of `src/models/translations/<id>.ts`, as `npm run translation:admit` writes it. */
export function renderTranslation(meta: TranslationMeta, rows: BookRow[]): string {
  const q = (value: string) => JSON.stringify(value);
  return [
    `// Generated by \`npm run translation:admit -- ${meta.id}\` from wldeh/bible-api at the pinned revision.`,
    "// To change it, edit src/scripts/admission/sources.ts and run the command again.",
    'import { defineTranslation } from "./define";',
    "",
    "export default defineTranslation(",
    "  {",
    `    id: ${q(meta.id)},`,
    `    name: ${q(meta.name)},`,
    `    abbreviation: ${q(meta.abbreviation)},`,
    `    language: ${q(meta.language)},`,
    `    languageCode: ${q(meta.languageCode)},`,
    `    textDirection: ${q(meta.textDirection)},`,
    `    attribution: ${q(meta.attribution)},`,
    "  },",
    "  // Canonical id, provider folder, name shown, chapters.",
    "  [",
    ...rows.map(([id, folder, name, chapters]) => `    [${q(id)}, ${q(folder)}, ${q(name)}, ${chapters}],`),
    "  ],",
    ");",
    "",
  ].join("\n");
}
```

- [ ] **Step 4: Run it to see it pass**

Run: `npx mocha --require ts-node/register test/admission-render.spec.ts`
Expected: 2 passing.

- [ ] **Step 5: Commit**

```bash
git add src/scripts/admission/render.ts test/admission-render.spec.ts
git commit -m "feat: write a translation file from an admitted wldeh text" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 6: The admission script and its sources

The credit lines come from each text's eBible.org copyright page; the spec lists the eBible ids. Every text here has Philemon and Jude in the same shape, so
each entry maps those two folders by hand. The folder names below were copied from wldeh's listing.

**Files:**
- Create: `src/scripts/admission/sources.ts`, `src/scripts/admit-translation.ts`
- Modify: `src/services/bible.service.ts` (the `providerGet` declaration), `package.json` (`scripts`)

- [ ] **Step 1: Export the provider fetch**

In `src/services/bible.service.ts`, replace

```ts
const providerGet = createProviderGet(
```

with

```ts
/** The pinned revision's two mirrors, as the API and the admission script read them. */
export const providerGet = createProviderGet(
```

- [ ] **Step 2: Write `src/scripts/admission/sources.ts`**

```ts
import type { TranslationMeta } from "../../models/translations/define";

/**
 * What `npm run translation:admit` needs to know about a wldeh text that the text does not say: how
 * the app names it, its licence credit (from the text's eBible.org copyright page) and which way it
 * runs. [map] settles folders the script cannot tell apart (folder → book id); every text here has
 * Philemon and Jude, one chapter of about 25 verses each. [names] corrects a book name the provider
 * spells wrongly (book id → name); none needs it yet.
 */
export type Source = Omit<TranslationMeta, "id"> & { map?: Record<string, string>; names?: Record<string, string> };

const biblica = (years: string) =>
  `© ${years} Biblica, Inc. CC BY-SA 4.0 (creativecommons.org/licenses/by-sa/4.0). Source: eBible.org via wldeh/bible-api.`;
const publicDomain = "Public domain. Source: eBible.org via wldeh/bible-api.";

export const sources: Record<string, Source> = {
  "arb-kehm": {
    name: "Ketab El Hayat (New Arabic Version)",
    abbreviation: "KEHM",
    language: "العربية",
    languageCode: "ar",
    textDirection: "rtl",
    attribution: biblica("1988, 1997, 2012"),
    map: { "فليمون": "philemon", "يهوذا": "jude" },
  },
  "ckb-okss": {
    name: "Kurdi Sorani Standard (Biblica® Open)",
    abbreviation: "OKSS",
    language: "کوردی",
    languageCode: "ckb",
    textDirection: "rtl",
    attribution: biblica("1998, 2011, 2016, 2020"),
    map: { "فلیمۆن": "philemon", "یەهوزا": "jude" },
  },
  "ny-tccl": {
    name: "Mawu a Mulungu mu Chichewa Chalero (Biblica® Open)",
    abbreviation: "TCCL",
    language: "Chichewa",
    languageCode: "ny",
    textDirection: "ltr",
    attribution: biblica("2002, 2016"),
    map: { filemoni: "philemon", yuda: "jude" },
  },
  "cs-bkr": {
    name: "Bible kralická (1613)",
    abbreviation: "BKR",
    language: "Čeština",
    languageCode: "cs",
    textDirection: "ltr",
    attribution: publicDomain,
    map: { filemonovi: "philemon", "judův": "jude" },
  },
  "ee-oal": {
    name: "Agbenya La (Biblica® Open)",
    abbreviation: "OAL",
    language: "Eʋegbe",
    languageCode: "ee",
    textDirection: "ltr",
    attribution: biblica("1988, 2006, 2020"),
    map: { filemon: "philemon", yuda: "jude" },
  },
  "sr-Latn-srp1865": {
    name: "Biblija, prevod Daničić–Karadžić (1865)",
    abbreviation: "DK",
    language: "Srpski",
    languageCode: "sr",
    textDirection: "ltr",
    attribution: publicDomain,
    map: { filemonu: "philemon", judina: "jude" },
  },
  "es-bes": {
    name: "La Biblia en Español Sencillo",
    abbreviation: "BES",
    language: "Español",
    languageCode: "es",
    textDirection: "ltr",
    attribution: publicDomain,
    map: { "filemón": "philemon", judas: "jude" },
  },
};
```

- [ ] **Step 3: Write `src/scripts/admit-translation.ts`**

```ts
/**
 * Admits wldeh/bible-api texts as translations the app offers:
 *
 *   npm run translation:admit -- es-bes arb-kehm
 *
 * Each id needs an entry in src/scripts/admission/sources.ts. For each, the script reads every
 * chapter at the pinned revision, matches the localized book folders to our canonical books by
 * their shape (verses per chapter, against the ASV), checks the whole text, and writes
 * src/models/translations/<id>.ts. A text with problems is reported and nothing is written for it.
 * Add each written file to src/models/translations/index.ts by hand.
 *
 * Set GITHUB_TOKEN to lift GitHub's limit of 60 unauthenticated folder listings an hour.
 */
import axios from "axios";
import fs from "fs";
import path from "path";
import { canonicalBooks, revision } from "../models/bible.model";
import type { BookRow } from "../models/translations/define";
import { providerGet } from "../services/bible.service";
import { checkChapter, ProviderRow } from "./admission/check";
import { matchFolders, Shape } from "./admission/match";
import { renderTranslation } from "./admission/render";
import { sources } from "./admission/sources";

const parallel = 8;

/** Runs [work] over [items], [size] at a time, keeping their order. */
async function pool<T, R>(items: T[], size: number, work: (item: T) => Promise<R>): Promise<R[]> {
  const results: R[] = new Array(items.length);
  let next = 0;
  await Promise.all(
    Array.from({ length: size }, async () => {
      while (next < items.length) {
        const index = next++;
        results[index] = await work(items[index]);
      }
    }),
  );
  return results;
}

/** A chapter's rows, or null when the book has no such chapter. Retries the provider's hiccups. */
async function readChapter(id: string, folder: string, chapter: number): Promise<ProviderRow[] | null> {
  const file = `${encodeURIComponent(id)}/books/${encodeURIComponent(folder)}/chapters/${chapter}.json`;
  for (let attempt = 1; ; attempt++) {
    try {
      const body = (await providerGet(file)).data as { data?: unknown };
      if (!Array.isArray(body?.data)) throw new Error(`${file} has no data array`);
      return body.data as ProviderRow[];
    } catch (error) {
      if (axios.isAxiosError(error) && error.response?.status === 404) return null;
      if (attempt === 4) throw error;
      await new Promise(resolve => setTimeout(resolve, attempt * 2000));
    }
  }
}

/** Every chapter of a book folder, chapter 1 first, read until the first missing chapter. */
async function readBook(id: string, folder: string): Promise<ProviderRow[][]> {
  const chapters: ProviderRow[][] = [];
  for (let n = 1; ; n++) {
    const rows = await readChapter(id, folder, n);
    if (rows === null) return chapters;
    chapters.push(rows);
  }
}

async function listFolders(id: string): Promise<string[]> {
  const url = `https://api.github.com/repos/wldeh/bible-api/contents/bibles/${encodeURIComponent(id)}/books?ref=${revision}`;
  const token = process.env.GITHUB_TOKEN;
  const { data } = await axios.get<{ name: string; type: string }[]>(url, {
    timeout: 15000,
    headers: token ? { Authorization: `Bearer ${token}` } : {},
  });
  return data.filter(item => item.type === "dir").map(item => item.name);
}

async function admit(id: string, english: Map<string, Shape>): Promise<boolean> {
  const { map, names, ...meta } = sources[id];
  const folders = await listFolders(id);
  console.log(`\n${id}: ${folders.length} book folders. Reading every chapter…`);
  const problems: string[] = [];
  const review: string[] = [];
  if (folders.length !== canonicalBooks.length) {
    problems.push(`${folders.length} book folders, expected ${canonicalBooks.length}`);
  }

  const books = new Map<string, ProviderRow[][]>();
  const shapes = new Map<string, Shape>();
  await pool(folders, parallel, async folder => {
    const chapters = await readBook(id, folder);
    if (chapters.length === 0) problems.push(`${folder}: no chapters`);
    const shape = chapters.map((rows, index) => {
      const check = checkChapter(folder, index + 1, rows);
      problems.push(...check.problems);
      if (check.gaps.length > 0) review.push(`${folder} ${index + 1}: no verse ${check.gaps.join(", ")}`);
      return check.verses;
    });
    books.set(folder, chapters);
    shapes.set(folder, shape);
  });

  const match = matchFolders(shapes, english, map);
  for (const { folder, candidates } of match.ambiguous) {
    problems.push(`${folder}: fits ${candidates.join(" or ")} as well as another folder does; map it in sources.ts`);
  }
  for (const bookId of match.missing) problems.push(`${bookId}: no folder matched`);

  if (problems.length > 0) {
    console.log(`${id}: NOT ADMITTED. ${problems.length} problem(s):`);
    for (const problem of problems.slice(0, 50)) console.log(`  ${problem}`);
    if (problems.length > 50) console.log(`  …and ${problems.length - 50} more`);
    return false;
  }

  const rows = canonicalBooks.map((book): BookRow => {
    const folder = match.matched.get(book.id)!;
    const chapters = books.get(folder)!;
    const verses = shapes.get(folder)!.reduce((sum, n) => sum + n, 0);
    if (chapters.length !== book.chapters) {
      review.push(`${book.id} (${folder}): ${chapters.length} chapters; the English text has ${book.chapters}`);
    }
    if (verses !== book.verses) review.push(`${book.id} (${folder}): ${verses} verses; the canon counts ${book.verses}`);
    return [book.id, folder, names?.[book.id] ?? String(chapters[0][0].book).trim(), chapters.length];
  });

  const file = path.join(__dirname, "../models/translations", `${id}.ts`);
  fs.writeFileSync(file, renderTranslation({ id, ...meta }, rows));
  console.log(`${id}: admitted. Wrote ${path.relative(process.cwd(), file)}; add it to src/models/translations/index.ts.`);
  console.log(`${id}: ${review.length} item(s) to review (not blocking):`);
  for (const item of review) console.log(`  ${item}`);
  return true;
}

async function main() {
  const ids = process.argv.slice(2);
  const unknown = ids.filter(id => !(id in sources));
  if (ids.length === 0 || unknown.length > 0) {
    if (unknown.length > 0) console.error(`No entry in src/scripts/admission/sources.ts for: ${unknown.join(", ")}`);
    console.error("Usage: npm run translation:admit -- <wldeh-id> [more ids]");
    process.exitCode = 1;
    return;
  }
  console.log("Reading the English text (ASV) for the shape of each book…");
  const english = new Map(
    await pool(canonicalBooks, parallel, async book => {
      const chapters = await readBook("en-asv", book.id);
      return [book.id, chapters.map(rows => rows.length)] as [string, Shape];
    }),
  );
  for (const id of ids) {
    if (!(await admit(id, english))) process.exitCode = 1;
  }
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
```

- [ ] **Step 4: Add the npm script**

In `package.json` `scripts`, after `"role:grant": …`, add (mind the comma on the line before):

```json
    "translation:admit": "ts-node --files src/scripts/admit-translation.ts"
```

- [ ] **Step 5: Type-check and try it without a source**

Run: `npx tsc --noEmit -p .`
Expected: no output.

Run: `npm run translation:admit -- xx-none`
Expected: `No entry in src/scripts/admission/sources.ts for: xx-none`, then the usage line, and npm reports exit code 1. Nothing is fetched.

- [ ] **Step 6: Commit**

```bash
git add src/scripts src/services/bible.service.ts package.json
git commit -m "feat: npm run translation:admit maps and checks a wldeh text" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 7: Admit the seven texts

**Files:**
- Generated: `src/models/translations/{arb-kehm,ckb-okss,ny-tccl,cs-bkr,ee-oal,sr-Latn-srp1865,es-bes}.ts`
- Modify: `src/models/translations/index.ts`, `test/bible-translations.spec.ts`

- [ ] **Step 1: Change the tests first**

In `test/bible-translations.spec.ts`, replace the first test (`it("lists the clean public-domain translations …"`) with:

```ts
  it("lists English (the default) first, then the other translations by English language name", async () => {
    const res = await request(appWith()).get("/api/v1/bible/versions").expect(200);
    // Only wldeh texts with all 66 books, clean verses and a licence that allows selling offline copies.
    expect(res.body.map((v: { id: string }) => v.id)).to.deep.equal([
      "en-asv", "arb-kehm", "ckb-okss", "ny-tccl", "cs-bkr", "ee-oal", "de-tkw", "sr-Latn-srp1865", "es-bes",
    ]);
    expect(res.body[0]).to.include({ language: "English", languageCode: "en", abbreviation: "ASV", textDirection: "ltr" });
    expect(res.body[1]).to.include({ language: "العربية", languageCode: "ar", abbreviation: "KEHM", textDirection: "rtl" });
    expect(res.body[6]).to.include({ language: "Deutsch", languageCode: "de" });
    expect(res.body[0]).to.not.have.property("books");
  });
```

and add these two tests after `it("fetches German chapters from the provider's localized, URL-encoded folder", …)`:

```ts
  it("names Arabic books in Arabic, from the provider's own book names", async () => {
    const res = await request(appWith()).get("/api/v1/bible/arb-kehm/books").expect(200);
    expect(res.body).to.have.length(66);
    expect(res.body[0]).to.include({ id: "genesis", name: "التكوين", order: 1, chapters: 50 });
  });

  it("fetches Arabic chapters from the provider's URL-encoded Arabic folder", async () => {
    let requested = "";
    const text = "فِي الْبَدْءِ خَلَقَ اللهُ السَّمَاوَاتِ وَالأَرْضَ،";
    const verses = await fetchChapter({ version: "arb-kehm", book: "genesis", chapter: 1 }, async path => {
      requested = path;
      return { data: { data: [{ book: "التكوين", chapter: "1", verse: "1", text }] } };
    });
    expect(requested).to.equal(`arb-kehm/books/${encodeURIComponent("التكوين")}/chapters/1.json`);
    expect(verses).to.deep.equal([{ verse: 1, text }]);
  });
```

- [ ] **Step 2: Run them to see them fail**

Run: `npx mocha --require ts-node/register test/bible-translations.spec.ts`
Expected: FAIL. The list has 2 ids instead of 9, and `/arb-kehm/books` answers 404.

- [ ] **Step 3: Run the admission (a few minutes; it reads about 10,000 chapter files)**

Run (it saves the report outside the repository):

```bash
npm run translation:admit -- arb-kehm ckb-okss ny-tccl cs-bkr ee-oal sr-Latn-srp1865 es-bes 2>&1 | tee "$TEMP/admission-report.txt"
```

Expected: `<id>: admitted. Wrote src/models/translations/<id>.ts` for each of the seven, each followed by its review items.

If a text prints `NOT ADMITTED`:
- **Only `fits … as well as another folder does` lines:** add those folders to that text's `map` in `sources.ts`, copying the folder names from the report. Then rerun that id alone.
- **Glued notes, merged or repeated verses, empty verses or missing books:** the text is out. Don't patch it.
  - Leave its source entry (it records why it was tried) but don't add it to `index.ts`.
  - Remove its id from the test list in Step 1.
  - Remove its row from the spec's table, and add it under "Why these seven" with the reason from the report.
  - Tell the user which text was dropped and why.

- [ ] **Step 4: Review what was written**

Open each generated file. Check:
- Names are in the text's language, spelled as in its Bibles. The script takes them from the provider's `book` field. Fix a wrong one with `names` in `sources.ts`, then rerun.
- In the report, every chapter count that differs from English is plausible: Hebrew numbering in Joel and Malachi, as German has. "Verses the canon counts" and "no verse" items are expected for modern texts (Matthew 17:21, Acts 8:37 and similar).
- The direction is `rtl` only for `arb-kehm` and `ckb-okss`.

- [ ] **Step 5: Add them to `src/models/translations/index.ts`**

Replace the file with:

```ts
import arbKehm from "./arb-kehm";
import ckbOkss from "./ckb-okss";
import csBkr from "./cs-bkr";
import deTkw from "./de-tkw";
import eeOal from "./ee-oal";
import enAsv from "./en-asv";
import esBes from "./es-bes";
import nyTccl from "./ny-tccl";
import srLatnSrp1865 from "./sr-Latn-srp1865";

/**
 * The translations the app offers, in `/versions` order: English first (the default), then by
 * English language name (Arabic, Central Kurdish, Chichewa, Czech, Ewe, German, Serbian, Spanish).
 * All but English and German were admitted by `npm run translation:admit`; those two were checked
 * by hand before it existed.
 */
export const translations = [enAsv, arbKehm, ckbOkss, nyTccl, csBkr, eeOal, deTkw, srLatnSrp1865, esBes];
```

- [ ] **Step 6: Run the tests and type-check**

Run: `npx mocha --require ts-node/register test/translations.spec.ts test/bible-translations.spec.ts test/bible.spec.ts`
Expected: all passing. `Translation files` now runs its two tests for each of the nine.

Run: `npx tsc --noEmit -p .`
Expected: no output.

- [ ] **Step 7: Commit, with the report's summary in the message body**

```bash
git add src/models/translations src/scripts/admission/sources.ts test/bible-translations.spec.ts
git commit -m "feat: Arabic, Central Kurdish, Chichewa, Czech, Ewe, Serbian and Spanish" \
  -m "Admitted with npm run translation:admit: every chapter read at the pinned revision, with no glued notes, merged or repeated verses. <one line per text: chapters or verse totals that differ from English, as the report lists them>" \
  -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

Replace the angle-bracket text with the real summary from `$TEMP/admission-report.txt` before
running the command.

### Task 8: API README

**Files:**
- Modify: `README.md` (the paragraph under `### Bible module` that starts "Scripture comes from")

- [ ] **Step 1: Replace the paragraph**

Replace from "Scripture comes from [wldeh/bible-api]" through "…spliced into the verses." with:

```markdown
Scripture comes from [wldeh/bible-api](https://github.com/wldeh/bible-api) at a pinned revision
(jsDelivr, falling back to raw GitHub for files jsDelivr will not serve) and is cached per chapter
in `bible_chapters`. Nine translations are offered, English (ASV, `en-asv`) first as the default,
then Arabic (`arb-kehm`), Central Kurdish (`ckb-okss`), Chichewa (`ny-tccl`), Czech (`cs-bkr`), Ewe
(`ee-oal`), German (`de-tkw`), Serbian (`sr-Latn-srp1865`) and Spanish (`es-bes`). Each is public
domain or CC BY-SA 4.0, credited in its `attribution`; Arabic and Kurdish have
`textDirection: "rtl"`. Book ids (`genesis`, `1kings`, …) are the same in every translation; each
file in `src/models/translations/` maps them to the translation's own folder, name and chapter count.

Most wldeh texts cannot be offered: many have translator notes or cross-references glued into the
verses, merge verses into ranges, lack books, or carry a non-commercial licence. To add one, give it
an entry (name, credit, direction) in `src/scripts/admission/sources.ts` and run
`npm run translation:admit -- <wldeh-id>`. The script maps its folders to our books, checks every
chapter, and writes its translation file; then add that file to `src/models/translations/index.ts`.
```

- [ ] **Step 2: Commit**

```bash
git add README.md
git commit -m "docs: the nine translations and how a text gets in" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

## Part 2: The running API

### Task 9: Restart the dev API and check the new texts (read-only)

**Files:** none.

- [ ] **Step 1: See what holds port 3001**

```bash
netstat -ano | grep ":3001 .*LISTENING"
powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter 'ProcessId=<PID>' | Select-Object -ExpandProperty CommandLine"
```

If it is the API (`ts-node … src/server.ts` or `nodemon`) and you did not start it in this
session, ask the user before stopping it. If they agree, or you started it, run
`taskkill //PID <PID> //F`. Then confirm the port is free:
`netstat -ano | grep ":3001 .*LISTENING" || echo free` must print `free`.

- [ ] **Step 2: Start the API on the new code**

From `bible-and-pray-api`, in the background: `npx ts-node --files ./src/server.ts`
Wait for: `Server is running on http://localhost:3001`. It uses `.env`, so it reads and writes the
dev database. The checks below only read scripture, which fills the chapter cache.

- [ ] **Step 3: Check the list and one early and one late chapter per new text**

```bash
curl -s http://localhost:3001/api/v1/bible/versions | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{for(const v of JSON.parse(s))console.log(v.id,v.language,v.abbreviation,v.textDirection)})'
for v in arb-kehm ckb-okss ny-tccl cs-bkr ee-oal sr-Latn-srp1865 es-bes; do
  for p in books/genesis/chapters/1 books/revelation/chapters/22; do
    curl -s -o /dev/null -w "$v $p %{http_code}\n" "http://localhost:3001/api/v1/bible/$v/$p"
  done
done
curl -s http://localhost:3001/api/v1/bible/arb-kehm/books/genesis/chapters/1 | head -c 300; echo
```

Expected:
- The nine ids in the agreed order, with `rtl` only on `arb-kehm` and `ckb-okss`.
- Every chapter request returns `200`.
- The Arabic chapter's verses are in Arabic.

Leave the server running: Tasks 15 and 17 use it.

---

## Part 3: App (`bible-and-pray-mobile`)

### Task 10: `Edition.textDirection`

**Files:**
- Create: `test/features/bible/edition_test.dart`
- Modify: `lib/features/bible/models/edition.dart`

- [ ] **Step 1: Write the failing test `test/features/bible/edition_test.dart`**

```dart
import 'dart:ui' show TextDirection;

import 'package:biblenprayer/features/bible/models/edition.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _row([Map<String, dynamic> extra = const {}]) => {
  'id': 'arb-kehm',
  'name': 'Ketab El Hayat (New Arabic Version)',
  'abbreviation': 'KEHM',
  'language': 'العربية',
  'languageCode': 'ar',
  'attribution': '© 1988, 1997, 2012 Biblica, Inc.',
  ...extra,
};

void main() {
  test('an edition reads which way its text runs from the API', () {
    expect(Edition.fromJson(_row({'textDirection': 'rtl'})).textDirection, TextDirection.rtl);
    expect(Edition.fromJson(_row({'textDirection': 'ltr'})).textDirection, TextDirection.ltr);
  });

  test('an API that does not say means left to right', () {
    expect(Edition.fromJson(_row()).textDirection, TextDirection.ltr);
  });

  test('counting a new voice keeps the direction', () {
    expect(Edition.fromJson(_row({'textDirection': 'rtl'})).withVoiced(5).textDirection, TextDirection.rtl);
  });
}
```

- [ ] **Step 2: Run it to see it fail**

Run: `flutter test test/features/bible/edition_test.dart`
Expected: FAIL to compile: `The getter 'textDirection' isn't defined for the type 'Edition'`.

- [ ] **Step 3: Add the field to `lib/features/bible/models/edition.dart`**

Add at the top of the file:

```dart
import 'dart:ui' show TextDirection;

```

In the constructor, after `this.finished = 0,` add `this.textDirection = TextDirection.ltr,`.

In `Edition.fromJson`, after `attribution: …,` add:

```dart
    textDirection: json['textDirection'] == 'rtl' ? TextDirection.rtl : TextDirection.ltr,
```

After `final String attribution;` add:

```dart

  /// Which way the scripture runs: right to left for Arabic and Kurdish.
  final TextDirection textDirection;
```

In `withVoiced`, after `finished: finished,` add `textDirection: textDirection,`.

- [ ] **Step 4: Run it to see it pass**

Run: `flutter test test/features/bible/edition_test.dart`
Expected: 3 passing.

- [ ] **Step 5: Commit**

```bash
git add lib/features/bible/models/edition.dart test/features/bible/edition_test.dart
git commit -m "feat: editions know which way their text runs" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 11: `OfflineBook.textDirection`

**Files:**
- Modify: `lib/features/library/models/offline_book.dart`, `test/features/library/offline_library_test.dart`

- [ ] **Step 1: Write the failing tests**

In `test/features/library/offline_library_test.dart`, add `import 'dart:ui' show TextDirection;` at
the top, and inside `main()` after the first test add:

```dart
  test('a downloaded book keeps the way its text runs, also once saved on the device', () {
    final bundle = ruthBundle();
    (bundle['translation'] as Map<String, dynamic>)['textDirection'] = 'rtl';

    final book = OfflineBook.fromBundle(bundle);

    expect(book.textDirection, TextDirection.rtl);
    expect(OfflineBook.fromJson(book.toJson()).textDirection, TextDirection.rtl);
  });

  test('a book downloaded before the API said reads left to right', () {
    expect(OfflineBook.fromBundle(ruthBundle()).textDirection, TextDirection.ltr);
  });
```

- [ ] **Step 2: Run them to see them fail**

Run: `flutter test test/features/library/offline_library_test.dart`
Expected: FAIL to compile: `The getter 'textDirection' isn't defined for the type 'OfflineBook'`.

- [ ] **Step 3: Add the field to `lib/features/library/models/offline_book.dart`**

Add `import 'dart:ui' show TextDirection;` above the existing import.

In the constructor, after `required this.downloadedAt,` add `this.textDirection = TextDirection.ltr,`.

In `OfflineBook.fromBundle`, after `downloadedAt: at ?? DateTime.now(),` add:

```dart
      textDirection: translation['textDirection'] == 'rtl' ? TextDirection.rtl : TextDirection.ltr,
```

After `final DateTime downloadedAt;` add:

```dart

  /// Which way the text runs (from the translation); left to right for books saved before the API said.
  final TextDirection textDirection;
```

In `toJson`, change the translation entry to:

```dart
    'translation': {'id': version, 'abbreviation': translation, 'textDirection': textDirection.name},
```

- [ ] **Step 4: Run them to see them pass**

Run: `flutter test test/features/library/offline_library_test.dart`
Expected: all passing.

- [ ] **Step 5: Commit**

```bash
git add lib/features/library/models/offline_book.dart test/features/library/offline_library_test.dart
git commit -m "feat: downloaded books keep which way their text runs" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 12: An Arabic edition in the example data

The mock follows the API's order (English, Arabic, German), with the first five verses of Arabic
Genesis 1 and placeholder lines elsewhere. Book names stay English, since this is example data.

**Files:**
- Modify: `lib/features/bible/api/mock_bible_data.dart`, `lib/features/bible/api/mock_bible_repository.dart`, `lib/features/library/api/mock_library_repository.dart`, `test/features/mock_repositories_test.dart`, `test/features/bible_store_test.dart`

- [ ] **Step 1: Write the failing tests**

In `test/features/mock_repositories_test.dart`, add `import 'dart:ui' show TextDirection;` and
`import 'package:biblenprayer/features/bible/api/mock_bible_data.dart';` to the imports. Replace the
test `'offers English (ASV) and German (TKW), like the API'` with:

```dart
    test('offers English (ASV), Arabic (KEHM) and German (TKW), in the API order', () async {
      final editions = await bible.fetchEditions();
      expect(editions.map((e) => [e.id, e.language, e.translation]), [
        ['en-asv', 'English', 'ASV'],
        ['arb-kehm', 'العربية', 'KEHM'],
        ['de-tkw', 'Deutsch', 'TKW'],
      ]);
      expect(editions.first.voicedVerses, 8398);
      expect(editions.map((e) => e.textDirection), [TextDirection.ltr, TextDirection.rtl, TextDirection.ltr]);
    });

    test('Arabic Genesis 1 opens with the real text', () async {
      final chapter = await bible.fetchChapter('arb-kehm', 'genesis', 1);
      expect(chapter.verses.first.text, MockBibleData.genesis1Kehm.first);
      expect(chapter.verses, hasLength(5));
    });
```

In `test/features/bible_store_test.dart`, change `expect(store.languages, ['English', 'Deutsch']);`
to `expect(store.languages, ['English', 'العربية', 'Deutsch']);`.

- [ ] **Step 2: Run them to see them fail**

Run: `flutter test test/features/mock_repositories_test.dart test/features/bible_store_test.dart`
Expected: FAIL to compile: `Member not found: 'genesis1Kehm'`.

- [ ] **Step 3: Add the edition and text to `lib/features/bible/api/mock_bible_data.dart`**

Add `import 'dart:ui' show TextDirection;` as the first import. Update the class comment's first
sentence to "Example data in the shape the API sends: three translations (one right to left), 66
books, a few chapters with real text and their voice-overs."

After `static const german = Edition(…);` add:

```dart
  /// Ketab El Hayat (New Arabic Version), © 1988, 1997, 2012 Biblica, Inc., CC BY-SA 4.0, as
  /// served by wldeh/bible-api. Right to left.
  static const arabic = Edition(
    id: 'arb-kehm',
    language: 'العربية',
    languageCode: 'ar',
    translation: 'KEHM',
    name: 'Ketab El Hayat (New Arabic Version)',
    attribution: '© 1988, 1997, 2012 Biblica, Inc. CC BY-SA 4.0 (creativecommons.org/licenses/by-sa/4.0). '
        'Source: eBible.org via wldeh/bible-api.',
    textDirection: TextDirection.rtl,
  );
```

Change `static const editions = [english, german];` to `static const editions = [english, arabic, german];`.

After the `genesis1Tkw` list add:

```dart
  /// The first five verses of Genesis 1 in Ketab El Hayat.
  static const genesis1Kehm = [
    'فِي الْبَدْءِ خَلَقَ اللهُ السَّمَاوَاتِ وَالأَرْضَ،',
    'وَإِذْ كَانَتِ الأَرْضُ مُشَوَّشَةً وَمُقْفِرَةً وَتَكْتَنِفُ الظُّلْمَةُ وَجْهَ الْمِيَاهِ، وَإِذْ كَانَ رُوحُ اللهِ يُرَفْرِفُ عَلَى سَطْحِ الْمِيَاهِ،',
    'أَمَرَ اللهُ: «لِيَكُنْ نُورٌ». فَصَارَ نُورٌ،',
    'وَرَأَى اللهُ النُّورَ فَاسْتَحْسَنَهُ وَفَصَلَ بَيْنَهُ وَبَيْنَ الظَّلامِ.',
    'وَسَمَّى اللهُ النُّورَ نَهَاراً، أَمَّا الظَّلامُ فَسَمَّاهُ لَيْلاً. وَهَكَذَا جَاءَ مَسَاءٌ أَعْقَبَهُ صَبَاحٌ، فَكَانَ الْيَوْمَ الأَوَّلَ.',
  ];
```

- [ ] **Step 4: Serve it from `lib/features/bible/api/mock_bible_repository.dart`**

In `_text`, replace its first line,

```dart
    if (bookId == 'genesis' && chapter == 1) return version == 'de-tkw' ? MockBibleData.genesis1Tkw : MockBibleData.genesis1Asv;
```

with:

```dart
    if (bookId == 'genesis' && chapter == 1) {
      return switch (version) {
        'de-tkw' => MockBibleData.genesis1Tkw,
        'arb-kehm' => MockBibleData.genesis1Kehm,
        _ => MockBibleData.genesis1Asv,
      };
    }
```

Above `static String _name(…)` add the comment
`/// German names for de-tkw; English for the others (the Arabic example keeps English book names).`

- [ ] **Step 5: Mock downloads carry the direction (`lib/features/library/api/mock_library_repository.dart`)**

Replace the last two lines of `download`:

```dart
    final translation = MockBibleData.editions.firstWhere((e) => e.id == version).translation;
    return OfflineBook(version: version, bookId: bookId, bookName: book.name, translation: translation, chapters: chapters, downloadedAt: DateTime.now());
```

with:

```dart
    final edition = MockBibleData.editions.firstWhere((e) => e.id == version);
    return OfflineBook(
      version: version,
      bookId: bookId,
      bookName: book.name,
      translation: edition.translation,
      textDirection: edition.textDirection,
      chapters: chapters,
      downloadedAt: DateTime.now(),
    );
```

- [ ] **Step 6: Run the tests, then the whole suite**

Run: `flutter test test/features/mock_repositories_test.dart test/features/bible_store_test.dart`
Expected: all passing.

Run: `flutter test`
Expected: all passing. A test that fails only because it lists two editions or two languages gets
the Arabic one added in API order (English, العربية, Deutsch). Any other failure is a real problem:
stop and investigate it with superpowers:systematic-debugging.

- [ ] **Step 7: Commit**

```bash
git add lib/features/bible/api lib/features/library/api/mock_library_repository.dart test
git commit -m "feat: an Arabic edition in the example data" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 13: `ChapterStore.textDirection`

The direction comes from the downloaded copy when there is one, since offline the editions may never
have loaded. Otherwise it comes from the chapter's translation.

**Files:**
- Modify: `lib/features/bible/stores/chapter_store.dart`, `test/features/chapter_store_test.dart`

- [ ] **Step 1: Write the failing tests**

In `test/features/chapter_store_test.dart`, add `import 'dart:ui' show TextDirection;` and, inside
`main()` after the `open` helper, add:

```dart
  group('text direction', () {
    test('a chapter runs the way its translation does', () async {
      expect((await open('genesis', 1)).textDirection, TextDirection.ltr);
      expect((await open('genesis', 1, version: 'arb-kehm')).textDirection, TextDirection.rtl);
    });

    test('a downloaded book keeps its direction when the Bible could not load', () async {
      await offline.save(
        OfflineBook(
          version: 'arb-kehm',
          bookId: 'ruth',
          bookName: 'راعوث',
          translation: 'KEHM',
          textDirection: TextDirection.rtl,
          chapters: const {
            1: [(1, 'وَحَدَثَ فِي أَيَّامِ حُكْمِ الْقُضَاةِ')],
          },
          downloadedAt: DateTime(2026, 12, 3),
        ),
      );
      repo.offline = true;
      final neverLoaded = BibleStore(repo);

      final store = ChapterStore(repository: repo, bible: neverLoaded, offline: offline, version: 'arb-kehm', bookId: 'ruth', number: 1);
      await store.load();

      expect(store.chapter.verses.single.text, 'وَحَدَثَ فِي أَيَّامِ حُكْمِ الْقُضَاةِ');
      expect(store.textDirection, TextDirection.rtl);
    });
  });
```

- [ ] **Step 2: Run them to see them fail**

Run: `flutter test test/features/chapter_store_test.dart`
Expected: FAIL to compile: `The getter 'textDirection' isn't defined for the type 'ChapterStore'`.

- [ ] **Step 3: Implement in `lib/features/bible/stores/chapter_store.dart`**

Add `import 'dart:ui' show TextDirection;` as the first import.

After `bool _voicesUnavailable = false;` add `TextDirection _textDirection = TextDirection.ltr;`.

Replace the first two lines of `fetch()`:

```dart
    final downloaded = (await _offline?.read(version, bookId))?.chapter(number);
    _fromDownload = downloaded != null;
```

with:

```dart
    final book = await _offline?.read(version, bookId);
    final downloaded = book?.chapter(number);
    _fromDownload = downloaded != null;
    _textDirection = book?.textDirection ?? _translationDirection();
```

After the `voicesUnavailable` getter add:

```dart

  /// Which way this chapter's text runs: from the downloaded copy, else from its translation.
  TextDirection get textDirection => _textDirection;

  TextDirection _translationDirection() {
    for (final edition in _bible.editions) {
      if (edition.id == version) return edition.textDirection;
    }
    return TextDirection.ltr;
  }
```

- [ ] **Step 4: Run them to see them pass**

Run: `flutter test test/features/chapter_store_test.dart`
Expected: all passing.

- [ ] **Step 5: Commit**

```bash
git add lib/features/bible/stores/chapter_store.dart test/features/chapter_store_test.dart
git commit -m "feat: a chapter knows which way its text runs, online or downloaded" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 14: Lay out scripture right to left

Only scripture flips; the English UI around it stays left to right.
- **Chapter rows:** the whole row mirrors, so the verse number moves to the right. The "now playing" bar moves to the start edge, and the English tag under the verse stays left to right.
- **Verse sheet and verse of the day:** the verse text is laid out right to left across the full width.

**Files:**
- Create: `test/features/bible/verse_row_test.dart`
- Modify: `lib/features/bible/components/verse_row.dart`, `lib/features/bible/views/chapter_view.dart` (`_verseRow`), `lib/features/bible/sheets/verse_sheet.dart:141`, `lib/features/home/components/verse_of_the_day_card.dart` (the verse `Text`), `test/flows/bible_flow_test.dart`

- [ ] **Step 1: Write the failing widget test `test/features/bible/verse_row_test.dart`**

```dart
import 'package:biblenprayer/features/bible/components/verse_row.dart';
import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _text = 'فِي الْبَدْءِ خَلَقَ اللهُ السَّمَاوَاتِ وَالأَرْضَ،';

Widget _row({TextDirection? direction}) => MaterialApp(
  home: Scaffold(
    body: direction == null
        ? VerseRow(
            verse: const Verse(book: 'التكوين', bookId: 'genesis', chapter: 1, number: 1, text: _text),
            tag: 'Open, waiting for a voice',
            voice: VerseVoice.open,
            playing: false,
            onTap: () {},
          )
        : VerseRow(
            verse: const Verse(book: 'التكوين', bookId: 'genesis', chapter: 1, number: 1, text: _text),
            tag: 'Open, waiting for a voice',
            voice: VerseVoice.open,
            playing: false,
            onTap: () {},
            textDirection: direction,
          ),
  ),
);

void main() {
  testWidgets('a right-to-left verse has its number on the right and keeps the English tag readable', (tester) async {
    await tester.pumpWidget(_row(direction: TextDirection.rtl));

    expect(tester.getCenter(find.text('1')).dx, greaterThan(tester.getCenter(find.text(_text)).dx));
    expect(Directionality.of(tester.element(find.byKey(const Key('verse-1')))), TextDirection.rtl);
    expect(tester.widget<Text>(find.text('Open, waiting for a voice')).textDirection, TextDirection.ltr);
  });

  testWidgets('a verse runs left to right unless told otherwise', (tester) async {
    await tester.pumpWidget(_row());

    expect(tester.getCenter(find.text('1')).dx, lessThan(tester.getCenter(find.text(_text)).dx));
  });
}
```

- [ ] **Step 2: Run it to see it fail**

Run: `flutter test test/features/bible/verse_row_test.dart`
Expected: FAIL to compile: `No named parameter with the name 'textDirection'`.

- [ ] **Step 3: Rewrite `VerseRow.build` and add the parameter (`lib/features/bible/components/verse_row.dart`)**

Change the class comment's last sentence to "While it plays it turns white with an espresso bar at
its start (the left, or the right for a right-to-left text)."

In the constructor, after `this.fontSize = 19,` add `this.textDirection = TextDirection.ltr,`.
After `final double fontSize;` add:

```dart

  /// Which way the scripture runs. Right to left mirrors the row: the number goes on the right.
  final TextDirection textDirection;
```

Replace `build` with:

```dart
  @override
  Widget build(BuildContext context) {
    final (dot, tagColor, tagWeight) = switch (voice) {
      VerseVoice.someone => (AppColors.good, AppColors.muted, FontWeight.w400),
      VerseVoice.mine => (AppColors.espresso, AppColors.ink, FontWeight.w600),
      VerseVoice.open => (AppColors.warm, AppColors.warm, FontWeight.w600),
    };
    return Directionality(
      textDirection: textDirection,
      child: Material(
        key: Key('verse-${verse.number}'),
        color: playing ? AppColors.card : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: playing
                ? const BoxDecoration(
                    border: BorderDirectional(start: BorderSide(color: AppColors.espresso, width: 3)),
                  )
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${verse.number}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(verse.text, style: AppText.scripture.copyWith(fontSize: fontSize)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              tag,
                              // The tag is English copy: its punctuation stays where English puts it.
                              textDirection: TextDirection.ltr,
                              style: TextStyle(fontSize: 12, color: tagColor, fontWeight: tagWeight),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
```

- [ ] **Step 4: Run it to see it pass**

Run: `flutter test test/features/bible/verse_row_test.dart`
Expected: 2 passing.

- [ ] **Step 5: Pass the direction everywhere scripture is shown**

`lib/features/bible/views/chapter_view.dart`: in `_verseRow`, after `fontSize: services.bible.textSize.verse,` add:

```dart
      textDirection: store.textDirection,
```

`lib/features/bible/sheets/verse_sheet.dart`: replace line 141,

```dart
            Text(verse.text, style: AppText.scripture.copyWith(fontSize: 26, height: 1.3)),
```

with:

```dart
            SizedBox(
              width: double.infinity,
              child: Text(verse.text, textDirection: store.textDirection, style: AppText.scripture.copyWith(fontSize: 26, height: 1.3)),
            ),
```

`lib/features/home/components/verse_of_the_day_card.dart`: replace the verse `Text(verse.text, style: const TextStyle(…))` block with:

```dart
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    verse.text,
                    textDirection: services.bible.edition.textDirection,
                    style: const TextStyle(
                      fontFamily: AppFonts.word,
                      fontSize: 24,
                      height: 1.15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.card,
                    ),
                  ),
                ),
```

- [ ] **Step 6: Write the failing flow tests**

In `test/flows/bible_flow_test.dart`, inside `group('language and navigation', …)` after the
"choosing Deutsch" test, add:

```dart
    testWidgets('Arabic reads right to left: verses, the verse sheet and the verse of the day', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');
      await tapKey(tester, 'language-العربية');
      expect(find.text('العربية · KEHM · Round 1'), findsOneWidget);

      await tapKey(tester, 'book-genesis');
      await tapKey(tester, 'chapter-1');
      expect(find.text(MockBibleData.genesis1Kehm.first), findsOneWidget);
      expect(Directionality.of(tester.element(find.byKey(const Key('verse-1')))), TextDirection.rtl);

      await tapKey(tester, 'verse-1');
      final rtl = find.byWidgetPredicate(
        (w) => w is Text && w.data == MockBibleData.genesis1Kehm.first && w.textDirection == TextDirection.rtl,
      );
      expect(rtl, findsOneWidget);
    });

    testWidgets('the verse of the day follows the chosen translation’s direction', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');
      await tapKey(tester, 'language-العربية');
      await tapKey(tester, 'nav-home');

      final verse = find.byWidgetPredicate(
        (w) => w is Text && w.textDirection == TextDirection.rtl && (w.data ?? '').startsWith('Psalms 23:1'),
      );
      expect(verse, findsOneWidget);
    });
```

(`flutter/widgets.dart`, already imported there, provides `Directionality`, `TextDirection` and `Text`.)

- [ ] **Step 7: Run the flows, then everything**

Run: `flutter test test/flows/bible_flow_test.dart`
Expected: all passing.

Run: `flutter analyze` then `flutter test`
Expected: `No issues found!` and all passing.

- [ ] **Step 8: Commit**

```bash
git add lib/features/bible lib/features/home/components/verse_of_the_day_card.dart test
git commit -m "feat: Arabic and Kurdish scripture reads right to left" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 15: Re-record the live API responses

Needs the API from Task 9 running on port 3001.

**Files:**
- Modify: `test/fixtures/api/versions.json`, `test/features/bible/api_live_shapes_test.dart`
- Create: `test/fixtures/api/progress-{arb-kehm,ckb-okss,ny-tccl,cs-bkr,ee-oal,sr-Latn-srp1865,es-bes}.json`

- [ ] **Step 1: Change the test first**

In `test/features/bible/api_live_shapes_test.dart`, add `import 'dart:ui' show TextDirection;`.
Inside `liveRepository()`, in the `routes` map after the `de-tkw/progress` entry, add:

```dart
    for (final v in ['arb-kehm', 'ckb-okss', 'ny-tccl', 'cs-bkr', 'ee-oal', 'sr-Latn-srp1865', 'es-bes'])
      '/api/v1/bible/$v/progress': 'progress-$v',
```

Replace `expect(editions.map((e) => e.id), ['en-asv', 'de-tkw']);` with:

```dart
    expect(editions.map((e) => e.id), [
      'en-asv', 'arb-kehm', 'ckb-okss', 'ny-tccl', 'cs-bkr', 'ee-oal', 'de-tkw', 'sr-Latn-srp1865', 'es-bes',
    ]);
    expect(editions.where((e) => e.textDirection == TextDirection.rtl).map((e) => e.id), ['arb-kehm', 'ckb-okss']);
```

- [ ] **Step 2: Run it to see it fail**

Run: `flutter test test/features/bible/api_live_shapes_test.dart`
Expected: FAIL. The recorded `versions.json` still lists two translations.

- [ ] **Step 3: Record the responses**

```bash
curl -sf http://localhost:3001/api/v1/bible/versions -o test/fixtures/api/versions.json
for v in arb-kehm ckb-okss ny-tccl cs-bkr ee-oal sr-Latn-srp1865 es-bes; do
  curl -sf "http://localhost:3001/api/v1/bible/$v/progress" -o "test/fixtures/api/progress-$v.json"
done
ls -la test/fixtures/api
```

Expected: `versions.json` has nine entries with `textDirection`, and there are seven new `progress-*.json` files.

- [ ] **Step 4: Run it to see it pass**

Run: `flutter test test/features/bible/api_live_shapes_test.dart`
Expected: all passing.

- [ ] **Step 5: Commit**

```bash
git add test/fixtures/api test/features/bible/api_live_shapes_test.dart
git commit -m "test: live API responses with nine translations" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

### Task 16: App docs

**Files:**
- Modify: `README.md`, `docs/superpowers/specs/2026-12-03-bible-module-design.md`, `docs/superpowers/specs/2026-12-03-more-bible-languages-design.md`

- [ ] **Step 1: README**

- Line 9: change "(scripture from wldeh/bible-api in English and German," to "(scripture from wldeh/bible-api in nine languages, Arabic and Kurdish right to left,".
- Lines 63–65: replace the paragraph "Scripture is the American Standard Version (English) and …" with:

```markdown
Scripture is English (ASV) by default, plus Arabic, Central Kurdish, Chichewa, Czech, Ewe, German,
Serbian and Spanish, each public domain or CC BY-SA 4.0 and credited under its books and chapters.
Arabic and Kurdish verses read right to left. The example data (`Services.mock`, tests) offers
English, Arabic and German, with real text for Genesis 1 (Arabic: its first five verses) and Psalm 23
and placeholder lines elsewhere.
```

- Lines 118–119: replace the bullet "Each language needs a translation we may use. …" with:

```markdown
- Each language needs a translation we may use, with clean verses. Nine pass; most other
  wldeh/bible-api texts have translator notes glued into the verses, merge verses, lack books, or
  forbid commercial use. Korean, Tagalog and Japanese are not in wldeh at all.
```

- Line 129: change "and\n  a cleanly licensed Spanish (and Korean, Tagalog, Japanese) text." to "and\n  a source for Korean, Tagalog and Japanese texts."

- [ ] **Step 2: Bible module spec**

In `docs/superpowers/specs/2026-12-03-bible-module-design.md`:
- Replace the `Languages` row (line 29) with:

```markdown
| Languages | Nine: English (ASV, the default), Arabic, Central Kurdish, Chichewa, Czech, Ewe, German, Serbian, Spanish ([more languages](2026-12-03-more-bible-languages-design.md)) | Public domain or CC BY-SA, all 66 books, clean verses. Most other wldeh texts glue translator notes into verses (KJV, Hindi, Swahili…) or merge verses |
```

- Replace the open item "Spanish, Korean, Tagalog and Japanese texts we may use." with
  "Korean, Tagalog and Japanese texts: not in wldeh/bible-api."

- [ ] **Step 3: This feature's spec**

In `docs/superpowers/specs/2026-12-03-more-bible-languages-design.md`, change
"Status: design approved, not built." to "Status: built on `feat/bible-module` in both repositories."
If Task 7 dropped a text, its table row and "Why these seven" were already updated there.

- [ ] **Step 4: Commit**

```bash
git add README.md docs/superpowers/specs
git commit -m "docs: nine Bible languages, right to left for Arabic and Kurdish" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

## Part 4: Verification

### Task 17: Full checks and screenshots

**Files:** none, unless the font check fails (then Task 18).

- [ ] **Step 1: API: types, lint and every suite, including the database ones**

From `bible-and-pray-api`:

```bash
npx tsc --noEmit -p .
npx eslint "src/**/*.ts"
eval "$(grep -E '^POSTGRES_(USER|PASSWORD|PORT)=' .env | sed 's/^/export /')"
TEST_DATABASE_URL="postgresql://$POSTGRES_USER:$POSTGRES_PASSWORD@localhost:$POSTGRES_PORT/bible_and_pray_test" npm test
```

This reads only the three Postgres values from `.env`, not the whole file. If the password has
characters that are special in URLs (`@ : / ? #`), percent-encode them in the URL.

Expected: no type errors, no lint errors, and all passing with no database suite skipped. The URL
names `bible_and_pray_test`, never `bible_and_pray`.

- [ ] **Step 2: App: analyze and test**

From `bible-and-pray-mobile`: `flutter analyze` then `flutter test`
Expected: `No issues found!` and all passing.

- [ ] **Step 3: Web screenshots against the running API**

1. Start the app in the background: `flutter run -d web-server --web-port 8099 --web-hostname localhost`. Wait for `is being served at http://localhost:8099`.
2. With Playwright, resize to 400×860 and open `http://localhost:8099`. The app draws to a canvas, so tap by coordinates and read screenshots.
3. If the welcome screen shows, there is no saved session. Ask the user for an account to sign in with, or for permission to create a throwaway account in the dev database, which you then delete.
4. Open Bible, tap the `العربية` chip, open Genesis, then chapter 1. Take a screenshot.
5. Repeat for `کوردی`, Genesis 1.

Check each screenshot:
- Verse numbers sit on the right and the text is right-aligned.
- The Arabic letters join, with no boxes or question marks.
- The English tag under each verse reads normally.

Also open one left-to-right new language (e.g. Čeština, Genesis 1) and confirm diacritics render.

- [ ] **Step 4: Android, if a device is available**

Run: `flutter devices`.
If an Android emulator or phone is listed:
1. Run `flutter run -d <id> --dart-define=API_BASE_URL=http://10.0.2.2:3001/api`. For a phone, use the computer's LAN address instead.
2. Open Arabic Genesis 1 and capture it with `adb exec-out screencap -p > "$TEMP/android-arabic.png"`. Read the image and make the same checks.

If no device is listed, record "Android not checked: no emulator or phone".

- [ ] **Step 5: Decide on the font**

If the Arabic or Kurdish glyphs render well on web (and Android, if checked), the system fallback
stays; skip Task 18. If they show boxes, mismatched shapes or broken joining, do Task 18.

- [ ] **Step 6: Clean up**

Stop the web server task, then make sure nothing is left on its port. The API on 3001 stays
running, as it was before this work; tell the user it now runs the new code.

```bash
netstat -ano | grep ":8099 .*LISTENING" || echo "8099 free"
```

If a PID is shown, stop it with `taskkill //PID <pid> //F` and check again.

### Task 18 (only if Step 5 of Task 17 says so): Bundle Noto Naskh Arabic

**Files:**
- Create: `assets/fonts/NotoNaskhArabic.ttf`
- Modify: `pubspec.yaml` (`flutter: fonts:`), `lib/app/theme/app_theme.dart` (`AppText.scripture`), `lib/features/home/components/verse_of_the_day_card.dart` (verse style), `README.md` (fonts line)

- [ ] **Step 1: Add the font (SIL Open Font License)**

```bash
curl -sfL -o assets/fonts/NotoNaskhArabic.ttf "https://raw.githubusercontent.com/google/fonts/main/ofl/notonaskharabic/NotoNaskhArabic%5Bwght%5D.ttf"
ls -la assets/fonts/NotoNaskhArabic.ttf
```

Expected: a file of a few hundred KB.

- [ ] **Step 2: Declare it in `pubspec.yaml`**, under `flutter: fonts:` next to the existing families:

```yaml
    - family: NotoNaskhArabic
      fonts:
        - asset: assets/fonts/NotoNaskhArabic.ttf
```

- [ ] **Step 3: Use it as the scripture fallback**

In `lib/app/theme/app_theme.dart`, change `AppText.scripture` to:

```dart
  static const scripture = TextStyle(
    fontFamily: AppFonts.word,
    fontFamilyFallback: ['NotoNaskhArabic'],
    fontSize: 19,
    height: 1.35,
    color: AppColors.ink,
  );
```

In `verse_of_the_day_card.dart`, add `fontFamilyFallback: ['NotoNaskhArabic'],` to the verse `TextStyle`.

In `README.md`, change the fonts line to
`Fonts: DM Sans, Newsreader and Noto Naskh Arabic, SIL Open Font License (see \`assets/fonts/\`).`

- [ ] **Step 4: Check and commit**

1. Run `flutter analyze` and `flutter test`. Expect no issues and all passing.
2. Rerun Task 17 Step 3, then Step 6 to clean up.
3. Commit:

```bash
git add assets/fonts/NotoNaskhArabic.ttf pubspec.yaml lib README.md
git commit -m "feat: Noto Naskh Arabic for Arabic and Kurdish scripture" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```
