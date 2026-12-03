# More Bible languages from wldeh/bible-api

Date: 2026-12-03. Status: built on `feat/bible-module` in both repositories. Builds on
[the Bible module](2026-12-03-bible-module-design.md), in both repositories on `feat/bible-module`.

## What it does

The Bible tab offers six more languages, each with one full translation (66 books) from
wldeh/bible-api, next to English (ASV) and German (TKW):

| Language (as shown) | wldeh id | Translation | eBible id | Licence | Direction |
| --- | --- | --- | --- | --- | --- |
| Español | `es-bes` | La Biblia en Español Sencillo | `spabes` | Public domain | ltr |
| العربية | `arb-kehm` | Ketab El Hayat (Biblica® Open) | `arbnav` | CC BY-SA 4.0 | rtl |
| Čeština | `cs-bkr` | Bible kralická 1613 | `ces1613` | Public domain | ltr |
| Srpski | `sr-Latn-srp1865` | Daničić–Karadžić 1865 (Latin) | `srp1865` | Public domain | ltr |
| Chichewa | `ny-tccl` | Biblica® Open Contemporary Chichewa | `nya` | CC BY-SA 4.0 | ltr |
| Eʋegbe | `ee-oal` | Biblica® Open Agbenya La | `ewe` | CC BY-SA 4.0 | ltr |

The New Testament needs no work: both existing translations already list and read all 27 books
(checked on the live API and in the running app). It sits below the 39 Old Testament books.

## Why these six

wldeh at the pinned revision (`1d6987e2`, also its latest commit) has 210 versions in 139
languages. A translation gets in only if all of these hold:

1. **All 66 books.** wldeh's `scope` label is unreliable. The Chinese FEB and Portuguese BLT
   "Bibles" have 27 books, Indonesian TSI 39, Marathi IRV 14, Gujarati and Estonian 5, and Dutch
   1939 has no Esther.
2. **Clean verses.** Most modern texts have translator notes glued into the verse, with nothing
   marking where the note ends: `…“Mimi ni wa Kefa,”1:12 Yaani Petro. na…`. Notes like these were
   found in 1–10% of verses in Hindi (both), Bengali (both), Vietnamese OVCB, Swahili, Tamil,
   Telugu, Igbo, Hausa, Luganda, Kikuyu, Punjabi, Kannada and English BSB, and in 54% of Italian
   Diodati verses. Reina Valera 1909 splices in cross-references. Central Kurdish OKSS hides its
   notes behind invisible right-to-left marks (U+200F inside "1:6"); the full check found about
   2,000 once it looked past them. They can't be stripped reliably, so these texts are out.
3. **One row per verse.** Persian OPCB, Malayalam, Kannada OKCV and parts of Telugu and Hindi
   OHSS merge verses (`"verse": "2-15"`), which breaks "one voice per verse". Versión Biblia Libre
   and Vietnamese 1925 repeat every chapter, as KJV does.
4. **A licence that allows selling offline copies.** Public domain, CC BY or CC BY-SA. Out:
   Swedish SKB, Thai KJV and Urdu Geo (CC BY-NC-ND), Polish UBG (CC BY-ND).

The table above passed 1–3 on the whole text, with the two exceptions approved under Decisions.
Central Kurdish passed a first sample (chapters 1 and 2 of every book) and failed the full check.
Licences come from each text's
eBible.org copyright page. No wldeh revision has Korean, Tagalog, Japanese, French or Russian.
Yoruba OYCB came close (notes in 0.06% of verses) and is left out.

## Decisions

| Question | Decision | Why |
| --- | --- | --- |
| Source | wldeh only, through the existing API proxy and chapter cache | Asked for; no new integration. eBible.org has clean copies of the texts that failed and could be a later, separate project |
| Who maps a text's folders | A script, `npm run translation:admit -- <wldeh-id>` (`src/scripts/admit-translation.ts` in the API repo, beside `role:grant`) | Folders are localized and alphabetical with no book codes (`sanmateo`, `أخبارالأيامالأول`); hand-written tables for seven candidate texts invite mistakes |
| How folders are matched | Chapter count and verses per chapter against ASV; the book's name from the provider's own `book` field. Folders it can't tell apart (e.g. Philemon and Jude: 1 chapter, 25 verses) stop the script until mapped by hand in the text's entry in `src/scripts/admission/sources.ts` (folder → book id), so a re-run gives the same result | Verse-count signatures identify almost every book; the rest are few and obvious to a reader |
| Admission check | Same script, over the whole text: 66 book folders; every row belongs to its book and chapter; whole verse numbers with no repeats or empty verses; no glued notes. Verses a text leaves out (modern texts omit some, such as Matthew 17:21), chapter counts and verse totals that differ from the canon are reported for review but do not block (German Joel has 4 chapters, a real difference). Nothing is written unless the blocking checks pass | The sample covered chapters 1–2 only; the pinned revision is immutable, so a text that passes once stays good |
| If a listed text fails the full check | It is dropped and the failure reported; no patching of scripture | Editing the text by hand is error-prone and, for CC BY-SA, makes it an adaptation |
| Exceptions approved after the full check | Two, each named in `sources.ts` and carried into the translation file so the API applies them too. **Arabic:** its only merged row, Acts 15:25-26 (the translator joined two verses into one sentence), is served as verse 25 with no verse 26; one voice reads both. **Serbian:** the provider's copy shows č, ć, đ as è, æ, ð throughout (Windows-1250 read as Windows-1252); they are repaired in verse text and book names when read | Both are exact and limited: one named row; a letter map Serbian never otherwise needs. Any other merged row is still refused |
| Where translations live | `src/models/translations/<id>.ts`, one file each (the German table moves there too); `bible.model.ts` keeps the canon, types and lookups | Eight or more 66-row tables would bury the model file |
| Text direction | New `textDirection: "ltr" \| "rtl"` on each translation, sent by `/versions` and inside offline downloads (the bundle already reuses the public translation object) | Arabic is right-to-left (Central Kurdish was too, before it failed the full check) |
| Credit | `attribution` carries what CC BY-SA asks for: holder, licence name and URL, source. E.g. "© 2020 Biblica, Inc. CC BY-SA 4.0 (creativecommons.org/licenses/by-sa/4.0). Source: eBible.org via wldeh/bible-api." | Already shown under the book list; no new field |
| Order of `/versions` | English first (the default), then the rest by English language name | Stable and neutral |
| Language label | Each language in its own name (Español, العربية, Čeština…) | As English and Deutsch today |
| What right-to-left changes in the app | Only scripture: verse rows in a chapter, the verse sheet, the home verse of the day. Headers, buttons and the book list stay left-to-right | The interface is in English; book names in Arabic script order themselves inside the row |
| Fonts | System fallback for Arabic script (Newsreader has none); bundle Noto Naskh Arabic only if the fallback looks wrong on web or Android | Avoids a large font until it is needed |
| Language chips | Unchanged: eight chips in the scrolling row | A picker is only needed with many more languages |
| Voice-overs, reading, prices | Unchanged: per translation per verse; one per book across translations; prices per canonical book | Already keyed by version and canonical book id |

## Changes

**bible-and-pray-api**

- `src/scripts/admit-translation.ts` (`npm run translation:admit`): lists a text's folders at the
  pinned revision, fetches every chapter (jsDelivr, then raw GitHub), maps, checks, writes
  `src/models/translations/<id>.ts`. Its parts live in `src/scripts/admission/`: the folder
  matcher, the chapter check, the file writer, and `sources.ts` (each text's name, credit,
  direction and hand mappings).
- `src/models/canon.ts`: the 66 canonical books, moved out of `bible.model.ts` so translation files
  can use them without an import cycle.
- `src/models/translations/`: `en-asv.ts`, `de-tkw.ts` and the six admitted files; `index.ts` exports
  them in `/versions` order.
- `Translation` gains `textDirection`; `publicTranslation` sends it. It also gains the optional,
  internal `letters` and `merged` (the approved exceptions), which `publicTranslation` leaves out;
  `normalizeRows` applies them to provider rows in `fetchChapter` and in the admission check.
- Tests: the folder matcher (including a hand-mapped pair); a consistency test over every
  translation file (66 canonical ids in order, unique folders, positive chapters, valid direction,
  non-empty credit); `/versions` lists the eight in order; `fetchChapter` asks for the URL-encoded
  Arabic folder.

**bible-and-pray-mobile**

- `Edition.textDirection` from `/versions`, left-to-right when absent.
- `OfflineBook.textDirection` from the bundle, left-to-right for books downloaded before.
- Scripture in verse rows, the verse sheet and the verse of the day is laid out in the edition's
  direction.
- Mock data gains a right-to-left edition; widget tests cover RTL rendering and the new chips.

**Docs**: the Bible module spec's "Languages" decision and open item, and both READMEs.

## Errors

As today: a missing chapter is 404, a provider timeout 504, invalid provider data 502. Admitted
texts come from an immutable revision and passed the full check, so runtime data errors should not
happen.

## Testing and rollout

- The API tests above, and the full check run once per new translation (its report goes in the
  pull request).
- Read-only check against the running dev API: one chapter of each new translation (it fills the
  dev database's chapter cache, which is harmless). Anything that writes user data uses the test
  database.
- App unit and widget tests above; screenshots of an Arabic chapter on web, and on Android when an
  emulator or phone is available (none is set up on the development machine today).
- The API ships first; the app works against either API version because `textDirection` defaults
  to left-to-right.

## Not built / open

- Korean, Tagalog, Japanese, French, Russian: not in wldeh. They need another source.
- An eBible.org import for clean copies of Hindi, Bengali, Swahili, Vietnamese, Tamil, Yoruba,
  Chinese (Union Version) and Portuguese.
- New Testament-only translations (32 more languages) and translations with merged verse ranges.
- A quicker way to reach the New Testament in the book list.
- The admission check does not detect character-set damage (Serbian's was found by reading the
  generated book names). Read the names in every generated file before adding it.
