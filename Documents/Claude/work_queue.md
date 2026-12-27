# Work queue: DEMImport   (updated 2026-12-27)
Next IDs: Q008 · S001 · W012 · D003 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) Anyone in the group can give latitude/longitude points in Pennsylvania and get correct ground elevations.** Done when: the query tests pass, with test track points within 1 m of the measured heights, and tests cover the bad tile and cells without data.
- **G2 (draft) A new user can install and run DEMImport on any computer from the README alone.** Done when: the demo runs from start to end without the `G:` drive, and the README describes this code.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **PASDA**: the Pennsylvania website the elevation files are downloaded from.
- **Tile**: one zip file with the elevation grid of one square of land.
- **Limits file**: `Data/latlonLimits_pamap_lidar.mat`, the list of which tile covers which area.
- **Fast mode**: calling a function with figure number -1: no checks, no plots.

## Priorities
*As of: 2026-12-27 04:17*
*One card per topic, its open W- and T-items inside, ranked in the user's order (#1 first); 7 cards or fewer recommended. Only this repo's own work. Fields and rules: skill session-handoff, cards.md.*

### #1 Elevation queries give correct answers, or say plainly that they cannot
*Reading the code on 2026-12-27 turned up three places where a query may return a wrong value, or none, without a message. None is confirmed by a run yet.*
- **Status:** Now
- **Goal:** G1
- **What:** Settle each suspected error with a small test, then fix the ones that are real.
- **Why:** A wrong or missing elevation gives no error, so it would pass unnoticed into road data.
- **How:** One small test per item, before any fix.
- **Then:** Claude fixes the confirmed ones; Sean merges.
- **Next by:** Claude
- **Next:** Write the W003 test: the same query in normal and fast mode with 'mean', compare the results.
- **Sean's part:** Light: review the fixes, about 10 min
- **Duration:** Claude 45 min, Sean 10 min
- **Can start:** now
- **As of:** 2026-12-27 04:17
- **W-items:**
  - W003 (Claude, now): fcn_DEMImport_queryElevations uses its optional inputs in every mode; notes below
  - W004 (Claude, now): points in tile 32001260PAS_dem get their elevations; notes below
  - W005 (Claude, now): grid cells marked "no data" return NaN, not a number; notes below
  - W011 (Claude, now): the open TO-DO list in script_demo_DEMImport.m:225-255 is sorted; next: check which entries are already done

### #2 The demo and the tests run from start to end on any computer
*By reading, the demo stops at line 446 and several tests need a drive that only one computer has. Nothing was run.*
- **Status:** Now
- **Goal:** G2
- **What:** Repair the demo, take the fixed drive paths out of functions and tests, and make the library lists agree.
- **Why:** Without a demo and tests that run, no fix here can be checked.
- **How:** Demo first, then paths, then tests that cannot run or check nothing.
- **Then:** Claude runs the full test suite once; Sean reviews.
- **Next by:** Claude
- **Next:** Confirm W002 with `which fcn_DEMImport_importZipFromURL`, then repair line 446 of the demo.
- **Sean's part:** Light: answer where the tiles are kept (Q007), 1 min
- **Duration:** Claude 1 h, Sean 1 min
- **Can start:** now
- **As of:** 2026-12-27 04:17
- **W-items:**
  - W001 (Claude, now): the demo runs to its end; notes below
  - W002 (Claude, now): the download function's file name and its calls use the same capital letters; notes below
  - W006 (Claude, now): tests run without the `G:` drive and check results; notes below; the choice of folder is Q007
  - W010 (Claude, now): dependencies.json and the demo's install list name the same libraries; notes below

### #3 The README and headers describe this code
*Most of the README still describes the Laps library this repo was started from.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Rewrite the README parts about Laps, correct function headers, and clear leftover files.
- **Why:** A new user following the README looks for a demo script that does not exist.
- **Next by:** Sean
- **Next:** Answer Q004 (may Claude rewrite the README?)
- **Sean's part:** Light: one answer, then review the new README, 10 min
- **Duration:** Claude 30 min, Sean 10 min
- **Can start:** when Q004 is answered
- **Waits on:** Sean's answer to Q004
- **As of:** 2026-12-27 04:17
- **W-items:**
  - W007 (Claude, waiting): the README describes DEMImport; notes below. Resumes when: Q004 is answered
  - W008 (Claude, now): function headers match what the functions return; notes below
  - W009 (Claude, waiting): leftover files are out of the repo; notes below. Resumes when: Q003 is answered

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to. Put to Sean by the Kit, not in this repo's chat.*
- **Q001**: Are the two draft goals for DEMImport right: (G1) correct elevations for any Pennsylvania points, (G2) a new user can install and run it from the README? (A) Yes, both. (B) Only G1: it is a tool for Sean's own group. (C) Other: Sean says what it is for. Please add who uses it.
- **Q002**: Where is `LargeData/` of DEMImport (the downloaded elevation files) backed up? A note in that folder, dated 2026-12-04, names two copies: Penn State OneDrive and a 6 TB drive at home. (A) Both, as the note says. (B) OneDrive only. (C) Somewhere else. (D) No backup needed: the files can be downloaded again.
- **Q003**: Two committed files in DEMImport are over the 20 MB limit: `Images/testTrackDEM_Intensity.png` (55 MB, the README's top picture) and `Data/scrapeDirectoryResultPASDA.mat` (23 MB, the PASDA listing the demo loads). (A) Replace the picture with a small one, and approve an exception for the .mat file. (B) Approve an exception for both. (C) Replace the picture and move the .mat file to `LargeData/`; the demo then needs another way to get it.
- **Q004**: May Claude rewrite the README of DEMImport? Its introduction is right, but the install steps, function list, usage and "Definition of Endpoints" describe the Laps library. (A) Yes, rewrite the Laps parts in the same layout, for Sean to review. (B) Only fix the wrong script name and links. (C) No, leave it.
- **Q005**: Are these the conventions of DEMImport, as the code has them: points as [latitude longitude] in degrees, elevations in meters above sea level (not GPS height), tile limits in feet as [south north west east], plots in East-North-Up meters around the test track base station? (A) Yes, all. (B) Yes, but the feet limits should be [west east south north], as the headers say. (C) Other: Sean says which differ.
- **Q006**: Which repos use DEMImport's functions or results? The code shows only where data comes from (PennDOTSHP). (A) None yet. (B) PennDOTSHP uses the elevations. (C) Others: Sean names them.
- **Q007**: Where should DEMImport look for downloaded elevation files? Now `G:\GitHubMirror\...` is written into functions and tests, and fits one computer. (A) The repo's own `LargeData/` by default, with the folder as an input for a big drive. (B) One setting per computer, read by all functions. (C) Keep `G:`.

### Tests to run
*T-step ranges and the design file they are in.*
- none

## Bugs (open)
*Full B-items are kept here until closed (skill debugging). Suspected bugs are W-items until a test shows them.*
- none

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- none

## Item notes
*Longer records of cards, by ID, when a card would grow too long. All from reading on 2026-12-27; nothing was run.*
- **W001**: script_demo_DEMImport.m:446 calls `fcn_DEMImport_importZipFromURL.m(...)`; the `.m` makes the call fail. It also passes 3 inputs, so the figure number lands in `expectedBytes`. Later stops: `flag_loadDataFilesWhenPossible` (line 645) and `flag_exportFigures` (line 788) are never set; lines 673 and 680 use folders of one computer, line 680 a temporary one.
- **W002** (suspected): the file is `fcn_DEMImport_ImportZipFromURL.m`, but fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive.m:215, the demo and its test call `fcn_DEMImport_importZipFromURL`. MATLAB matches capitals exactly. The revision history says it was renamed (demo lines 120-121); git may have missed a change of capitals only. Test: `which fcn_DEMImport_importZipFromURL` returns a file or not.
- **W003** (suspected): fcn_DEMImport_queryElevations.m:163 and 173 read `mergeMethod` and `localRootFolder` only when not in fast mode, so with -1 it silently uses 'first' and downloads into the current folder's `LargeData`. The same lines test for 4 inputs but read inputs 5 and 6, so calls with 4 or 5 inputs should stop with an index error. The same fast-mode error was fixed in queryElevationsFromMatchedTiles on 2026-04-16. Test: call with 4 inputs; then compare -1 and [] with 'mean' on points in two tiles.
- **W004** (suspected): the wrong limits of tile 32001260PAS_dem are corrected only in the limits file (demo lines 496-497). fcn_DEMImport_queryElevationsFromSingleTile.m:214 reads the limits again from the zip, and lines 321-326 use them to accept points, so good points are dropped and come back NaN. Its test has the two checks that would show this commented out (script_test_fcn_DEMImport_queryElevationsFromSingleTile.m:453-457). Test: turn those checks on.
- **W005** (suspected): fcn_DEMImport_queryElevationsFromSingleTile.m:253 asks `isfield(Rmap,'MissingDataIndicator')`, but Rmap is an object, not a struct, so the answer is always false and "no data" cells keep their fill value. Test: a small grid with a fill value, or a tile at the state border.
- **W006**: `G:\GitHubMirror\...` is fixed in fcn_DEMImport_ImportZipFromURL.m:170 and fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive.m:214, and used by active cases in the tests of queryElevations (187, 272, 708), queryElevationsFromSingleTile (233, 428), queryElevationsFromMatchedTiles (243) and ensureLocalZipFromPASDAPath (101). script_test_fcn_DEMImport_queryElevations.m:465-484 also needs `LargeData/PennDOT_Subsegments_ECEF.mat`, not on this computer. The tests of scrapePASDA, bulkCopy, buildLatLonLimitFiles and extractLatLonLimitsFromLASPRJ call nothing: their function calls are switched off or commented out.
- **W007**: the README names `script_demo_Laps` (lines 93-94, 197; the file is `script_demo_DEMImport`), documents `fcn_Laps_plotLapsXY` (133), and has a Laps section "Definition of Endpoints" (208-238). Its one DEM function, `fcn_DEMImport_ImportDEMsFromPAMAP` (148), is in `Functions/DEPRECATED/`. Its links (20) go to PointToPointAssociation. It gives PAMAP as about 2 TB; the demo says 9 TB. `Data/README_DATA.md` is an unfilled template.
- **W008**: feet limits come back as [south north west east], but the headers of extractLatLonLimitsFromXML (25-26), extractLatLonLimitsFromLASPRJ (28-29) and buildLatLonLimitFiles (39-40) say [west east south north]; the tests expect what the code returns. The header of bulkCopyPASDAListingsToLocalDrive (7) shows the inputs of another function.
- **W009**: tracked leftovers: `tempXML.xml`, the empty `tempDownloadOfDEM.zip.html`, Laps pictures in `Images/`, `Documents/LapsLibrary.pptx` and a release checklist of another repo; `XMLsWithProblems/` holds the same tiles two or three times. The two files over 20 MB are Q003.
- **W010**: dependencies.json lists DebugTools and PlotRoad; the demo installs PathClassLibrary, GetUserInputPath, PlotRoad and GPSClass (lines 287-301). The code calls DebugTools, PlotRoad and GPSClass; no call to the other two was found.

## Finished (newest first)
- 2026-12-27 First setup session: CLAUDE.md filled in from the code, records filled in (skill bc-setup, broadcast BC011).
- 2026-12-27 Project set up from Claude_BrennanStarterKit (core, matlab).
