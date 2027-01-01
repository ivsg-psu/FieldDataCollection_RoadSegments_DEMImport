# Release notes: DEMImport

*What changed in this repo, newest first. The main demo, `script_demo_DEMImport.m`, keeps one line for each change; the full notes are here. They were moved here from that script, word for word, on 2026-12-31.*

**Releases on GitHub:** `DEMImport_2027_01_01`, `DEMImport_v2025_04_22` (published on 2026-04-22; the year in its name is a typing error) and `DEMImport_2026_04_11`. Each has a heading below, above the changes it holds.

## DEMImport_2027_01_01

In short, for users of the release before it:

- **Calls still work.** Ten typical calls were compared on real tiles with the release before: eight give the same results, two differ because of fixed bugs (`fcn_DEMImport_queryElevations` ignored the tile folder in fast mode; `fcn_DEMImport_plotLatLonLimits` gave back 0, not the handle of its plot).
- **Downloads need a yes.** A query that needs a missing tile names it and asks. With no one at the keyboard it stops, unless downloads are allowed by a setting.
- **What may break:** `fcn_DEMImport_importZipFromURL` is now written with a small "i" in the file name too; the default folder for tiles is `LargeData` in the repo, not one computer's drive; with merge method 'first', the table of raw elevations can have gaps (NaN); a figure number of -2 in `fcn_DEMImport_extractLimitsFromZipFile` keeps the unzipped files in a temporary folder, given as the third output, not in `TempExtract`.
- **Old code warns.** Each file in `Functions/DEPRECATED` names what to use instead when it runs.
- **Known limit:** on a bridge, the result is the ground below it. What else is left out on purpose: README.md, "Future work".

### 2027-01-01: Old code warns; README describes every function

By Sean Brennan, drafted with Claude.

```text
- In all files of Functions/DEPRECATED
  % * Each warns that it is deprecated, and names what to use instead
  % * The code that downloads files stops unless downloads are allowed;
  %   % before, two functions started to download the whole data set unasked
- In README.md
  % * Describes every function, and the purpose of each demo
- In script_test_fcn_DEMImport_queryElevations
  % * Two cases check the above
```

### 2027-01-01: Optional inputs by name, in all functions

By Sean Brennan, drafted with Claude.

```text
- In the 15 older functions
  % * Optional inputs can be given by name, for example MergeMethod='mean'.
  %   % Older calls still work, with the same results
  % * Removed the commented-out input checks of DebugTools
- In fcn_DEMImport_pickInput, and its test script
  % * New: takes an optional input from either form; an input given twice, or
  %   % a misspelled name, is an error
- In fcn_DEMImport_selectEntriesByBoundingBox
  % * Clearer names of inputs and outputs, and a help text that explains them
  % * New optional input MarginInDegrees
- In the test scripts
  % * A case for both forms of the inputs in each; three cases that tested
  %   % nothing replaced by real ones; the case for XMLsWithProblems no longer
  %   % expects a plot of files that cannot be read
```

### 2027-01-01: No full drive needed: shared folder, a question before downloads, real data in demo 4

By Sean Brennan, drafted with Claude.

```text
- In fcn_DEMImport_queryElevations and fcn_DEMImport_queryElevationsFromMatchedTiles
  % * If tiles are not on the computer, they name them and ask Y/N before
  %   % downloading; after a no, their points get no elevation (NaN). With no
  %   % one at the keyboard they stop, as before
- In fcn_DEMImport_findLocalFile, and its test script
  % * New: looks for a file in LargeData, then in the shared folder of a team
- In fcn_DEMImport_checkTestFiles, and its test script
  % * New: compares the size and SHA-256 hash of the tests' real files with the
  %   % list in Data/testFiles.csv
- In the help of the query functions, and README.md
  % * A point on a bridge gives the ground below it: a limit of the elevation
  %   % tiles, now stated (Q022)
- In the help of all functions
  % * Lists the functions that are really called
- In fcn_DEMImport_retryOnce, and its test script
  % * New: if a file cannot be read or written, waits 5 seconds and tries once
  %   % more. A large spinning drive that is asleep gives an error at the first
  %   % access. Used wherever the code first touches a data drive
- In the test scripts
  % * Cases whose real file is not on the computer say SKIPPED
- In script_demo_DEMImport_laserScan
  % * Shows the real test track, in place of a made-up scan
```

### 2027-01-01: Ten bugs fixed, checked on real PASDA files

By Sean Brennan, drafted with Claude.

```text
- In fcn_DEMImport_queryElevations and fcn_DEMImport_queryElevationsFromMatchedTiles
  % * With a figure number, the points are drawn on a map, colored by
  %   % elevation; before, nothing was drawn
  % * With merge method 'first', tiles that are not needed are not read, so
  %   % the table of raw elevations can have gaps (NaN)
- In fcn_DEMImport_queryElevationsFromSingleTile
  % * In the plot, the queried points can be seen, and heights are elevations
  %   % above sea level
  % * An empty or damaged zip file is named in the error
- In fcn_DEMImport_extractLimitsFromZipFile
  % * Each call unzips into a folder of its own, in the temporary folder, not
  %   % into TempExtract in the current folder; added it as a third output
- In fcn_DEMImport_extractLatLonLimitsFromXML
  % * A file that does not exist gives a warning and NaN, not an error about a
  %   % variable. No work file is left in the current folder
- In fcn_DEMImport_plotLatLonLimits
  % * Gives back the handle of the plot (it was always 0); no figure in fast
  %   % mode
- In fcn_DEMImport_ensureLocalZipFromPASDAPath
  % * A file of 0 bytes counts as missing
- In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
  % * Asks Y/N before a large copy; before, its code had to be edited
- In fcn_DEMImport_scrapePASDA
  % * Added optional inputs: a start address, and a file to save into. Waits
  %   % for a key only before a scan of the whole website
- In the test scripts
  % * Real files are looked for in LargeData in the same folders as on the
  %   % PASDA website. The tile 32001260PAS_dem, whose own file states wrong
  %   % limits, was tested for the first time: the limits used are right
- In script_demo_DEMImport_queryElevation
  % * Says why point 10 differs: the road is on a bridge there
- Removed: pictures, slides and a checklist of the Laps library, and two
  % temporary files
```

### 2026-12-31: Template v1.11, a fourth demo, test scripts in the template's layout

By Sean Brennan, drafted with Claude.

```text
- In DemoScripts
  % * New: laserScan, played as panels, in the menu. It uses a small made-up
  %   % scan, or the real files if they are on the computer
  % * testTrackLidar, which laserScan replaces, moved to Functions/DEPRECATED
- In all functions and test scripts
  % * Section titles, and the names and ends of inner functions, as in the
  %   % template; each figure number is used once. Names, inputs and results
  %   % of the functions have not changed
- In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
  % * Four more cases run, with a made-up file; they were commented out
- In fcn_DEMImport_ensureLocalZipFromPASDAPath
  % * Fixed bug where the error message for a wrong path was cut off before
  %   % it named the path
- In script_test_fcn_DEMImport_ensureLocalZipFromPASDAPath
  % * The invalid-path case checks for its own error; before, it passed on
  %   % any error
- In fcn_DEMImport_demoPanels, and the test scripts of the three demo helpers
  % * Copied again from the IVSG template, v1.11
- In script_demo_DEMImport
  % * The revision notes moved to this file
```

### 2026-12-27: Wrong elevations fixed, no unasked downloads, template v1.10, three demos

By Sean Brennan, drafted with Claude.

```text
- In fcn_DEMImport_downloadFile, and its test script
  % * New: the only function that downloads files. It stops, and says
  %   % what to do, unless downloads are allowed by a setting
- In fcn_DEMImport_fillSampleTile, and its test script
  % * New: makes small made-up tiles, so tests need no download
- In fcn_DEMImport_queryElevations
  % * Fixed bug where mergeMethod and localRootFolder were ignored in
  %   % fast mode, and where calls with 4 or 5 inputs stopped
  % * Added a warning if some points did not get an elevation
- In fcn_DEMImport_queryElevationsFromSingleTile
  % * Fixed bug where good points were rejected in a tile whose XML file
  %   % states wrong limits (32001260PAS_dem)
  % * Fixed bug where cells without data gave a huge negative elevation,
  %   % in tiles that do not name their fill value
- In fcn_DEMImport_importZipFromURL
  % * Renamed the file to match the capital letters used in all calls
- In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
  % * Added optional input rootOfLargeDataPath
  % * Fixed bug where lists of fewer than 5 entries stopped
- In fcn_DEMImport_extractLimitsFromZipFile
  % * Fixed bug where the temporary folder was often not removed
- In script_demo_DEMImport
  % * Fixed the errors that stopped the demo; parts that need a file that
  %   % is not here are skipped, and say so
  % * Added an elevation query to case 10007
  % * Removed the installs of PathClassLibrary and GetUserInputPath: no
  %   % function here uses them
- In all functions and tests
  % * Elevation files are looked for in this repo's LargeData folder,
  %   % not on one computer's drive
- In fcn_DEMImport_demoPanels, fcn_DEMImport_demoMenu and
  % fcn_DEMImport_demoIcon, and their test scripts
  % * New: copies from the IVSG template v1.10, for demos and their menu
- In DemoScripts
  % * New: demos queryElevation, findTiles and tileEdge, played as panels,
  %   % each with an explanation file in Documents
  % * New: testTrackLidar, the laser-scan pictures that were here; it needs
  %   % files that are not in this repo, so it is not in the menu
- In script_demo_DEMImport
  % * Moved to the IVSG template v1.10 (bootstrap v1.8): settings, libraries
  %   % listed in dependencies.json only, and a menu of demos
  % * The long jobs that build the data files moved to
  %   % Documents/Documentation_DEMImport_buildingTheData.md
- In all functions
  % * Input checks use MATLAB's own functions; plotting names its axes
```

## DEMImport_v2025_04_22 (published 2026-04-22)

### 2026-04-22: Less printing

By Sean Brennan.

```text
- In fcn_DEMImport_queryElevationsFromMatchedTiles
  % * Supressed printing if figNum is empty
  % * Supressed disp of results if figNum is given
- In fcn_DEMImport_queryElevationsFromSingleTile
  % * Shut off printing if data outside of DEM bounds, except in debug
  %   % mode
```

### 2026-04-20: Loading in the test of queryElevations fixed

By Sean Brennan.

```text
 - In script_test_fcn_DEMImport_queryElevations
   % * Fixed bug with variable loading not working
```

### 2026-04-17: Edge checks, damaged zip files, skipping of complete files

By Sean Brennan.

```text
- In fcn_DEMImport_queryElevationsFromSingleTile
  % * Separated inclusion validity checking for interpolate versus
  % extrapolate settings, so that warnings are not constantly thrown for
  % extrapolate cases.
- In script_test_fcn_DEMImport_queryElevationsFromSingleTile
  % * Fixed minor error in assertion so script would complete correctly
- In fcn_DEMImport_extractLimitsFromZipFile
  % * Added special case handling where zip file may be corrupt
- In script_test_fcn_DEMImport_extractLimitsFromZipFile
  % * Added test case for DEM imports where fields are missing. See Test
  %   % case 20003
- In script_test_fcn_DEMImport_importZipFromURL
  % * Added expectedBytes input
- In fcn_DEMImport_importZipFromURL
  % * Added expectedBytes input
  % * Added skip of files if they exist and have expected bytes
- In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
  % * Updated call to fcn_DEMImport_importZipFromURL for new format
- In fcn_DEMImport_queryElevationsFromMatchedTiles
  % * Fixed queryMode in call to
  %   % fcn_DEMImport_queryElevationsFromSingleTile 
```

### 2026-04-16: Option to extrapolate at the edge of a tile

By Aneesh Batchu.

```text
- In fcn_DEMImport_queryElevationsFromSingleTile
  % * Added an option input to take queryMode as an input to extrpolate
  %   % the queryPoints on the LatLonLimits of the DEM tile. 
- In script_test_fcn_DEMImport_queryElevationsFromSingleTile
  % * Added a test case to demonstrate EXTRAPOLATE query mode (20003).
  %   %Fixes the following bugs:
- In fcn_DEMImport_queryElevationsFromSingleTile
  % * The code is reporting that some queries, which are inside the
  %   % bounding box, are not actually valid. This is a bug. See PennDOT
  %   % demo case 10004 in script_test_fcn_DEMImport_queryElevations
- In script_test_fcn_DEMImport_queryElevationsFromSingleTile
  % * Created "TEST Case: Query tile with points near edges (bug case)"
  %   % This is case 20002.
  %   % This illustrates the error above using the tile for the test
  %   % track. Need to fix this.
```

### 2026-04-16: Faster queries of one tile; fast-mode inputs fixed

By Sean Brennan.

```text
- In fcn_DEMImport_queryElevationsFromMatchedTiles
  % * Fixed bug where input arguments are not imported if user specifies
  %   % fast mode and where input argument count number was wrong
- In fcn_DEMImport_queryElevationsFromSingleTile
  % * Improved function naming to separate out CRS calculations more
  %   % clearly
  % * Added fcn_INTERNAL_determineProjectedCRSfromFileName to catch cases
  %   % where CRS is corrupted (see test case 1)
  % * Fixed output plotting to avoid connecting dots on queries
  % * Removed unnecessary for-loop processing each point 
  %   % individually instead of as a vector (VERY slow)
```

### 2026-04-15: Test cases with a chosen root folder

By Sean Brennan.

```text
 - In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
   % * Added a test case to specify localRootFolder
 - In script_test_fcn_DEMImport_queryElevations
   % * Added a test case to specify localRootFolder
- In fcn_DEMImport_queryElevations
  % * Fixed bug where input arguments were not being passed in correctly
```

### 2026-04-13: More cases for queryElevations; map projection found by function

By Aneesh Batchu.

```text
- In script_test_fcn_DEMImport_queryElevations
  % * Added a some DEMO and TEST cases
- In fcn_DEMImport_queryElevations
  % * Modified the instructions of the inputs
- In fcn_DEMImport_querySingleTile
  % * Added a helper function fcn_INTERNAL_determineProjectedCRS to
  %   % determine projected CRS (coordinate reference system) for a PASDA DEM
  %   % tile.
```

### 2026-04-13: queryElevations written; PennDOT road points added

By Sean Brennan.

```text
- In script_demo_DEMImport
  % * Added PennDOT network query example
  % * Added PennDOT network info into Data folder
- In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
  % * Added North or South testing case
- In script_test_fcn_DEMImport_queryElevations
  % * Wrote the code originally
- In fcn_DEMImport_queryElevations
  % * Wrote the code originally
- In fcn_DEMImport_selectEntriesByZipPathStrings
  % * Added ability to handle ' or ' string options
```

## DEMImport_2026_04_11

### 2026-04-10: Series of queries, plots of tile limits, GPS library; many fixes

By Sean Brennan.

```text
- In script_demo_DEMImport
  % * Added demos showing how to do a series of queries using function
  %   % calls
  % * Added GPS library install
  % * Added plotting of test track
  % * Minor fixed throughout to prep for release
- In fcn_DEMImport_extractLatLonLimitsFromLASPRJ
  % * Fixed bug where outputs not filled
- In fcn_DEMImport_extractLimitsFromZipFile
  % * Functionalized plotting using call to fcn_DEMImport_plotLatLonLimits
- In script_test_fcn_DEMImport_extractLatLonLimitsFromLASPRJ
  % * Improved output checking to handle limitsFt
- In script_test_fcn_DEMImport_plotLatLonLimits
  % * Wrote this code originally
- In fcn_DEMImport_plotLatLonLimits
  % * First write of function
- In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
  % * Improved case testing
- In fcn_DEMImport_selectEntriesByZipPathStrings
  % * Added plotting output using fcn_DEMImport_plotLatLonLimits
- In script_test_fcn_DEMImport_selectEntriesByBoundingBox
  % * Improved case testing
- In fcn_DEMImport_selectEntriesByBoundingBox
  % * Added plotting output using fcn_DEMImport_plotLatLonLimits
- In fcn_DEMImport_assignTilesToQueryPoints
  % * Modified input checking to allow mixed inputs for
  %   % overlappingLatLonLimits 
- In fcn_DEMImport_queryElevationsFromSingleTile
  % * Fixed bug where reference_latitude, etc were not defined inside
  %   % plotting function
- In script_test_fcn_DEMImport_queryElevationsFromSingleTile
  % * Cleaned up test scripts
- In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
  % * Cleaned up test scripts
- In fcn_DEMImport_importZipFromURL.m
  % Renamed from fcn_DEMImport_ImportZipFromURL.m
- In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
  % * Moved fcn_INTERNAL_timeStringFromSeconds into DebugTools
```

### 2026-04-09: Tiles matched to points; missing tiles fetched; several tiles at once

By Aneesh Batchu.

```text
- In fcn_DEMImport_assignTilesToQueryPoints
  % * Wrote this code originally
- In script_test_fcn_DEMImport_assignTilesToQueryPoints
  % * Wrote this code originally
- In fcn_DEMImport_ensureLocalZipFromPASDAPath
  % * Wrote this code originally
- In script_test_fcn_DEMImport_ensureLocalZipFromPASDAPath
  % * Wrote this code originally
- In fcn_DEMImport_queryElevationsFromMatchedTiles
  % * Wrote this code originally
- In script_test_fcn_DEMImport_queryElevationsFromMatchedTiles
  % * Wrote this code originally
```

### 2026-04-08: Queries of one tile, and the selection of tiles by name and by area

By Aneesh Batchu.

```text
- In fcn_DEMImport_queryElevationsFromSingleTile
  % * Wrote this code originally
- In script_test_fcn_DEMImport_queryElevationsFromSingleTile
  % * Wrote this code originally
- In fcn_DEMImport_selectEntriesByZipPathStrings
  % * Wrote this code originally
- In script_test_fcn_DEMImport_selectEntriesByZipPathStrings
  % * Wrote this code originally
- In fcn_DEMImport_selectEntriesByBoundingBox
  % * Wrote this code originally
- In script_test_fcn_DEMImport_selectEntriesByBoundingBox
  % * Wrote this code originally
```

### 2026-04-07: Heights converted to sea level in the trial script

By Sean Brennan.

```text
- In script_test_DEM_load_plot_interpolate2
  % * Added geoid correction to LLA hand-measured data to show that this
  %   % causes the DEM query result to match, exactly, the test track
  %   % results
```

### 2026-04-07: First trial script for reading and interpolating a tile

By Aneesh Batchu.

```text
- In script_test_DEM_load_plot_interpolate2
  % * Wrote this code originally
```

### 2026-04-02: bulkCopyPASDAListingsToLocalDrive written

By Sean Brennan.

```text
- In fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive
  % * Wrote the code originally, using script_test_scrapeDirectory as starter
```

### 2026-04-02: importZipFromURL: times and error reports

By Sean Brennan.

```text
- In fcn_DEMImport_importZipFromURL.m
  % * Added estimated completion time as input, actual time as output
  % * Added error reporting
```

### 2026-03-31: importZipFromURL written

By Sean Brennan.

```text
- In fcn_DEMImport_importZipFromURL.m
  % * Wrote the code originally, using breakDataIntoLaps as starter
```

### 2026-03-25: Folders start at "download", as on the PASDA website

By Sean Brennan.

```text
- In fcn_DEMImport_ImportDEMsFromPAMAP
  % * Changed root definition to start at "download" to match, exactly,
  %   % pasda website
```

### 2026-03-13: First version of the demo and of the import from PAMAP

By Sean Brennan.

```text
- In script_demo_DEMImport
  % * Created this demo script
- In script_test_fcn_DEMImport_ImportDEMsFromPAMAP
  % * Wrote the code originally, using breakDataIntoLaps as starter
- In fcn_DEMImport_ImportDEMsFromPAMAP
  % * Wrote the code originally, using breakDataIntoLaps as starter
```
