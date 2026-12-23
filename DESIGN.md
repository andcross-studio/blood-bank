# How Blood Bank works

```
 the thread that draws            │   any other thread
                                  │
 screens ── read, write, watch    │   Clerk.turn(now, wall) ── prepare(bytes)
    │                             │      │
  Desk ── what is here            │      ├── Fetcher   what to ask the network for ── Wire
    │                             │      ├── guess     what may be opened next
 the UI kit ── openings           │      └── Engine    where things are kept: files, or another
```

`bank` has `caps: []`. The time, the engine, the network and the turns come from its host, so a test can supply them, and so can a browser.

| | lines | |
|---|---|---|
| `bank/bank.blood` | 342 | what a screen meets, and the desk |
| `bank/lane.blood` | 85 | how things cross between threads |
| `bank/lister.blood` | 217 | lists of records, sorted and searched. Can be left out |
| `bank/clerk.blood` | 561 | joins the parts, one turn at a time; lets go; explains |
| `bank/fetcher.blood` | 137 | what to ask for, and when. No engine, no clock |
| `bank/guesser.blood` | 29 | what is worth making ready |
| `bank/engine.blood` | 30 | what is asked of a store |
| `files/files.blood` | 343 | the first engine |

**Crossing.** A value crosses by one atomic store of its handle, so neither side ever waits for the other. (Blood's channels may: `try_recv` can spin behind a sender that lost its core half way.) What it replaces goes back the
same way and is freed over there. What the UI wants is three boxes passed round: the writer fills its own and swaps, so only the latest counts and nothing is allocated.

**A turn** saves what was written, does at most one thing that takes long (asks the engine, prepares a section, a step of upkeep), and says when the next is due. Blood parks threads with a call Apple keeps private, and a browser's page may not
park, so the store never waits: its host does.

**Engine.** The bank keeps what is true whatever the engine: a write is never refused, what isn't saved yet shows all the same, a failed save is given again with the next, answers are let go when they run out or there is no room. The engine promises what only it can: *all or none, and
safe when I say so*.

**A change that can't be saved** stays on the screen and is tried again after 1, 2, 4 … 32 seconds. `Desk.stuck` says so, and whether the device is full; it says nothing again once all is safe. Until then the change is only in memory, and is lost if the app closes. An answer waits to be kept until all that is wanted
has come, or more than four wait: killed before that, the app has those few to fetch again, and nothing else is lost.

**Files.** Changes go in a journal, flushed before they are called saved. When there is time it is folded into a page for each section, written beside the old one and renamed over it. The journal is replayed whole and in order, so over a page that has some of it already it comes to the same, and a
crash at any point costs nothing. After a failed write the journal's file isn't trusted, and the next is written whole. Opening reads nothing; the first look at a record reads the journal, about half a megabyte at most, and one page, however much is stored.

**Fetcher.** Told what is wanted and isn't here, the most wanted first. A touch is asked for at once, anything else after a tenth of a second, so a list flung past asks for nothing. It gives way: with all requests out, a guess is called off for what isn't one.
A failure is left alone 1, 2, 4 … 60 s, or as long as its source says. An open section past its time is asked about with its tag.

**Guesser.** A guess at one of 200 costs 200 times its size for each time it is right. So a thing is guessed at if its size, times how many of its kind are in view, is within the budget, 64 KB: a dozen small rows are, the 200 words of a page aren't, and a touch catches the one. Sizes are
learned from what has come. A simulated reader at human speed judged it (`proof/opening_tests.blood`; first visits, rows in view for half a second, 40 openings each; 32 for words):

| | no guesses | 64 KB | no limit |
|---|---|---|---|
| a row, good network: whole in its first frame | 5% | **100%** | 100% |
| a row, poor network | 5% | 12% | 12% |
| … and the usual wait from the touch | 1.7 s | 0.9 s | 0.9 s |
| one of 200 words, good network: from the touch, 0.1 s of it before the finger lifts | 0.22 s | 0.22 s | 0.18 s |
| fetched and never used, for each opening: rows, words | 0 | 17 KB, 0 | 17 KB, 206 KB |

On a second visit every screen was whole in its first frame, on a good network, a poor one and none. Nothing else was tried in the score: nearness to the middle, size on the screen and what was opened before would each have to earn their place against this.

**Limits a host sets:** `Rules.hold` (never passed), `guess` (off where a request has a price), `keep`, `room`, `until` (0 withdraws a collection: recalled, and its files deleted), and `Clerk.budget` (0 on a paid connection or low power).

## Left out, until a screen can't do without it

Merging edits made on two devices, and sending writes to a server · collections built from others, joins, queries · undo · a reader of packs · one section standing for part of another · answers that bring
others along · upgrading old records (the app reads what it wrote) · counting how often something wasn't there · learning how often guesses are right · encryption and compression (an engine can wrap another) · two processes to a folder.

## A simpler way, weighed

One queue for each kind of data, over plain files: less code for one kind, and where this began. Each kind then brings its own cancelling, limits and crash bugs, in each host's language, and none of it runs from a seed. A database that the UI queries: reading then allocates, and
can wait for a lock. It stays the right thing for searching large tables, behind `prepare`.

## What holds the UI to it

The compiler: a package with `caps: []` can't give itself files, a network, a clock, threads or C, and one whose entry points have no `needs` can't be lent them unnoticed. What it can't refuse is waiting on a lock, reading
`std.perf.now_ns`, or calling `bank.Clerk`: an app needs a test that looks for those names.
