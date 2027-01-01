# Decisions: DEMImport
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-27 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-27 04:22 to 04:26 ET · Sean Brennan (in the Kit's chat; relayed by the Kit's session, not seen here)
- Both goals stand (G1 correct elevations, G2 usable from the README).  ← Q001 A
- `LargeData/` is backed up on Penn State OneDrive and on the 6 TB drive at home.  ← Q002 A
- The 55 MB README picture is replaced by a small one; the 23 MB `Data/scrapeDirectoryResultPASDA.mat` stays, as an exception.  ← Q003 A
- Points are latitude and longitude in degrees; elevations are in meters above sea level.  ← Q005
Why: answers to the setup questions.
Affects: work_queue.md, style_exceptions.md, README.md, Images/.

## D003 · 2026-12-27 04:27 ET · the Kit's defaults, told to Sean (relayed by the Kit's session)
- The Laps parts of the README are rewritten in the same layout, for Sean to review.  ← Q004 A
- Elevation files are looked for in the repo's own `LargeData/`, with the folder as an input.  ← Q007 A
- Feet limits stay [south north west east], as the code returns them; the headers were corrected. This order was not put to Sean.  ← Q005
Why: the work could go on without waiting.
Affects: W006, W007, W008.

## D004 · 2026-12-27 04:39 ET · Claude, open to Sean's correction
Downloads are off by default: one function, `fcn_DEMImport_downloadFile`, does them all, and it stops unless `MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS` is '1'. This also changes normal use: a query that needs a missing tile now stops with a message, where it used to download the tile by itself.
Why: tests and queries downloaded files without asking (the Kit's request of 2026-12-27).
Affects: all functions and tests that download, script_demo_DEMImport.m, README.md.

## D005 · 2026-12-27 about 05:00 ET · Sean Brennan (in the Kit's chat, Kit Q392 A and Q393 A; relayed by the Kit's session, not seen here)
- The move to template v1.10 is approved without a yes for each list. Demos get the template's names and form; names, inputs and results of library functions stay.  ← Q010 A
- Code zips and stray system files may be removed with `git rm` after a check. Elevation data zips are never removed. Any other removal, and any renamed function, still waits for Sean. (DEMImport has no code zips.)
Why: one answer for five repos.
Affects: W014, Q009 (still open).

## D006 · 2026-12-31 22:14 ET · Sean Brennan (in the Kit's chat, Kit Q433, "Yes, both"; relayed by the Kit's session, not seen here)
- DEMImport moves from template v1.10 to v1.11 (release Templates_2026_12_28). Names, inputs and results of library functions stay.
- From the same message: no merge or release request yet; no elevation or library downloads and no installer run without a yes from Sean; every known bug becomes a B-item; questions are asked in this repo's own chat.
- Sean's rule of 2026-12-30, as the Kit gave it: no release of a repo with known bugs, and functions that do not fully work, or work poorly, count as bugs.
Why: the repo must be on the current template before any release.
Affects: W016, B001 to B010, Documents/Documentation_DEMImport_templateUpdate.md.
