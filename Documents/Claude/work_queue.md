# Work queue: DEMImport   (updated 2026-12-27)
Next IDs: Q011 · S001 · W015 · D005 · T002 · B001 · L001 · R001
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
*As of: 2026-12-27 04:47*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 The corrected elevation code is also checked on real PASDA files
*Five errors were fixed and checked with made-up tiles and the one real tile on this computer. Nine test sections need other real files, which are not here.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Run those nine sections, above all the one for tile 32001260PAS_dem, whose own file states wrong limits.
- **Why:** The fix for that tile was only tried on an imitation of it.
- **Next by:** Sean
- **Next:** Answer Q008 (may five files, 113 MB, be downloaded?)
- **Sean's part:** Light: one answer, 1 min
- **Duration:** Claude 15 min, Sean 1 min
- **Can start:** when Q008 is answered
- **Waits on:** Sean's answer to Q008
- **As of:** 2026-12-27 04:45
- **W-items:**
  - W004 (Claude, waiting): the fix for tile 32001260PAS_dem works on the real tile; turn on the two checks left commented out in its test. Resumes when: Q008 is answered

### #2 Sean has reviewed the new README, and leftover files are gone
*The Laps parts of the README were rewritten for this code. Files of the Laps library are still in the repo.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Review of the README; a decision on the leftover files.
- **Why:** The README is what a new user sees first; pictures and slides of another library confuse.
- **Next by:** Sean
- **Next:** T001, then Q009
- **Sean's part:** Light: read the README, one answer, 10 min
- **Duration:** Claude 10 min, Sean 10 min
- **Can start:** now
- **Waits on:** Sean's review
- **As of:** 2026-12-27 04:45
- **W-items:**
  - T001 (Sean, light): does the README read well, and is anything wrong or missing for a new user?
  - W009 (Claude, waiting): leftover files are out of the repo; notes below. Resumes when: Q009 is answered

### #3 The repo is on template v1.10, with its demos as panels, and can be released
*Compared with the template on 2026-12-27: 18 changes, listed in Documents/Documentation_DEMImport_templateUpdate.md. None is made yet.*
- **Status:** Waiting
- **Goal:** G2
- **What:** The main demo with the standard start-up block and a menu, three demos as panels, standard test checks, a release section in the README.
- **Why:** Needed before any merge or release request (the Kit, 2026-12-27); a new user finds the same layout as in every other repo of the lab.
- **How:** In the order of section 4 of the change list, each step tested.
- **Then:** Sean tries one demo on screen; then the others are built the same way.
- **Next by:** Sean
- **Next:** Answer Q010 (approve the change list?)
- **Sean's part:** Light: approve the list, 5 min; try the demos, 15 min
- **Duration:** Claude 2 h (a guess), Sean 20 min
- **Can start:** when Q010 is answered
- **Waits on:** Sean's answer to Q010
- **As of:** 2026-12-27 04:47
- **W-items:**
  - W014 (Claude, waiting): the changes C1 to C18; next: C10, the four functions that use gca or gcf. Resumes when: Q010 is answered

### #4 The remaining wishes of the demo's TO-DO list are done
*Four older TO-DO entries are still open, and one function has no working test.*
- **Status:** Someday
- **Goal:** G1
- **What:** Small improvements; notes below.
- **Why:** Faster queries and clearer names; nothing gives a wrong answer because of them, as far as known.
- **Next by:** Claude
- **Next:** W011: with merge method 'first', skip tiles whose points already have an elevation, and time it.
- **Sean's part:** Unattended: none, except the new names in the second entry
- **Duration:** Claude 1 h, Sean 5 min
- **Can start:** someday
- **As of:** 2026-12-27 04:45
- **W-items:**
  - W011 (Claude, someday): the four open TO-DO entries; notes below
  - W013 (Claude, someday): fcn_DEMImport_scrapePASDA has a test that runs it; notes below

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q008** (asked in this repo's chat): May Claude download five files, 113 MB together, from the PASDA website into its own work folder, to run the DEMImport tests that need real files? They are tiles 17002190PAN, 32001260PAS, 21001790PAN and 38002680PAN (21 to 23 MB each) and laser scan file 13736E388029N (25 MB). (A) Yes, all five. (B) Only tile 32001260PAS (22 MB), the one with wrong limits. (C) No: made-up tiles are enough. Not included: ten more tiles, about 220 MB, for one test with PennDOT points that checks only sizes.
- **Q009** (through the Kit): May Claude remove these leftover files of other work from the DEMImport repo? The Laps pictures in `Images/`, `Documents/LapsLibrary.pptx`, the release checklist of the Laps repo in `Documents/`, `tempXML.xml` and the empty `tempDownloadOfDEM.zip.html`. (A) Yes, all; they stay in git history. (B) Only the two temporary files. (C) No.
- **Q010** (asked in this repo's chat): May Claude bring DEMImport to the lab's current template (v1.10), as listed in Documents/Documentation_DEMImport_templateUpdate.md? The main demo gets the standard start-up block and a menu, three demos play as panels, tests and README follow the standard; no function, input or result changes its name. (A) Yes, the whole list; removing files still waits for Q009. (B) Only the functions and tests first (C8 to C13), the demos later. (C) No, or changes to the list.

### Tests to run
*T-step ranges and the design file they are in.*
- T001: read README.md on the branch `claude/2026-12-27-kit-add`.

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- none

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- none

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W009**: `XMLsWithProblems/` also holds the same tiles two or three times (three runs in April 2026). It is not in Q009, since it is data of this repo.
- **W011**, open entries of script_demo_DEMImport.m, "TO-DO": (1) the test of queryElevationsFromMatchedTiles is not in the standard form, and its fast-mode cases test another function; (2) clearer names, and a margin input, for selectEntriesByBoundingBox; (3) with 'first', all tiles are still read; (4) a plot for queryElevationsFromMatchedTiles. The entry about empty limits is done: it works, and case 20005 of the queryElevations test checks it.
- **W013**: the function waits for a key press, reads the live website for 30 minutes and overwrites `Data/scrapeDirectoryResultPASDA.mat`. A test needs a start address and an output file as inputs.
- **CLAUDE.md is behind the code** since 2026-12-27: goals and backup are answered (D002); the demo no longer stops at line 446; the `G:` paths are gone; queries no longer download by themselves; `dependencies.json` and the demo's list agree; the three headers are right; `tempDownloadOfDEM.zip` is no longer written. To be updated once Sean agrees in this repo's chat, since the request came from another session.

## Finished (newest first)
- 2026-12-27 W012: RepoCensus asked which repos use DEMImport (Q006). Its answer goes into CLAUDE.md, "Related repos".
- 2026-12-27 W001, W002, W006, W010: the demo runs to its end (a copy, without its install part); file name and calls agree; no `G:` paths; tests that called nothing got real checks (except W013); one list of libraries.
- 2026-12-27 W003, W005, and W004 on an imitation tile: fixed; the new tests fail on the old code and pass on the new. W005 mattered only for tiles that do not name their fill value: MATLAB handles the others itself.
- 2026-12-27 Found on the way and fixed: the bulk copy stopped on lists of fewer than 5 entries; the zip reader left its temporary folder behind; no warning when points got no elevation.
- 2026-12-27 W007, W008: README and data notes rewritten (review: T001); three headers corrected. The README picture went from 55 MB to 0.9 MB (Q003).
- 2026-12-27 First setup session: CLAUDE.md filled in from the code, records filled in (skill bc-setup, broadcast BC011).
- 2026-12-27 Project set up from Claude_BrennanStarterKit (core, matlab).
