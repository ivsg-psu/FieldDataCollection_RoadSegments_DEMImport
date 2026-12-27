# Change list: DEMImport to IVSG template v1.10

*What has to change to bring this repo to the current template (v1.10, release Templates_2026_12_24b) and to prepare it for a release. Work item W014.*

**Status:** PROPOSED, 2026-12-27 04:47, drafted by Claude from a read-only comparison. Nothing on this list has been changed yet. Skill `repo-migration` asks for the repo owner's approval before the first write (Q010).

## Review now
- Q010: is this list approved? The parts to judge are the three demos (section 3) and C17, which removes files.

## 1. Where the repo stands
- The demo script has the 2025 installer style: no bootstrap block, no template lines in any file, one long script in place of a menu of demos.
- `dependencies.json` exists (DebugTools, PlotRoad, GPSClass), but the demo has its own list and does not read it.
- No GitHub release was found in the local history, so there are no released versions to note.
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
| C17 | Images/, Documents/, repo root | The Laps pictures, slides and checklist, `tempXML.xml`, `tempDownloadOfDEM.zip.html`: the same files as Q009. Also `Images/fcn_DEMImport_ImportDEMsFromPAMAP.png`, which the new README no longer shows | Images keeps only pictures in use | **Waits** |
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
Not ready. Sean, on another repo (2026-12-27, 4:45 AM; relayed by the Kit): "No releases of repos that have known issues". Known and open:
- W004: the fix for tile 32001260PAS_dem was tried only on an imitation of it (waits on Q008).
- W013: fcn_DEMImport_scrapePASDA has no test that runs it.
- T001: Sean's review of the README. Q009: the leftover files.
- The release check, which runs every test script, passes only with the PASDA files present.

## Tests for the user
- None yet. The first demo gets one when it is built.

## Open questions
- Q009 (leftover files) and Q010 (this list): full text in `Documents/Claude/work_queue.md`, "Waiting on the user".

## Change log
- 2026-12-27 04:47, Claude: first version, after the Kit's request of 4:46 AM.
