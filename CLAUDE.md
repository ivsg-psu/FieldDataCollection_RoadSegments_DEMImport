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
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) `LargeData/` is backed up by the repo owner, by hand: waiting on Sean (Q002; the git-ignored `LargeData/README_rclone_locations.txt` names two copies, dated 2026-12-04); Claude reminds them after major data changes and weekly.

## Purpose
MATLAB library that downloads Digital Elevation Maps (DEMs) of Pennsylvania from the PASDA website and gives the ground elevation at latitude/longitude points, since vehicle GPS data often lacks usable altitude (from README.md "About The Project"; script_demo_DEMImport.m:15-17). Main entry point: `fcn_DEMImport_queryElevations`, which picks the tiles that hold the points, downloads the missing ones and merges the results (from Functions/fcn_DEMImport_queryElevations.m:203-291). For whom: waiting on Sean (Q001).

State: in development, "alpha testing" (from README.md "Major release versions"). By reading, the demo stops at line 446 (W001).

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_DEMImport`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_DEMImport_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
Read, not run (2026-12-27). Look at Gotchas first: running these downloads files and writes in the repo.
- Demo: `script_demo_DEMImport` from the repo root; it also installs the dependencies into `Utilities/` (from script_demo_DEMImport.m:258-337). Stops at line 446 (W001).
- Full test suite: `fcn_DebugTools_testRepoForRelease('_DEMImport_', 999999)`, switched off in the demo (from script_demo_DEMImport.m:363-368). It runs every `script_test_fcn_*` in `Functions/`; several need the `G:` drive (W006).
- One function: `script_test_fcn_DEMImport_<name>` in `Functions/`, from the repo root, after the install part of the demo (from README.md "Examples").
- Rebuild the tile limits: `fcn_DEMImport_buildLatLonLimitFiles`, 8 to 12 hours, needs the downloaded tiles (from script_demo_DEMImport.m:448-502).
- Rebuild the PASDA listing: `fcn_DEMImport_scrapePASDA`, 30 minutes or more; it waits for a key press, so it cannot run in a batch (from Functions/fcn_DEMImport_scrapePASDA.m:167-168).

## Layout (only what differs from the profile's standard)
- `Functions/DEPRECATED/`: older importers and trial scripts; not tested by the suite (from the file list; the suite lists `Functions/*.*` only).
- `Data/`: tile limits, the PASDA listing, PennDOT road points, sample XML files in `XMLexamples/` (from the file list and script_demo_DEMImport.m:396, 465, 643).
- `XMLsWithProblems/`: tile XML files the limit reader could not parse, copied there by the code (from Functions/fcn_DEMImport_extractLatLonLimitsFromXML.m:276-287).
- `TempExtract/` (git-ignored): the last tile unzipped; deleted and remade on every query (from Functions/fcn_DEMImport_extractLimitsFromZipFile.m:180-187).
- `LargeData/` (git-ignored): downloaded tiles, mirroring PASDA's `download/` tree (from Functions/fcn_DEMImport_ensureLocalZipFromPASDAPath.m:161-167).

## Single sources ("one list in one place")
- Which tile covers which area: `Data/latlonLimits_pamap_lidar.mat` (`LatLonLimits`, `zipPaths`, `FtLimits`), made by `fcn_DEMImport_buildLatLonLimitFiles` (from script_demo_DEMImport.m:465-500).
- What PASDA offers for download: `Data/scrapeDirectoryResultPASDA.mat`, made by `fcn_DEMImport_scrapePASDA` (from Functions/fcn_DEMImport_scrapePASDA.m:257-258).
- XML layouts the limit reader knows: the four numbered blocks in Functions/fcn_DEMImport_extractLatLonLimitsFromXML.m:162-196.
- Libraries to install: script_demo_DEMImport.m:284-301; `dependencies.json` is a second, different list (W010).   <!-- Other files point to the list instead of copying it (example: "what never goes to the student repo: README.md, 'What stays in this repo'"). -->

## Conventions for this repo
Stated in the code; Sean's confirmation is Q005.
- Points: [latitude longitude] in degrees; returned elevations in meters. Tiles are in feet, Pennsylvania State Plane North (EPSG 2271) or South (EPSG 2272) (from Functions/fcn_DEMImport_queryElevationsFromSingleTile.m:21, 44, 317, 624-634).
- Elevations are heights above sea level, not GPS (ellipsoid) heights: the tests subtract `egm96geoid` from the GPS altitude before comparing, and accept 1 m (from Functions/script_test_fcn_DEMImport_queryElevationsFromSingleTile.m:87-89, 120).
- Latitude/longitude limits: [lat_low lat_high lon_low lon_high] (from Functions/fcn_DEMImport_buildLatLonLimitFiles.m:33-34).
- Feet limits: the code returns [south north west east]; three headers say [west east south north] (W008) (from Functions/fcn_DEMImport_extractLatLonLimitsFromXML.m:466-469, 533).
- Plots: East-North-Up in meters around the test track base station, 40.86368573, -77.83592832, 344.189 m (from script_demo_DEMImport.m:350-352).
- `figNum` is the last input; -1 means fast mode, no checks, no plots; -2 in `extractLimitsFromZipFile` keeps the unzipped files (from Functions/fcn_DEMImport_extractLimitsFromZipFile.m:14-18).
- MATLAB: the README's "2020b or higher" is too old for the demo, which uses `omitmissing` (R2023a, from memory) (from script_demo_DEMImport.m:826). Toolboxes: Mapping, Lidar, Computer Vision (UNCONFIRMED, inferred from the functions called).

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- DebugTools (`Errata_Tutorials_DebugTools`): installer, input checks, test runner (from script_demo_DEMImport.m:280-329, 367).
- PlotRoad (`FieldDataCollection_VisualizingFieldData_PlotRoad`): map plots, `fcn_plotRoad_plotLL` (from Functions/fcn_DEMImport_plotLatLonLimits.m:194).
- GPSClass (`FieldDataCollection_GPSRelatedCodes_GPSClass`): the `GPS` class, for the 3D plot of a tile (from Functions/fcn_DEMImport_queryElevationsFromSingleTile.m:488).
- PathClassLibrary and GetUserInputPath: installed by the demo, but no call found in `Functions/` or the demo (from script_demo_DEMImport.m:288, 292).
- PennDOTSHP: source of the PennDOT road points in `Data/` (from script_demo_DEMImport.m:648).
- Which repos use DEMImport: waiting on Sean (Q006).

## Glossary
- PASDA: the Pennsylvania website the elevation data is downloaded from, pasda.psu.edu (from README.md).
- PAMAP: the statewide data set used here, collected 2006 to 2008, split into North and South (from README.md "Core Functions").
- Tile: one zip file with one elevation grid (`.tif`) and its description (`.xml`); `PAN` in the name is North, `PAS` South (from Functions/fcn_DEMImport_queryElevationsFromSingleTile.m:651-659).
- Interpolate / extrapolate: inside the grid only, or also just past its edge, for points in the tile's stated limits but outside its grid (from Functions/fcn_DEMImport_queryElevationsFromSingleTile.m:25-36).

## Gotchas
What running the code changes (all from reading):
- Any elevation query deletes and remakes `TempExtract/` in the current folder, so two queries must never run at once from one folder (Functions/fcn_DEMImport_extractLimitsFromZipFile.m:181-187).
- A query downloads each missing tile into `LargeData/` without asking (Functions/fcn_DEMImport_ensureLocalZipFromPASDAPath.m:196); the tests download too (Functions/script_test_fcn_DEMImport_queryElevationsFromSingleTile.m:63).
- The XML reader overwrites the tracked `tempXML.xml` for one-line XML files (Functions/fcn_DEMImport_extractLatLonLimitsFromXML.m:219-220) and adds files to the tracked `XMLsWithProblems/` (line 284).
- `fcn_DEMImport_importZipFromURL` writes `tempDownloadOfDEM.zip` in the current folder, then moves it to a `G:` path (Functions/fcn_DEMImport_ImportZipFromURL.m:170, 242-257).
- `fcn_DEMImport_scrapePASDA` overwrites `Data/scrapeDirectoryResultPASDA.mat` (its line 258).
- The demo remakes `Data/latlonLimits_pamap_lidar.mat` if that file is missing, an 8-hour run with no switch (script_demo_DEMImport.m:480-501).
- The installer downloads libraries into `Utilities/` and replaces its own tracked copy (Installer/fcn_DebugTools_autoInstallRepos.m:430, 782); that change is expected.
- The bulk download is 9 TB; its on/off switches (`if 1==0`) stay off unless Sean says so (script_demo_DEMImport.m:413-434).

Other:
- `G:\GitHubMirror\...` paths are written into functions and tests; they fit one computer (W006, Q007).
- Tile `32001260PAS_dem` has wrong latitude limits at the source; only the limits file is corrected (script_demo_DEMImport.m:496-497; W004).
