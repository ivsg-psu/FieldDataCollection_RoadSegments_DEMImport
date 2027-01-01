# Work queue: DEMImport   (updated 2027-01-01)
Next IDs: Q027 · S001 · W026 · D012 · T007 · B015 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Confirmed by Sean, 2026-12-27 (Q001 A, D002).*
- **G1 Anyone in the group can give latitude/longitude points in Pennsylvania and get correct ground elevations.** Done when: the query tests pass, with test track points within 1 m of the measured heights, and tests cover the bad tile and cells without data.
- **G2 A new user can install and run DEMImport on any computer from the README alone.** Done when: the demo runs from start to end without the `G:` drive, and the README describes this code.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **PASDA**: the Pennsylvania website the elevation files are downloaded from.
- **Tile**: one zip file with the elevation grid of one square of land.
- **Made-up tile**: a small tile written by `fcn_DEMImport_fillSampleTile`, so a test needs no download and the right answer is known.
- **Download guard**: `fcn_DEMImport_downloadFile`, which stops unless downloads are allowed by a setting.

## Priorities
*As of: 2027-01-01 03:21*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 The first release is ready to ask for
*All known bugs are closed, and what is left out is listed in the README under "Future work". The release check passes and a clean install works. Left: a short try by hand of the new inputs by name, then the two requests.*
- **Status:** Now
- **Goal:** G2
- **What:** Sean tries the inputs by name (T006); then Claude sends the merge request and the release request.
- **Why:** Other repos and computers get this code only through a release; `main` still has the code of April 2026.
- **Next by:** Sean
- **Next:** T006, two minutes; then Claude prepares the two requests (skill merge-and-release)
- **Sean's part:** Light: the merge and the release, 10 min
- **Duration:** Claude 30 min, Sean 10 min
- **Can start:** now
- **As of:** 2027-01-01 03:21
- **W-items:**
  - T006 (Sean, light): are inputs by name easy to use, and is the error for a misspelled name clear?
  - W020 (Claude, waiting): the merge request and the release request. Resumes when: T006 is answered

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to. Asked in this repo's own chat (the Kit's KIT-D105).*
- none

### Tests to run
*T-step ranges and the design file they are in.*
- T006: Documents/Documentation_DEMImport_templateUpdate.md, "Tests for the user".

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- none known.

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- none

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **Real files for the tests:** the 20 files of `Data/testFiles.csv` are staged, whole and hashed, in `C:\Users\snb10\Desktop\Claude\Project_DEMImport\SharedTestFiles_DEMImport`, for Sean to copy to the shared folder of the team.
- **The copy of LargeData on drive D:** (Sean, 2027-01-01; read only): of 13,931 elevation tiles that PASDA lists with data, 6,167 have the right size, 7,306 are not there (all of the South, and North/2006/20000000), and 458 are empty files (298 in North/2008/30000000, 160 in North/2008/40000000). Their names: `Project_DEMImport\copy_of_LargeData_wrong_sizes.txt`. It is a temporary scratch drive; 14 test files were added to it on 2027-01-01. It is a spinning disk: a first access after a pause can fail with "fatal device hardware error" while it spins up, which is normal and not a fault (Sean, relayed by the Kit, 2027-01-01 2:00 AM). Wait, then try once more; only an error while it is already running is worth reporting.
- **Looked wrong, is not** (2026-12-31): (1) 37,401 of the 51,332 elevation entries in the list state no area: PASDA keeps empty files for squares not flown that year. All 40,000 PennDOT road points tried (of 370,023, over the whole state) lie in a tile with a known area. (2) The XML reader gives one answer for a list of files: they are alternatives for one tile.
- `XMLsWithProblems/` holds the same tiles two or three times (three runs in April 2026). It is data of this repo, so it stays.

## Finished (newest first)
- 2027-01-01 The release check (fcn_DebugTools_testRepoForRelease) passes: 432 test sections run, 432 passed, 2 cases skipped (downloads are off; a file of the PennDOTSHP repo). A clean install from an empty folder works: three libraries from GitHub, four demos to their last panel, the README example gives 366.24 m.
- 2027-01-01 W025: the 15 older functions take optional inputs by name too, and no commented-out DebugTools checks are left (Q026). Checked: 28 results of older calls on real tiles are the same before and after; a test of both forms in each test script.
- 2027-01-01 W011: fcn_DEMImport_selectEntriesByBoundingBox: clearer names, help, and MarginInDegrees (Q023).
- 2027-01-01 Found by the release check and fixed: a test that expected a plot of files that cannot be read; three test cases that tested nothing; help texts that named functions no longer called; two old TO-DO notes already solved.
- 2027-01-01 B014: a query on a bridge gives the ground below it. Cause: the elevation tiles hold no bridges. Stated as a limit in the README and the help (Q022 A, D010).
- 2027-01-01 W021 to W024, T005: closed here and listed in README.md, "Future work" (Q025 A, D011): roads in a laser scan, heights on top of bridges, colors from photos (download of 762 MB approved), driver's view, the shared folder on a second computer.
- 2027-01-01 Laser scan ideas tried and written down: roads, bridges, photos, driver's view (Documents/Documentation_DEMImport_laserScanIdeas.md). No library code changed.
- 2027-01-01 T004 (Sean): demo 4 "looks clear"; the download question and the NaN are "very clear"; the second computer waits (T005).
- 2027-01-01 W019: a second try after 5 seconds when a data drive does not answer (Q020, D009): unzipping a tile, making folders, the hash check, the earlier results of the area job. Also seen on the real drive D: while it was asleep: the first read of a good tile failed with "Invalid ZIP file", the second worked (24.7 s in all; 0.2 s once awake). Tests: 404 sections pass, 7 of them skipped.
- 2027-01-01 W018: the repo no longer needs the full drive (D008). 20 real files for testing, listed with sizes and hashes; a shared folder; test cases without their file say SKIPPED. Tests: 390 sections pass with the 20 files, 7 of them skipped; with no real files 31 are skipped and none fails.
- 2027-01-01 B013 (Sean, T003): a query for a tile that was not on the computer stopped with a red error. Expected: a question. Cause: the download guard stops with an error, by design. Fix: fcn_DEMImport_queryElevationsFromMatchedTiles asks Y/N first. Guard: its test case 20006.
- 2027-01-01 T001, T002, T003 (Sean): the README looks good; the demos look good, but demo 4 should show a real place (done); B013. The base station in the plots is the right one.
- 2027-01-01 W017: bugs B001 to B008, B010 and B012 fixed, each with a test that fails on the code before. B001 handle of the plot; B002 no figure in fast mode; B003 the main query draws its points on a map; B004 the bulk copy asks Y/N (Q016 A); B005 the website scan has a start address and an output file (Q012 A); B006 a missing XML file; B007 no work files in the current folder; B008 'first' reads only the tiles it needs (Q012 A); B010 queried points visible in the 3D plot; B012 a tile file of 0 bytes counts as missing. Tests: 360 sections pass, 1 stops for want of real files (W018).
- 2027-01-01 B009: the 6.5 m at point 10 of the test track is a bridge (Sean, Q014 A); the tile shows the cut through the track's embankment there. The demo says so.
- 2027-01-01 W004: the real tile 32001260PAS_dem, whose own file states wrong latitudes, gives the limits worked out by hand in April 2026 (within 0.00001 degrees). Four files downloaded with Sean's yes (Q015).
- 2027-01-01 W009: 15 leftover files removed (Q009 A). W013, W015: part of W017. CLAUDE.md brought up to date (Q013 A).
- 2026-12-31 W016: moved to template v1.11 (D006): section titles and inner functions as in the template, a fourth demo (laserScan) in place of testTrackLidar, release notes in their own file. Tests: 342 sections pass (326 before), the same 9 stop for want of real files.
- 2026-12-31 B011: the error message of fcn_DEMImport_ensureLocalZipFromPASDAPath for a wrong path was cut off before it named the path. Cause: `\'` in the message text, which MATLAB cannot read. Fix: `\\'`. Guard: its invalid-path test case, which used to pass on any error.
- 2026-12-31 Q006 answered by RepoCensus (its receipt for W012): none of the 82 public repos it searched uses DEMImport; private repos were not searched.
- 2026-12-27 W014: moved to template v1.10 (Q010, D005): main demo with bootstrap v1.8 and menu, three demos as panels with explanation files, MATLAB's own input checks, plots that name their axes, safer test checks.
- 2026-12-27 W012: RepoCensus asked which repos use DEMImport (Q006). Its answer is in CLAUDE.md, "Related repos".
- 2026-12-27 W001, W002, W006, W010: the demo runs to its end (a copy, without its install part); file name and calls agree; no `G:` paths; tests that called nothing got real checks; one list of libraries.
- 2026-12-27 W003, W005, and W004 on an imitation tile: fixed; the new tests fail on the old code and pass on the new. W005 mattered only for tiles that do not name their fill value: MATLAB handles the others itself.
- 2026-12-27 Found on the way and fixed: the bulk copy stopped on lists of fewer than 5 entries; the zip reader left its temporary folder behind; no warning when points got no elevation.
- 2026-12-27 W007, W008: README and data notes rewritten (review: T001); three headers corrected. The README picture went from 55 MB to 0.9 MB (Q003).
- 2026-12-27 First setup session: CLAUDE.md filled in from the code, records filled in (skill bc-setup, broadcast BC011).
- 2026-12-27 Project set up from Claude_BrennanStarterKit (core, matlab).
