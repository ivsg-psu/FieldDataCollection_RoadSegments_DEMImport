# README_DATA.md
Last update:  2027-01-01 by S. Brennan (drafted with Claude)

## Description

This folder holds the small data files that the functions, tests and demo of DEMImport need. The elevation files themselves are large; they go to the LargeData folder, which is not part of the repository.

| File | What it holds | Made by |
|---|---|---|
| latlonLimits_pamap_lidar.mat | The area that each PAMAP file covers: `LatLonLimits` [latitude_low latitude_high longitude_low longitude_high] in degrees, `FtLimits` [south north west east] in feet, and `zipPaths`, the path of each file. The latitudes of tile 32001260PAS_dem are corrected by hand, since PASDA's own file states wrong ones. | fcn_DEMImport_buildLatLonLimitFiles (8 to 12 hours) |
| scrapeDirectoryResultPASDA.mat | The list of files on the PASDA download website: address, folder, date, size in bytes | fcn_DEMImport_scrapePASDA (30 minutes or more) |
| PennDOT_LLcoordinates.mat | Points along PennDOT road segments: latitude, longitude | the PennDOTSHP repo |
| PennDOT_LLAcoordinates.mat | The same points with elevations | case 10004 of script_test_fcn_DEMImport_queryElevations |
| PennDOT_LLAsubSegment_classifications.mat | Not described yet; no function here uses it | not known |
| pcshow_cameraview.mat | The camera position for the picture of the test track | script_demo_DEMImport_testTrackLidar (in Functions/DEPRECATED) |
| test_fcn_INTERNAL_conditionallyAdd.mat | Example inputs, to debug fcn_DEMImport_buildLatLonLimitFiles | the same function, in a part that is switched off |
| demoTiles folder | A piece of 800 by 800 cells of PASDA's tile 26001940PAN, around the Penn State test track, for the demos | fcn_DEMImport_fillSampleTile (see Documents/Documentation_DEMImport_buildingTheData.md, section 5) |
| testTrackLaserScan.mat | The Penn State test track from a laser scan of 2022, one point per square meter: height, intensity | cut from four PASDA files (see Documents/Documentation_DEMImport_buildingTheData.md, section 6) |
| testFiles.csv | The 20 real PASDA files that the tests use: path, size, SHA-256 hash, what for | see Documents/Documentation_DEMImport_testFiles.md |
| XMLexamples folder | Examples of the different kinds of XML files that describe tiles, used by the tests | PASDA |

---

## Getting Started

* Start with script_demo_DEMImport.m in the root folder: demo 2 (findTiles) shows how the limits file is loaded and used.

---

## Help

* See the README.md of this repository, "Definition of Elevations, Units and Limits".
