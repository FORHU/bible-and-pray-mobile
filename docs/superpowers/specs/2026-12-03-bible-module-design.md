# Bible module: scripture, voice-overs, moderation, offline books

Date: 2026-12-03. Status: built on `feat/bible-module` in both repositories.

## What it does

- **Bible**: languages from the API (English by default, the choice remembered), 66 books per
  translation with their own names and chapter counts, chapters, verses.
- **Voice-overs**: record a verse (microphone, preview, record again, upload). One voice per verse,
  first come, first served; one per user per book, so 66 at most. Listen to anyone's.
- **Reports**: five reasons (profanity, unclear, wrong verse, inappropriate, other with an optional
  note), once per user per voice-over. At six reports a voice-over is flagged for moderators and
  stays playable.
- **Moderation**: moderators and admins (a `user_roles` row) review the queue: start review, keep
  (approve) or remove. Remove hides the recording and frees its verse and its reader's book.
- **Reading progress**: a "Mark as read" button after every chapter (tap again to unmark). Each
  book's percentage on the Bible tab is the chapters you marked read of its chapters. Reading is
  not voicing: the voice-over round and counts stay separate, and the app's copy says "voice" for
  recording ("You voiced Psalms 23:4", "Voice Genesis 1:12").
- **Offline books**: buy a book once (price from the server), confirmed by the payment provider
  server-side, then download it in any translation as often as wanted, free. It reads offline,
  including when the app starts without a connection.

## Decisions

| Question | Decision | Why |
| --- | --- | --- |
| Where scripture comes from | The API proxies wldeh/bible-api at a pinned revision, cached per chapter in Postgres; jsDelivr first, raw GitHub when jsDelivr refuses (the repo is over its 50 MB limit) | Reuses the existing integration; the app never calls wldeh directly |
| Languages | Eight: English (ASV, the default), Arabic, Chichewa, Czech, Ewe, German, Serbian, Spanish ([more languages](2026-12-03-more-bible-languages-design.md)) | Public domain or CC BY-SA, all 66 books, clean verses. Most other wldeh texts glue translator notes into verses (KJV, Hindi, Swahili…) or merge verses |
| Scope of "one per verse" | Per translation (`version, book, chapter, verse`) | Different texts are different readings |
| Scope of "one per book" | Per canonical book across translations | Keeps the stated total of 66 per user |
| How the rules are enforced | Unique constraints in Postgres, with a nullable `live` column (TRUE while it holds its slots, NULL once removed) and CHECK constraints tying it to `status` | Concurrent uploads cannot both win; tested with simultaneous requests and by dropping the constraint to see the test fail |
| Choosing a verse | Any open verse (the prototype handed you the first open one) | The requirement lets the reader pick chapter and verse |
| Audio | WAV (16 kHz mono) from the app; the API also accepts M4A. Format and duration are read from the file; max 30 s, 6 MB | The client's claims are never trusted |
| Audio storage | Local disk behind an `AudioStorage` interface | No object store exists yet |
| Payments | A provider-neutral `PaymentGateway`; only a development sandbox exists. Ownership is granted only from the provider's answer (confirm or signed webhook); webhook events are recorded once | No provider is configured; IAP can plug in (receipt as `proof`) |
| Book price | `book_prices` table, $0.99 each to start, set by admins | Prices live on the server |
| Points vs money | Books are priced in money through the payment flow; the prototype's "10 points per book" download is gone | One way to own a book. **Open:** the product may prefer points |
| What a book's percentage counts | Chapters you marked read of the book's chapters | Reading and voice-overs are different things; marking is explicit, one button after each chapter |
| Where reading is kept | `chapter_reads` on the API (primary key user, translation, book, chapter), per translation | Survives reinstalls and follows the account; chapter numbering differs between translations (German Joel has 4) |
| Reading offline | The app shows a mark at once, keeps it on the device per account, and sends it on the next sync or mark | Downloaded books are read offline; a refused mark is undone |
| Scripture responses | The scripture routes answer with bare JSON, the rest with `{message}`; the app reads the former with `envelope: false` | Keeps the API's documented contract |

## Not built / open

- A real payment provider (App Store / Google Play receipt verification) and refunds from the stores.
- Object storage for audio; a silence check on uploads; rate limits tuned for chapter browsing (the
  API's global limit is 100 requests per 15 minutes per IP in production).
- Bible rounds ("finished N×"): the count is 0 until rounds exist on the server.
- Verse of the day is fixed to Psalm 23:1; church standings are still example data.
- Whether a removed reader may record again in that book (today: yes, as in the backend spec).
- Korean, Tagalog and Japanese texts: not in wldeh/bible-api.
