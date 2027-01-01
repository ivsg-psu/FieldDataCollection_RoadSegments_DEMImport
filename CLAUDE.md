# DEMImport   (project code DEM)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-27. Fill in every <...>; delete sections that don't apply. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: ⛰️ DEMImport**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: ⛰️ DEMImport·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: Sean Brennan, 2026-12-27)

## Git
- GitHub: ivsg-psu/FieldDataCollection_RoadSegments_DEMImport
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) `LargeData/` is backed up by the repo owner, by hand, on Penn State OneDrive and a 6 TB drive at home (D002; `LargeData/README_rclone_locations.txt`); Claude reminds them after major data changes and weekly.

## Purpose
MATLAB library that downloads Digital Elevation Maps (DEMs) of Pennsylvania from the PASDA website and gives the ground elevation at latitude/longitude points, since vehicle GPS data often lacks usable altitude (from README.md "About The Project"). Main entry point: `fcn_DEMImport_queryElevations`, which picks the tiles that hold the points, reads them and merges the results. For whom: anyone in the group (goals G1 and G2 in `work_queue.md`; Q001 A, D002).

State: released on GitHub; the latest release is `DEMImport_2027_01_01`, after two in April 2026. Follows the IVSG template release named in the header of `script_demo_DEMImport.m`. Open bugs: `work_queue.md`.

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_DEMImport`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_DEMImport_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
Look at Gotchas first.
- Demo: `script_demo_DEMImport` from the repo root: installs the dependencies into `Utilities/`, then opens a menu of four demos (`DemoScripts/`). Claude runs the install part only in a copy of the repo in its own work folder, with a yes from Sean (last: 2027-01-01).
- Full test suite, before a release: `fcn_DebugTools_testRepoForRelease`, switched off in the demo's section "Check if repo is ready for release". For all cases it needs the 20 files of `Data/testFiles.csv`.
- One function: `script_test_fcn_DEMImport_<name>` in `Functions/`, from the repo root, after the install part of the demo.
- Template check: skill `merge-and-release` §2; it looks at committed files only.
- The long jobs (list the PASDA website, download 9 TB, read the tiles' limits): `Documents/Documentation_DEMImport_buildingTheData.md`. Never without a yes from Sean.

## Layout (only what differs from the profile's standard)
- `Functions/DEPRECATED/`: older importers, trial scripts and the old laser-scan pictures; not tested by the suite.
- `Data/`: tile limits, the PASDA listing, PennDOT road points, sample XML files, and `demoTiles/`, a small piece of a real tile for the demos (each explained in `Data/README_DATA.md`).
- `XMLsWithProblems/`: tile XML files the limit reader could not parse, copied there by the code.
- `LargeData/` (git-ignored): downloaded files, in the same folders as on the PASDA website, from `download/` down (Sean, Q015).

## Single sources ("one list in one place")
- Which tile covers which area: `Data/latlonLimits_pamap_lidar.mat` (`LatLonLimits`, `zipPaths`, `FtLimits`), made by `fcn_DEMImport_buildLatLonLimitFiles`.
- What PASDA offers for download, with sizes: `Data/scrapeDirectoryResultPASDA.mat`, made by `fcn_DEMImport_scrapePASDA`.
- XML layouts the limit reader knows: the four numbered blocks at the start of the main code of `fcn_DEMImport_extractLatLonLimitsFromXML`.
- Demos in the menu: `demoList` in `script_demo_DEMImport.m`. What changed and when: `Documents/Documentation_DEMImport_ReleaseNotes.md`.
- Libraries to install: `dependencies.json`.   <!-- Other files point to the list instead of copying it (example: "what never goes to the student repo: README.md, 'What stays in this repo'"). -->

## Conventions for this repo
Points and elevations confirmed by Sean (Q005, D002).
- Points: [latitude longitude] in degrees; returned elevations in meters. Tiles are in feet, Pennsylvania State Plane North (EPSG 2271) or South (EPSG 2272).
- Elevations are heights above sea level, not GPS (ellipsoid) heights: the tests subtract `egm96geoid` from the GPS altitude before comparing, and accept 1 m. Point 10 of the test track is on a bridge, so the ground there is 6.5 m below the road (Sean, Q014).
- Latitude/longitude limits: [lat_low lat_high lon_low lon_high]. Feet limits: [south north west east].
- The 3D plot of a tile: meters east and north of the test track base station (40.86368573, -77.83592832), height as elevation above sea level.
- Optional inputs: by place, as in older calls, or by name (`MergeMethod='mean'`, `FigNum=5`), both through `fcn_DEMImport_pickInput`. New inputs are added by name only, never as a new place (Sean, Q023).
- `figNum` is the last input by place; -1 means fast mode, no checks, no plots; -2 in `extractLimitsFromZipFile` keeps the unzipped files and gives their folder as the third output.
- Names, inputs and results of library functions change only with a yes from Sean (D005, D006).
- MATLAB R2023a or higher, tested in R2025b. Toolboxes: Mapping; Lidar and Computer Vision only for laser scan files (from README.md "Installation").

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- Templates (`Errata_MATLAB_Templates`): the layout, the bootstrap block and the three demo helpers, which are copies: fixes go there first.
- DebugTools (`Errata_Tutorials_DebugTools`): installer and release check.
- PlotRoad (`FieldDataCollection_VisualizingFieldData_PlotRoad`): map plots, `fcn_plotRoad_plotLL`.
- GPSClass (`FieldDataCollection_GPSRelatedCodes_GPSClass`): the `GPS` class, for the 3D plot of a tile.
- PennDOTSHP: source of the PennDOT road points in `Data/`.
- Repos that use DEMImport: none found among 82 public repos; private ones were not searched (RepoCensus, 2026-12; Q006).

## Glossary
- PASDA: the Pennsylvania website the elevation data is downloaded from, pasda.psu.edu (from README.md).
- PAMAP: the statewide data set used here, collected 2006 to 2008, split into North and South (from README.md "Core Functions").
- Tile: one zip file with one elevation grid (`.tif`) and its description (`.xml`); `PAN` in the name is North, `PAS` South (from Functions/fcn_DEMImport_queryElevationsFromSingleTile.m:651-659).
- Interpolate / extrapolate: inside the grid only, or also just past its edge, for points in the tile's stated limits but outside its grid (from Functions/fcn_DEMImport_queryElevationsFromSingleTile.m:25-36).

## Gotchas
What running the code changes:
- A query looks for a tile in `LargeData/`, then in the folder that `MATLABFLAG_DEMIMPORT_SHARED_FOLDER` names, then asks before it downloads it (Q018, Q019). Under `matlab -batch` it stops instead, unless `MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS` is '1'. Claude sets that, or an answer in advance, only with a yes from Sean, for the files named.
- The repo must work without the full 20 TB data set (Sean, 2027-01-01). Real files for the tests: `Data/testFiles.csv`, explained in `Documents/Documentation_DEMImport_testFiles.md`; a case without its file says SKIPPED, so a pass without files proves less: look at the count of skipped cases.
- The XML reader adds files to the tracked `XMLsWithProblems/` when it meets an unknown kind of XML file, if MATLAB is in the repo root.
- `fcn_DEMImport_scrapePASDA` overwrites `Data/scrapeDirectoryResultPASDA.mat` when it lists the whole website.
- The installer downloads libraries into `Utilities/` and replaces its own tracked copy; that change is expected.

Other:
- In a test run with `testsuite`, a section sees no variables of other sections; a check that accepts any error can then pass for the wrong reason (B011).
- Tile `32001260PAS_dem` states wrong latitudes in its own file; the query uses the limits of the grid, and the limits file is corrected by hand.
- A tile file of 0 bytes is normal for a square not flown that year, but not for a tile that the PASDA listing gives a size (B012).
