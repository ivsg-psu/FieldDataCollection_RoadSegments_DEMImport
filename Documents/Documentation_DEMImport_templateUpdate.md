# Change list: DEMImport to the IVSG template (v1.10, then v1.11)

*What had to change to bring this repo to the current template and to prepare it for a release. Work items W014 (v1.10) and W016 (v1.11). Sections 1 to 4 are the list for v1.10; section 6 is v1.11.*

**Status:** v1.10 BUILT, 2026-12-27 (Kit Q392 A; D005). v1.11 BUILT, 2026-12-31 (Kit Q433; D006). C17 done 2027-01-01 (Q009 A).

## Review now
- Nothing waiting. This list is finished.

What came out differently from the list:
- C9: DebugTools stays in `dependencies.json`. Two calls in a switched-off part of one test still use it, and the release check needs it.
- C12: 24 checks were changed. The other 10 of the 34 counted were in commented-out code, now removed, or in `DEPRECATED/`.
- C14: version lines are in the main demo, the demo scripts and the copied helpers. The older functions carry it since 2027-01-01 (section 6).
- C16: the README's picture keeps its name, `testTrackDEM_Intensity.png`, which says what it shows.

## 1. Where the repo stands
- The demo script has the 2025 installer style: no bootstrap block, no template lines in any file, one long script in place of a menu of demos.
- `dependencies.json` exists (DebugTools, PlotRoad, GPSClass), but the demo has its own list and does not read it.
- Two GitHub releases, of 2026-04-11 and 2026-04-22. (First written here as "none": only the local history had been looked at. Corrected 2027-01-01.)
- Already in order: `.gitignore` has `Utilities/`, `LargeData/` and `~$*`; no code zips; every function has a test script; the debug flags carry the repo's name; no file over 20 MB except the approved one.

## 2. Changes
Strength: MUST and SHOULD as in skill `matlab-ivsg-style`. "Waits" = waits for Sean, since it removes files.

| No. | File | What | Why | Strength |
|---|---|---|---|---|
| C1 | script_demo_DEMImport.m | New layout: start folder line, "Settings for this repo", "Settings for installed libraries", the menu, the bootstrap block v1.8 word for word. The demo's own library list goes; `dependencies.json` is read instead | template v1.0 to v1.8 | MUST |
| C2 | script_demo_DEMImport.m | Header lines: `IVSG template: main demo v1.9`, `IVSG template release: v1.10`. The setting that allows downloads stays, in an EDIT HERE section | template v1.3 | MUST |
| C3 | Installer/fcn_DebugTools_autoInstallRepos.m | Copy of the file in the Templates repo | template v1.9 | MUST |
| C4 | Functions/ | Add fcn_DEMImport_demoPanels, fcn_DEMImport_demoMenu, fcn_DEMImport_demoIcon, with their test scripts, copied from Templates and renamed | template v1.6 to v1.10 | MUST |
| C5 | DemoScripts/ | Three demos as panels, see section 3 | template v1.6 | MUST |
| C6 | Documents/, Images/ | One explanation file per demo, each with one picture of its last panel | template v1.6 | MUST |
| C7 | .gitignore | Add `Data/answersSoFar_*.mat` | template v1.4 | MUST |
| C8 | 7 functions | Replace the calls to fcn_DebugTools_checkInputsToFunctions with MATLAB's own checks; the same wrong inputs must still be rejected | template v1.6, v1.8 | SHOULD |
| C9 | 2 functions, 5 test scripts | Replace fcn_DebugTools_number2string, printTimeStringFromSeconds and makeDirectory with MATLAB's own functions. Two calls in switched-off test code decide whether DebugTools stays in `dependencies.json` | template v1.8 | SHOULD |
| C10 | plotLatLonLimits, extractLatLonLimitsFromXML, extractLatLonLimitsFromLASPRJ, buildLatLonLimitFiles | `set` and `get` name their axes or figure, never `gca` or `gcf` | MUST 11 | MUST |
| C11 | queryElevationsFromSingleTile, assignTilesToQueryPoints | Plotting calls name their axes | MUST 11, old code | SHOULD |
| C12 | 11 test scripts | "Make sure plot opened up" looks in the case's own figure: 34 checks with `gcf` can fail by chance in hidden runs | template v1.4 | MUST |
| C13 | test scripts of scrapePASDA, bulkCopy, buildLatLonLimitFiles, extractLatLonLimitsFromLASPRJ, extractLatLonLimitsFromXML and others | Take out commented-out checks of the Laps library | they test nothing | SHOULD |
| C14 | files brought to the template's layout | Template version line in each such file | template v1.3 | SHOULD |
| C15 | README.md | Dependencies, the menu, the DemoScripts folder; a "Release notes" section and a "Making a release" pointer. Its own layout stays | KIT-D050 | MUST |
| C16 | Images/README_IMAGES.md | New; pictures named after their use, for example `README_testTrack.png` for the README's picture | template v1.4, v1.6 | MUST |
| C17 | Images/, Documents/, repo root | The Laps pictures, slides and checklist, `tempXML.xml`, `tempDownloadOfDEM.zip.html`: the same files as Q009. Also `Images/fcn_DEMImport_ImportDEMsFromPAMAP.png`, which the new README no longer shows | Images keeps only pictures in use | Done 2027-01-01, except the picture named last, which was not in Q009 |
| C18 | script_demo_DEMImport.m | Revision history: at release time, the full notes are cut into the README | "Making a release" | MUST |

No function, input or result changes its name or meaning on this list. The XML reader still writes `tempXML.xml` in the current folder; writing it to the temporary folder is part of C17.

## 3. The demos
Each plays as panels: goal, setup, steps, summary. No dotted lines, and a unit on every number (from the Kit's message; the template's text does not say this).

| Demo | Shows | Comes from |
|---|---|---|
| queryElevation | the elevation, in meters, at points on the Penn State test track, compared with the measured heights | case 10007 |
| findTiles | from 13,931 tiles in the list to the one that holds a point: by name, by area, by point | cases 10005 and 10006 |
| tileEdge | a point at the edge of a tile: "interpolate" gives no value, "extrapolate" gives one | test cases 20002 and 20003 |

- **Data:** the demos must run without a download. Claude's proposal: a cut of the real test track tile, small enough for `Data/`, made from the copy already on this computer.
- **Taken out of the main demo:** the three long jobs (scrape, bulk copy, rebuild the limits), which are switched off there today. Their commands go into a document, `Documents/Documentation_DEMImport_buildingTheData.md`.
- **The test track picture from laser scans** (the last third of today's demo) needs four LAS files that are not in the repo. It becomes a script of its own in DemoScripts, outside the menu, so nothing is lost.

## 4. Plan: the order, and what is checked after each step
1. C10, C8, C9: functions, each with its test script.
2. C4, then C12 and C13: test scripts, run hidden, no downloads.
3. C1, C2, C3, C7: the main demo, run hidden in a sandbox with the menu's answers given in advance. The bootstrap block is compared with the Templates copy.
4. C5, C6: one demo from start to end first, shown to Sean, then the other two.
5. C15, C16, C14; C17 when Sean has answered.

## 5. Before a release
Done on 2027-01-01, for the release `DEMImport_2027_01_01`: no known bug is open; the release check passed on the final code (434 of 434 sections); a clean install from an empty folder works; the calls of the last release give the same results, except where a bug was fixed; Sean tried the demos, the functions, the README and the inputs by name by hand (T001 to T004, T006).

## 6. From v1.10 to v1.11 (2026-12-31, W016)
- **Demos:** the three demos already had solid lines only, and a unit on every axis and number, so only their version line changed.
- **The laser-scan script** was not in the template's form (no panels, not in the menu) and could not run without files that are not here. The new demo laserScan replaces it, with a small made-up scan that it names as made up; the old script is in `Functions/DEPRECATED/`.
- **Functions and test scripts:** section titles, names and ends of inner functions, TO-DO sections, one use of each figure number, "Execution time [ms]". The v1.10 pass had missed these; the kit's template check, new since then, finds them.
- **Helpers:** fcn_DEMImport_demoPanels and the three helpers' test scripts copied again from Templates_2026_12_28.
- **Revision notes** of the main demo moved to `Documents/Documentation_DEMImport_ReleaseNotes.md`, word for word (C18).
- **Older functions:** since 2027-01-01 they take optional inputs by name too, and carry the "function v1.2" line (Q026). Older calls still work.

## Tests for the user
T001 to T004, and T006, were answered by Sean on 2027-01-01 (Change log). Step 3 of T004, the second computer, is future work (README.md). Kept for reference:
- **T006: are inputs by name easy to use?** (2 min; new since your hand tests, Q026)
  1. Run `script_demo_DEMImport` once and close its menu, so that the new files are in use. Then type:
     ```matlab
     root = fullfile(pwd,'Data','demoTiles');
     tile = {'\download\DEM\North\testTrackPAN_dem.zip'};
     limits = fcn_DEMImport_extractLimitsFromZipFile(fullfile(root,tile{1}));
     fcn_DEMImport_queryElevations([40.8623 -77.8365], limits, tile, LocalRootFolder=root, FigNum=5)
     ```
     Judge: is the call easy to read, and is the map what you expect?
  2. Type the last line again with a typing error: `LocalRotFolder=root`. Judge: does the error tell you what to fix?
- **T004: are the changes after your hand tests right?** (about 5 min)
  1. Run `script_demo_DEMImport` and choose demo 4. Judge: does the test track look right, and is each panel clear?
  2. Type the lines below. The point is in Harrisburg; its tile is not on your computer, so MATLAB should name it and ask Y/N. Judge: is the question clear? Answer N, then look at the result: is it clear why it is NaN?
     ```matlab
     load(fullfile('Data','latlonLimits_pamap_lidar.mat'),'LatLonLimits','zipPaths');
     elevation = fcn_DEMImport_queryElevations([40.2644 -76.8837], LatLonLimits, zipPaths)
     ```
  3. After copying the staged folder to the team's shared folder, on a second computer: does `fcn_DEMImport_checkTestFiles('<path of the shared folder>')` say 20 of 20?

The earlier tests, kept for reference:
- **T002: do the demos teach well?** (about 7 min) Claude checked that they run, end on the last panel and print nothing; the look and the pace need a person.
  1. In MATLAB, in the repo's root folder, run `script_demo_DEMImport`. At the first run it may download newer releases of the libraries.
  2. Press Enter in the menu for each of the four demos.
  3. Judge: is the pace right (4 s per panel)? Is each panel clear at a glance? Is anything in the pictures too small or covered?
- **T003: do the functions work well in your hands?** (about 5 min) No download is needed; the small demo tile is used. After T002, type:
  ```matlab
  load(fullfile('Data','latlonLimits_pamap_lidar.mat'),'LatLonLimits','zipPaths');
  root = fullfile(pwd,'Data','demoTiles');
  z = {'\download\DEM\North\testTrackPAN_dem.zip'};
  limits = fcn_DEMImport_extractLimitsFromZipFile(fullfile(root,z{1}), 11)
  elevation = fcn_DEMImport_queryElevations([40.8623 -77.8365], limits, z, {'\DEM\'}, 'first', root, 12)
  elevation = fcn_DEMImport_queryElevationsFromSingleTile(fullfile(root,z{1}), [40.8623 -77.8365], 'extrapolate', 13)
  elevation = fcn_DEMImport_queryElevations([40.8623 -77.8365], LatLonLimits, zipPaths)
  ```
  Judge: are figures 11, 12 and 13 useful, and is it clear what they show? (12 is new, 13 is redrawn.) The last line stops on purpose if the full tile is not in `LargeData`: does its message tell you what to do?

## Open questions
- None.

## Change log
- 2026-12-27 04:47, Claude: first version, after the Kit's request of 4:46 AM.
- 2026-12-27 about 05:00, Sean Brennan (Kit Q392 A, relayed by the Kit): template work approved for five repos, this one among them, without a yes for each list. Q010 is closed by this. Names, inputs and results of library functions stay.
- 2026-12-27, Claude: C1 to C16 built and tested, hidden. The demo tile is a cut of 800 by 800 cells, 1.1 MB, and gives the same elevations as the full tile at all 12 test track points.
- 2026-12-31, Claude: section 6 (v1.11), T002 for four demos, T003 added.
- 2027-01-01, Sean Brennan: Q009 A, the leftover files may go. Claude: C17 done; bugs closed; T003 with the new plot.
- 2027-01-01, Sean Brennan: T001 "looks good"; T002 "Demos look good, but if possible, Sean would like to see a real location used for Demo 4, in particular, the test track."; T003: the last command failed with a red error (B013), and the base station in figure 13 is the right one. Claude: demo 4 at the test track, the question before a download, T004.
- 2027-01-01, Sean Brennan: T004: demo 4 "looks clear"; why the result is NaN is "very clear"; the second computer is for later (T005).
- 2027-01-01, Sean Brennan: T006: the call by name and the error for a misspelled name, "both are clear".
