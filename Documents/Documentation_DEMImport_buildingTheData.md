# Building the data files

*How the two lists in `Data/` are made: the list of files on the PASDA website, and the area each tile covers. They were part of `script_demo_DEMImport` until 2026-12-27. Nobody needs to run this to use the repo: the results are in `Data/`.*

**Status:** the commands come from the old demo script. They were not run again when they moved here.

## Review now
- Nothing waiting.

## 1. Before you start
- These jobs take from 30 minutes to several days, and the second needs about 10 TB of free space.
- They download from the PASDA website, so downloads must be allowed first:
  ```
  setenv('MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS','1');
  ```
- Run `script_demo_DEMImport` first, and stay in the root folder of the repo.

## 2. List all files on the PASDA website (30 minutes or more)
It waits for a key press before it starts (not under `matlab -batch`), and replaces `Data/scrapeDirectoryResultPASDA.mat`. It reads web pages only, and downloads no files.
```
scrapeDirectoryResultPASDA = fcn_DEMImport_scrapePASDA(-1);
```
To list only one folder of the website, and save the list into a file of your choice:
```
countyList = fcn_DEMImport_scrapePASDA('https://www.pasda.psu.edu/download/adamscounty/', 'adamsCounty.mat');
```

## 3. Download the PAMAP data (9 TB, about 4 days)
Files that are already there with the right size are skipped, so it can be stopped and started again.
```
load(fullfile('Data','scrapeDirectoryResultPASDA.mat'),'scrapeDirectoryResultPASDA');
bigDrive = 'E:\DEMImport\LargeData\download';   % change this to your external drive
fcn_DEMImport_bulkCopyPASDAListingsToLocalDrive(scrapeDirectoryResultPASDA, 'pamap', bigDrive, -1);
```
It shows the amount and the estimated time, and asks Y/N in the Command Window before it starts. To give the answer in advance, for example under `matlab -batch`, type `setenv('MATLABFLAG_DEMIMPORT_BULKCOPY_ANSWER','Y')` first.

**Check a copy of these files by size.** An empty file (0 bytes) is normal for a square outside the area flown that year, but not for a tile that PASDA lists with data. A copy tool that skips files that exist (`rclone --ignore-existing`) never repairs such a file.

## 4. Read the area each tile covers (8 to 12 hours)
Every zip file is unzipped, and the limits are read from the XML file in it. XML files that cannot be read are copied to `XMLsWithProblems/`.
```
rootPathName = 'E:\DEMImport\LargeData\download\pamap\pamap_lidar';   % must contain "LargeData"
flagIgnoreLoadFiles = 1;   % read all tiles again, not earlier results
[LatLonLimits, zipPaths, FtLimits] = fcn_DEMImport_buildLatLonLimitFiles(rootPathName, flagIgnoreLoadFiles, 10004);
```
One tile states wrong latitudes and is corrected by hand:
```
LatLonLimits(contains(zipPaths,'2006\30000000\32001260PAS_dem.zip'),1:2) = [40.156390500000001 40.184612999999999];
save(fullfile('Data','latlonLimits_pamap_lidar.mat'), 'LatLonLimits', 'zipPaths', 'FtLimits');
```

## 5. The small tile of the demos
`Data/demoTiles/download/DEM/North/testTrackPAN_dem.zip` is a piece of 800 by 800 cells (2560 by 2560 feet) cut from PASDA's tile 26001940PAN, around the Penn State test track. Its elevations are those of the full tile. It was written with `fcn_DEMImport_fillSampleTile`, with `LowerLeftFt = [1943990.4 252828.8]` and `TileSizeFt = 2560`.

## 6. The laser scan of the test track
Four files of PASDA's 2022 scan (the last four of `Data/testFiles.csv`, 1.8 GB, 58.7 million points) cover the test track.
- **`Data/testTrackLaserScan.mat`**, for demo 4, is a cut of 703 by 504 m, one point in each square meter: the highest one. `scanHeight` [m above sea level] and `scanIntensity` have their first row at the south edge; `cornerFt` is the south-west corner in Pennsylvania State Plane North feet. Points below 300 m or above 420 m were left out as errors of the scan.
- **The picture at the top of the README** is made by `Functions/DEPRECATED/script_demo_DEMImport_testTrackLidar.m`: put the four files in `LargeData/LAS_testTrack`, set `flag_exportFigures = 1`, and run it from the root folder of the repo. It takes about a minute and several GB of memory. It was run again on 2027-01-01, and gives the same scene; the shape of the picture follows the shape of the window.

## Plan
- None.

## Tests for the user
- None.

## Open questions
- None.

## Change log
- 2026-12-27, Claude: first version, from cases 10001, 10002 and 10004 of the old demo script.
- 2027-01-01, Claude: the scan can start at any folder (B005); the bulk copy asks Y/N (B004); a note on empty files.
