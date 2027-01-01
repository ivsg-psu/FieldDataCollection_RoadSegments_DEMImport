# Work queue: DEMImport   (updated 2026-12-31)
Next IDs: Q014 · S001 · W018 · D007 · T004 · B012 · L001 · R001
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
*As of: 2026-12-31 22:28*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 No known bug is left in the functions
*Ten bugs are listed below under "Bugs (open)". No release goes out while one is open, and a function that works poorly counts as a bug (Sean, 2026-12-30, relayed by the Kit).*
- **Status:** Now
- **Goal:** G1
- **What:** Fix B001 to B010, each with a test that fails on today's code.
- **Why:** The main function draws no plot when asked for one, and the bulk download cannot be used without editing its code.
- **How:** Five need no answer from Sean: B002, B003, B006, B007, B010. Three wait for Q011 and Q012: B001, B005, B008. B004 needs a way to say "yes, go on"; B009 needs someone who knows the test track.
- **Next by:** Claude
- **Next:** W017, starting with B003, the missing plot of the main function
- **Sean's part:** Light: Q011, Q012 and one look at point 10 of the test track (B009), 5 min
- **Duration:** Claude 2 h, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-31 22:28
- **W-items:**
  - W017 (Claude, now): B002, B003, B006, B007 and B010 are fixed, with tests; next: B003
  - W015 (Claude, waiting): B001, fcn_DEMImport_plotLatLonLimits gives back the plot's handle. Resumes when: Q011 is answered
  - W013 (Claude, waiting): B005, fcn_DEMImport_scrapePASDA has a test that runs it; notes below. Resumes when: Q012 is answered
  - W011 (Claude, waiting): B008, and two older TO-DO entries; notes below. Resumes when: Q012 is answered

### #2 Sean has tried the demos and the functions by hand
*Hidden tests pass, and all four demos play to their last panel. Nobody has seen them on a screen yet, and hidden tests do not show whether something works well in a person's hands.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Sean plays the four demos, then types four commands.
- **Why:** A demo's pace and look can only be judged by a person; the repo is not ready for a release before that.
- **Then:** Claude records what Sean finds as bugs, and fixes them.
- **Next by:** Sean
- **Next:** T002: run script_demo_DEMImport and press Enter for each demo
- **Sean's part:** Light: 12 min
- **Duration:** Claude 30 min, Sean 12 min
- **Can start:** now
- **Waits on:** Sean's tests T002 and T003
- **As of:** 2026-12-31 22:28
- **W-items:**
  - T002 (Sean, light): do the four demos teach well: pace, clarity, size?
  - T003 (Sean, light): are the plots of the functions useful, and the message about a missing file clear?

### #3 The corrected elevation code is also checked on real PASDA files
*Five errors were fixed and checked with made-up tiles and the one real tile on this computer. Nine test sections need other real files, which are not here.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Run those nine sections, above all the one for tile 32001260PAS_dem, whose own file states wrong limits.
- **Why:** The fix was checked on the real test track tile with its stated limits falsified (all elevations the same as before, 2026-12-27), but not on the tile that is wrong at the source.
- **Next by:** Sean
- **Next:** Answer Q008 (may five files, 113 MB, be downloaded?)
- **Sean's part:** Light: one answer, 1 min
- **Duration:** Claude 15 min, Sean 1 min
- **Can start:** when Q008 is answered
- **Waits on:** Sean's answer to Q008
- **As of:** 2026-12-31 22:28
- **W-items:**
  - W004 (Claude, waiting): the fix for tile 32001260PAS_dem works on the real tile; turn on the two checks left commented out in its test. Resumes when: Q008 is answered

### #4 Sean has reviewed the new README, and leftover files are gone
*The Laps parts of the README were rewritten for this code. Files of the Laps library are still in the repo.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Review of the README; a decision on the leftover files and on CLAUDE.md.
- **Why:** The README is what a new user sees first; pictures and slides of another library confuse.
- **Next by:** Sean
- **Next:** T001, then Q009 and Q013
- **Sean's part:** Light: read the README, two answers, 10 min
- **Duration:** Claude 20 min, Sean 10 min
- **Can start:** now
- **Waits on:** Sean's review
- **As of:** 2026-12-31 22:28
- **W-items:**
  - T001 (Sean, light): does the README read well, and is anything wrong or missing for a new user?
  - W009 (Claude, waiting): leftover files are out of the repo; notes below. Resumes when: Q009 is answered

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to. Asked in this repo's own chat since 2026-12-31 (the Kit's KIT-D105).*
- **Q008**: May Claude download five files, 113 MB together, from the PASDA website into its own work folder, to run the DEMImport tests that need real files? They are tiles 17002190PAN, 32001260PAS, 21001790PAN and 38002680PAN (21 to 23 MB each) and laser scan file 13736E388029N (25 MB). (A) Yes, all five. (B) Only tile 32001260PAS (22 MB), the one with wrong limits. (C) No: made-up tiles are enough. Not included: ten more tiles, about 220 MB, for one test with PennDOT points that checks only sizes.
- **Q009**: May Claude remove these leftover files of other work from the DEMImport repo? The Laps pictures in `Images/`, `Documents/LapsLibrary.pptx`, the release checklist of the Laps repo in `Documents/`, `tempXML.xml` and the empty `tempDownloadOfDEM.zip.html`. (A) Yes, all; they stay in git history. (B) Only the two temporary files. (C) No.
- **Q011**: May Claude correct what the DEMImport function fcn_DEMImport_plotLatLonLimits gives back? Its header promises the handle of the plot, but it always gives back 0, so nobody can change the plot afterwards. (A) Yes, give back the handle. (B) No, keep 0 and correct the header.
- **Q012**: Which small changes to inputs and results of DEMImport functions are wanted? (A) Both of these: (1) with merge method 'first', skip tiles that are not needed, which is faster, but leaves gaps (NaN) in the second output, the table of raw elevations per tile; (2) two new optional inputs for fcn_DEMImport_scrapePASDA, a start address and an output file, so it can be tested. (B) Only (2). (C) None: leave these functions as they are.
- **Q013**: May Claude bring DEMImport's `CLAUDE.md`, the file Claude reads at every start, up to date with the code? What is out of date is listed below under Item notes. (A) Yes. (B) Show the new text first. (C) No.

### Tests to run
*T-step ranges and the design file they are in.*
- T002, T003: Documents/Documentation_DEMImport_templateUpdate.md, "Tests for the user".
- T001: read README.md on the branch `claude/2026-12-27-kit-add`.

## Bugs (open)
*Full B-items are kept here until closed (skill debugging). Each was seen by running the code on 2026-12-31, unless it says otherwise.*
- **B001** fcn_DEMImport_plotLatLonLimits always gives back 0. Expected: the handle of the plot, as its header says. (W015, Q011)
- **B002** fcn_DEMImport_plotLatLonLimits opens a figure in fast mode (figure number -1). Expected: no figure, as its header says.
- **B003** fcn_DEMImport_queryElevations draws nothing when it is given a figure number, and fcn_DEMImport_queryElevationsFromMatchedTiles opens the figure and closes it at once (the second: read, not run). Expected: a plot of the points with their elevations.
- **B004** fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive stops by itself when it expects to need more than 2 seconds, about 63 MB, and can then only be used by editing its code. Expected: a way to say "go on" when calling it. (Read, not run: it would download.)
- **B005** fcn_DEMImport_scrapePASDA waits for a key press, always reads the whole website (30 minutes or more), and always overwrites `Data/scrapeDirectoryResultPASDA.mat`. It has never been run by a test. (Read, not run; W013, Q012)
- **B006** fcn_DEMImport_extractLatLonLimitsFromXML, given a file that does not exist, warns "Skipping" and then stops with "Unrecognized function or variable 'allLimitsLatLon'". Expected: limits of NaN, or an error that names the file.
- **B007** Work files go into MATLAB's current folder: the XML reader writes `tempXML.xml` there, and the zip reader and the query of one tile delete and remake a folder `TempExtract`. So two queries at once in one folder break each other, and a user's own folder of that name would be lost. Expected: the temporary folder. (`tempXML.xml` seen; `TempExtract` read.)
- **B008** With merge method 'first', every matching tile is still read, which can be very slow (Sean's TO-DO of 2026-04-15). (Read; W011, Q012)
- **B009** At the test track, 11 of 12 points agree with the measured heights within 0.23 m, but point 10 is 6.5 m low. Goal G1 asks for 1 m. Not explained: a bridge there is a guess.
- **B010** fcn_DEMImport_queryElevationsFromSingleTile's plot names the queried point in its legend, but the point is hidden behind the surface; its height axis is meters above the test track's base station, not elevation. Seen with one point on the demo tile.

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- none

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W009**: `XMLsWithProblems/` also holds the same tiles two or three times (three runs in April 2026). It is not in Q009, since it is data of this repo.
- **W011**, open entries of script_demo_DEMImport.m, "TO-DO": (1) done 2026-12-27: the test of queryElevationsFromMatchedTiles now tests that function in fast mode too, and all merge methods; (2) clearer names, and a margin input, for selectEntriesByBoundingBox; (3) with 'first', all tiles are still read (B008); (4) a plot for queryElevationsFromMatchedTiles (B003). The entry about empty limits is done: it works, and case 20005 of the queryElevations test checks it.
- **W013**: the function waits for a key press, reads the live website for 30 minutes and overwrites `Data/scrapeDirectoryResultPASDA.mat`. A test needs a start address and an output file as inputs.
- **W015**: `h_geoplot = 0;` in fcn_DEMImport_plotLatLonLimits.m is never replaced. Its test passes because 0 also counts as a handle (MATLAB's root). The change is one line, but it changes a function's result, so it waits for Sean (D005).
- **Looked wrong, is not** (2026-12-31): (1) 37,401 of the 51,332 elevation entries in the list state no area, yet all 40,000 PennDOT road points tried (of 370,023, over the whole state) lie in a tile with a known area. (2) The XML reader gives one answer for a list of files: they are alternatives for one tile.
- **CLAUDE.md is behind the code** since 2026-12-27 (Q013): the demo is now a menu of four demos, with DemoScripts/ and Data/demoTiles/; the release notes are in Documents/Documentation_DEMImport_ReleaseNotes.md; the long jobs are in Documents/Documentation_DEMImport_buildingTheData.md; the library list is only in dependencies.json; goals and backup are answered (D002); the demo no longer stops at line 446; the `G:` paths are gone; queries no longer download by themselves; `dependencies.json` and the demo's list agree; the three headers are right; `tempDownloadOfDEM.zip` is no longer written; no other public repo uses DEMImport (Q006).

## Finished (newest first)
- 2026-12-31 W016: moved to template v1.11 (D006): section titles and inner functions as in the template, a fourth demo (laserScan) in place of testTrackLidar, release notes in their own file. Tests: 342 sections pass (326 before), the same 9 stop for want of real files.
- 2026-12-31 B011: the error message of fcn_DEMImport_ensureLocalZipFromPASDAPath for a wrong path was cut off before it named the path. Cause: `\'` in the message text, which MATLAB cannot read. Fix: `\\'`. Guard: its invalid-path test case, which used to pass on any error.
- 2026-12-31 Q006 answered by RepoCensus (its receipt for W012): none of the 82 public repos it searched uses DEMImport; private repos were not searched.
- 2026-12-27 W014: moved to template v1.10 (Q010, D005): main demo with bootstrap v1.8 and menu, three demos as panels with explanation files, MATLAB's own input checks, plots that name their axes, safer test checks. Not done: C17 (Q009).
- 2026-12-27 W012: RepoCensus asked which repos use DEMImport (Q006). Its answer goes into CLAUDE.md, "Related repos".
- 2026-12-27 W001, W002, W006, W010: the demo runs to its end (a copy, without its install part); file name and calls agree; no `G:` paths; tests that called nothing got real checks (except W013); one list of libraries.
- 2026-12-27 W003, W005, and W004 on an imitation tile: fixed; the new tests fail on the old code and pass on the new. W005 mattered only for tiles that do not name their fill value: MATLAB handles the others itself.
- 2026-12-27 Found on the way and fixed: the bulk copy stopped on lists of fewer than 5 entries; the zip reader left its temporary folder behind; no warning when points got no elevation.
- 2026-12-27 W007, W008: README and data notes rewritten (review: T001); three headers corrected. The README picture went from 55 MB to 0.9 MB (Q003).
- 2026-12-27 First setup session: CLAUDE.md filled in from the code, records filled in (skill bc-setup, broadcast BC011).
- 2026-12-27 Project set up from Claude_BrennanStarterKit (core, matlab).
