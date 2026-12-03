# BibleNPrayer V3 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Update the Flutter app from the V2 to the V3 prototype: one voice per verse, reports and
an admin queue, editions with rounds, levels by books, 100-prayer cap, For me as a list, History,
Pray again.

**Architecture:** Unchanged (see `docs/superpowers/specs/2026-12-01-biblenprayer-app-design.md`).
Repositories keep their interface-plus-mock shape; their methods change to match V3. Delta:
`docs/superpowers/specs/2026-12-02-biblenprayer-v3-design.md`.

**Tech Stack:** Flutter 3.50 / Dart 3.14, `material_ui`, go_router 18, lucide_icons_flutter, intl,
flutter_test, fake_async.

The code for each task lives in its commit; this plan lists the files, the tests that drive them and
the commands that verify them. Store logic is written test-first. Branch: `feat/v3-ui`.

---

### Task 1: Shared tokens and components

**Files:** `lib/app/theme/app_colors.dart` (warmSoft `#F4ECE4`, warmText `#8A5A3E`, noteText
`#6D5446`, flag `#A0503C`; drop `liked`), `lib/shared/components/basics.dart` (`CapChip`,
`KeepNote`, `StatusPill`), `lib/shared/components/action_card.dart` (the prototype's `.next-cta`,
dark or calm), `lib/shared/components/voice.dart` (`VoiceRow.compact`),
`lib/shared/components/recorder_panel.dart` ("Listen back", optional `playbackText` played as
"Your recording · Simulated playback", done note "Listen back, then upload.")

- [ ] Implement. `flutter analyze` → no new issues. Commit `feat: V3 shared tokens and components`.

### Task 2: Bible data for V3

**Files:** `lib/features/bible/models/reading.dart` (replaces `take.dart`), `models/edition.dart`,
`models/report.dart`, `models/book.dart` (`myVerse`), `models/progress.dart` (levels by books; no
`BibleStats`), `models/verse.dart` (one verse-of-the-day reader), `api/bible_repository.dart`,
`api/mock_bible_data.dart`, `api/mock_bible_repository.dart`
**Test:** `test/features/mock_repositories_test.dart`

- [ ] Write tests: Genesis 1:1 is "In the beginning God created the heavens and the earth.";
      verses 12 and 14 have no reading, verse 1 is Maria Santos (6 s), verse 2 Joshua Reyes;
      editions are Korean, English, Español, Tagalog, 日本語 with English NIV finished 200×, 27%;
      Psalms says "You read Psalm 23:4"; report queue has 4 items (Genesis 1:7 with 5 reports first),
      12 removed this week; verse of the day is Psalm 23:1 read by Kim Ji-hoon.
- [ ] `flutter test test/features/mock_repositories_test.dart` → FAIL. Implement. → PASS.

### Task 3: BibleStore (test-first)

**Files:** `lib/features/bible/stores/bible_store.dart`
**Test:** `test/features/bible_store_test.dart`

- [ ] Write tests: level 3 with 11 books, 14 to next; reading Genesis → 12 books, Genesis voiced +1,
      English voiced +1, church race +1; the next open verse is 12, then 14 after you read 12;
      `verseToRead(2)` on a voiced verse is 2, on open verse 14 is 12 (first in line); after one
      reading in Genesis you cannot read another (`canRead` false); a reading is at least 3 s;
      reporting verse 7 adds to the existing Genesis 1:7 item (6 reports), reporting verse 3 creates
      a new item; removing an item reopens its verse (yours too) and adds one to removed this week;
      keeping marks it kept; open reports count drops; text size defaults to medium (19 px);
      switching edition changes the round and voiced count; a failed load can be retried.
- [ ] Run → FAIL. Implement. Run → PASS. Commit `feat: one voice per verse, reports and editions`.

### Task 4: Bible screens

**Files:** `lib/features/bible/views/books_view.dart`, `views/chapter_view.dart`,
`components/edition_panel.dart`, `components/book_row.dart`, `components/language_chips.dart`,
`components/verse_row.dart`, `components/text_size_control.dart`, `components/next_verse_card.dart`,
`sheets/verse_sheet.dart`
**Test:** `test/flows/bible_flow_test.dart`

- [ ] Write flow tests: Genesis shows "Maria Santos · Davao", "Next in line. Tap to read it." and
      "Open, waiting for a voice"; "Read Genesis 1:12" opens the verse, record, "Upload my verse" →
      "Uploaded", the verse shows "You · Davao" and the card says "You read Genesis 1:12"; Upload is
      disabled before recording; reporting Genesis 1:2 for "Cursing or insults" → "Report sent";
      text size Large makes verses 24 px; choosing Korean shows "Korean · 개역개정 · Round 2,566";
      tapping Exodus shows "Prototype: open Genesis to try reading".
- [ ] Run → FAIL. Implement. Run → PASS. Commit `feat: V3 Bible screens`.

### Task 5: Admin report queue

**Files:** `lib/features/admin/views/report_queue_view.dart`,
`lib/features/admin/components/report_card.dart`, `lib/app/router/app_router.dart` (`/admin`)
**Test:** `test/flows/admin_flow_test.dart`

- [ ] Write flow tests: Home's "Admin: report queue" opens the queue with "4 to review" and Genesis
      1:7 first; "Remove, reopen verse" → toast, "Removed · verse reopened", "3 to review", and
      Genesis 1:7 reads "Open, waiting for a voice"; "Keep" → "Kept".
- [ ] Run → FAIL. Implement. Run → PASS. Commit `feat: admin report queue`.

### Task 6: Home

**Files:** `lib/features/home/views/home_view.dart`, `components/verse_of_the_day_card.dart`,
`components/journey_section.dart`, `components/level_panel.dart`, `components/progress_panels.dart`
(language race replaces whole Bible)
**Test:** `test/flows/welcome_flow_test.dart`

- [ ] Update tests: Home shows "The Lord is my shepherd, I lack nothing.", "Faithful Reader",
      "11 of 66", "Language race", "2,565×", "Onnuri Church, Seoul"; "Prayers for you" opens
      "Your prayer requests"; "Read a verse" opens Genesis 1:12's sheet.
- [ ] Run → FAIL. Implement. Run → PASS. Commit `feat: V3 Home`.

### Task 7: Prayer data and PrayerStore (test-first)

**Files:** `lib/features/prayers/models/prayer_request.dart` (`RequestKind`, `PrayerRequest` with
kind, round, cap 100; `MyRequest`; `HistoryEntry`; `GiftTarget`), `api/prayer_repository.dart`,
`api/mock_prayer_repository.dart`, `stores/prayer_store.dart`
**Tests:** `test/features/prayer_store_test.dart`, `test/features/mock_repositories_test.dart`

- [ ] Write tests: 4 of 5 requests open (Father in surgery is full at 100); praying adds you once and
      never past 100; you cannot pray for a full request; 3 my requests with 4 new prayers, listed
      new-first then most hours left; playing one new prayer lowers its count, Play all clears it;
      God answered marks a request answered; at 3 open requests you cannot post, with 2 you can, and
      a text request goes to the wall top and into your requests; History has 3 entries; Pray again
      makes round 4, "Posted today", puts the request on the wall with "round 4"; gift targets count
      everyone who prayed (23 for your request, 38 for "Lose weight this year"); marking gifted.
- [ ] Run → FAIL. Implement. Run → PASS. Commit `feat: prayer cap, your requests and history`.

### Task 8: Prayer screens

**Files:** `lib/features/prayers/views/prayers_view.dart`, `components/request_card.dart`,
`components/request_body.dart`, `components/my_requests_section.dart` (replaces
`for_me_section.dart`), `components/my_request_page.dart`, `components/history_section.dart`,
`sheets/request_sheet.dart`, `sheets/new_request_sheet.dart`, `sheets/pray_again_sheet.dart`,
`sheets/love_gift_sheet.dart`; `test/flows/helpers.dart` (start with custom services)
**Test:** `test/flows/prayer_flow_test.dart`

- [ ] Write flow tests: praying on the wall → "You prayed", "24 / 100"; the full request shows
      "This request is full." and no recorder; Ask for prayer at the limit shows "You have 3 open
      requests"; with 2 open, a text request posts and appears on the wall; For me → open a request
      → God answered → Love gift → "Thank the 23 people who prayed", "13 points", Send → balance 940;
      History → Pray again → "Round 4 is on the wall", button "Posted today"; History love gift for
      "Lose weight this year" → "Thank the 38 people who prayed".
- [ ] Run → FAIL. Implement. Run → PASS. Commit `feat: V3 prayer screens`.

### Task 9: Points, cleanup, docs

**Files:** `lib/features/points/views/points_view.dart`, `stores/points_store.dart` (gift subtitle
"Split evenly among N people who prayed"), `test/features/points_store_test.dart`,
`test/widget_test.dart` (replace the broken counter test with an app smoke test), `README.md`

- [ ] `flutter analyze` → No issues found. `flutter test` → all pass.
- [ ] Commit `feat: V3 points copy, smoke test and README`.
