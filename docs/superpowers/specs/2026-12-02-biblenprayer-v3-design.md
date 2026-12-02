# BibleNPrayer V3 — design delta

Date: 2026-12-02 · Status: approved · Builds on `2026-12-01-biblenprayer-app-design.md`

## Goal

Bring the Flutter app in line with the BibleNPrayer V3 prototype (after the second meeting). The
architecture stays: repository interfaces with mock implementations chosen in `app/services.dart`,
`ChangeNotifier` stores, simulated audio. Only the UI and the data it needs change.

Source of truth for screens, copy and example data: the BibleNPrayer V3 HTML prototype.

## What changes

**Bible: one voice per verse, first come, first served.** "Many takes, best wins" and likes are gone.
Each verse has at most one reading. You can read one verse in each of the 66 books. Opening an open
verse hands you the next open verse in line. Once you read a verse in Genesis, other open verses
say "You already read Genesis 1:N". Upload replaces Send.

**Reports and the admin queue.** A voiced verse can be reported with a reason (not the Bible verse,
cursing or insults, sexual content, politics or ads, other). Reports go to an admin queue, sorted by
report count. The admin removes a recording (the verse reopens, yours too) or keeps it. Home has an
"Admin: report queue" button with the open count; the queue is its own screen at `/admin`.

**Editions that start again.** Each language has one translation, a count of finished Bibles and the
current round (Korean 개역개정 2,565×, English NIV 200×, Español RVR1960 112×, Tagalog MBBTAG 48×,
日本語 新改訳 9×). The Bible tab shows "English · NIV · Round 201", "Finished 200×" and the verses
voiced this round. Home's whole-Bible panel becomes a language race.

**Levels count books, not verses.** "Books you voiced: 11 of 66"; reading Genesis makes it 12.

**Chapter screen.** Text size control (small, medium, large), a "Next open verse" card, verse tags
"Name · City", "You · Davao", "Next in line. Tap to read it." or "Open, waiting for a voice".
English text is the NIV (Genesis 1:1–14, Psalm 23:1) with the Biblica notice, as in the prototype.

**Prayer requests cap at 100 prayers.** Wall cards show the request (voice, or written text), "Who
prayed N / 100" with the first three voices playable, "+ N more prayers", and Pray, "Full · listen"
or "You prayed". A full request closes recording; listening stays. Requests can be voice or text.

**For me lists your open requests (up to 3).** Newest prayers first, "Play N new prayers", each card
opens its own page with every voice, Play all, and "God answered" (then Love gift). At 3 open
requests, Ask for prayer explains the limit instead of opening the form.

**History.** Past requests keep their text, status (God answered / Still praying), rounds, dates and
the names of everyone who prayed. Pray again reposts for 24 hours (once a day) with an optional voice
update. Love gift is split evenly among everyone who prayed, in every round.

**Points.** Unchanged apart from the note that finished Bibles can be downloaded too.

## Out

Real APIs, audio, licensing (NIV needs a Biblica license before launch); filters for other
translations; dating, events, pilgrimages, marketplace.
